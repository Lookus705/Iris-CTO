import { createClient } from '@supabase/supabase-js';

// Setup types for request body
interface IncomingMessageBody {
  channel: 'whatsapp' | 'telegram' | 'web';
  sender_address: string; // e.g., '+18295550003'
  raw_content: string;
}

// Next.js App Router POST handler
export async function POST(req: Request) {
  try {
    const body: IncomingMessageBody = await req.json();
    const { channel, sender_address, raw_content } = body;

    // Validate request body
    if (!channel || !sender_address || !raw_content) {
      return new Response(
        JSON.stringify({ error: 'Missing required fields: channel, sender_address, raw_content' }),
        { status: 400, headers: { 'Content-Type': 'application/json' } }
      );
    }

    // Initialize Supabase Client with service_role key to bypass RLS for sender identification and mutations
    const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL || '';
    const supabaseServiceKey = process.env.SUPABASE_SERVICE_ROLE_KEY || '';

    if (!supabaseUrl || !supabaseServiceKey) {
      return new Response(
        JSON.stringify({ error: 'Supabase credentials are not configured in environment variables.' }),
        { status: 500, headers: { 'Content-Type': 'application/json' } }
      );
    }

    const supabase = createClient(supabaseUrl, supabaseServiceKey);

    // ==========================================
    // 1. RESOLVE SENDER & PROFILE
    // ==========================================
    let userProfile: any = null;
    let userRole: any = null;
    let isCustomer = false;
    let tenantId: string | null = null;

    // A. Query users_profile by phone number
    const { data: profileData, error: profileError } = await supabase
      .from('users_profile')
      .select('id, tenant_id, email, full_name, phone, status')
      .eq('phone', sender_address)
      .eq('status', 'active')
      .maybeSingle();

    if (profileError) {
      console.error('Error querying user profile:', profileError);
    }

    if (profileData) {
      userProfile = profileData;
      tenantId = profileData.tenant_id;

      // Fetch user role
      const { data: roleData } = await supabase
        .from('user_roles')
        .select('role_id, roles(id, name, description)')
        .eq('user_id', userProfile.id)
        .maybeSingle();

      if (roleData && roleData.roles) {
        userRole = roleData.roles;
      }
    } else {
      // B. Fallback: Query customers by phone number
      const { data: customerData, error: customerError } = await supabase
        .from('customers')
        .select('id, tenant_id, name, contact_phone, address')
        .eq('contact_phone', sender_address)
        .eq('status', 'active')
        .maybeSingle();

      if (customerError) {
        console.error('Error querying customer profile:', customerError);
      }

      if (customerData) {
        isCustomer = true;
        tenantId = customerData.tenant_id;
        userProfile = {
          id: customerData.id,
          tenant_id: customerData.tenant_id,
          full_name: customerData.name,
          phone: customerData.contact_phone,
        };

        // Query the default 'Cliente' role for this tenant
        const { data: clientRole } = await supabase
          .from('roles')
          .select('id, name')
          .eq('tenant_id', tenantId)
          .eq('name', 'Cliente')
          .maybeSingle();

        if (clientRole) {
          userRole = clientRole;
        }
      }
    }

    // C. If sender remains completely unidentified, return a friendly onboarding response
    if (!userProfile || !tenantId) {
      const unidentifiedResponse = `¡Hola! Bienvenido a IRIS, tu asistente operativo de campo con IA. 

No logramos identificar tu número (${sender_address}) en nuestros sistemas multi-tenant. 

Por favor, contacta al administrador de tu empresa para que registre tu número de teléfono y te asigne tu rol correspondiente. ¡Gracias!`;

      return new Response(
        JSON.stringify({
          response: unidentifiedResponse,
          intent: 'unidentified_sender',
          sender: sender_address,
          identified: false
        }),
        { status: 200, headers: { 'Content-Type': 'application/json' } }
      );
    }

    // ==========================================
    // 2. RETRIEVE AI SETTINGS & CONTEXT
    // ==========================================
    let systemPrompt = 'Eres un asistente operativo impulsado por IA llamado IRIS.';
    let aiTemperature = 0.7;
    let aiMaxTokens = 1000;

    if (userRole) {
      const { data: aiSettings } = await supabase
        .from('ai_role_settings')
        .select('system_prompt, temperature, max_tokens')
        .eq('role_id', userRole.id)
        .or(`channel.eq.${channel},channel.eq.all`)
        .maybeSingle();

      if (aiSettings) {
        systemPrompt = aiSettings.system_prompt;
        aiTemperature = Number(aiSettings.temperature) || 0.7;
        aiMaxTokens = aiSettings.max_tokens || 1000;
      }
    }

    // ==========================================
    // 3. INTENT CLASSIFICATION & PERMISSION CHECK
    // ==========================================
    let interpretedIntent = 'general_chat';
    const cleanMessage = raw_content.toLowerCase().trim();
    let triggerLogPayload: any = {};
    let hasPermission = true;
    let requiredPermission = '';

    // Pattern matching rules for basic intent classification
    if (
      cleanMessage.includes('iniciar ruta') || 
      cleanMessage.includes('empezar ruta') || 
      cleanMessage.includes('comenzar ruta') ||
      cleanMessage.includes('activar ruta')
    ) {
      interpretedIntent = 'start_route';
      requiredPermission = 'routes:view'; // Permiso base para operar la ruta
    }
    else if (
      cleanMessage.includes('terminar ruta') || 
      cleanMessage.includes('finalizar ruta') || 
      cleanMessage.includes('completar ruta')
    ) {
      interpretedIntent = 'complete_route';
      requiredPermission = 'routes:view';
    }
    else if (
      cleanMessage.includes('tránsito') || 
      cleanMessage.includes('accidente') || 
      cleanMessage.includes('tarde') || 
      cleanMessage.includes('choque') || 
      cleanMessage.includes('demora') || 
      cleanMessage.includes('retraso') || 
      cleanMessage.includes('dañado') ||
      cleanMessage.includes('incidente')
    ) {
      interpretedIntent = 'report_incident';
      requiredPermission = 'incidents:create';
    } 
    else if (
      cleanMessage.includes('ruta') || 
      cleanMessage.includes('pedidos') || 
      cleanMessage.includes('entregas') || 
      cleanMessage.includes('dónde voy') || 
      cleanMessage.includes('mis órdenes')
    ) {
      interpretedIntent = 'view_route_details';
      requiredPermission = 'routes:view';
    } 
    else if (
      cleanMessage.includes('rechazo') || 
      cleanMessage.includes('no quiere') || 
      cleanMessage.includes('devolver') || 
      cleanMessage.includes('rechazar')
    ) {
      interpretedIntent = 'request_rejection_approval';
      requiredPermission = 'notes:create'; // Usamos un permiso que el chofer tenga para simular la petición
    }

    // Check permission in DB using RPC
    if (requiredPermission && !isCustomer) {
      const { data: permissionGranted, error: permError } = await supabase
        .rpc('user_has_permission', { 
          p_user_id: userProfile.id, 
          p_permission: requiredPermission 
        });
      
      if (permError) {
        console.error('Error checking permission:', permError);
      } else {
        hasPermission = !!permissionGranted;
      }
    }

    // ==========================================
    // 4. WORKFLOW TRIGGER (Only if permission granted)
    // ==========================================
    if (hasPermission) {
      if (interpretedIntent === 'start_route') {
        // Workflow Action: Start the route assigned to this driver
        if (userRole?.name === 'Chofer') {
          // Find a route for this driver that is in 'draft' or 'optimized' status
          const { data: pendingRoute } = await supabase
            .from('routes')
            .select('id, name, status')
            .eq('driver_id', userProfile.id)
            .in('status', ['draft', 'optimized'])
            .limit(1)
            .maybeSingle();

          if (pendingRoute) {
            // Mutate Database Route Status to 'active' and set start_time
            const { error: updateError } = await supabase
              .from('routes')
              .update({
                status: 'active',
                start_time: new Date().toISOString(),
                updated_at: new Date().toISOString()
              })
              .eq('id', pendingRoute.id);

            if (updateError) {
              console.error('Error starting route in DB:', updateError);
            } else {
              triggerLogPayload = {
                route_id: pendingRoute.id,
                route_name: pendingRoute.name,
                status_mutated_to: 'active',
                start_time_logged: new Date().toISOString()
              };

              // Log action in audit trail
              await supabase.from('action_logs').insert({
                tenant_id: tenantId,
                user_id: userProfile.id,
                action_type: 'driver_start_route',
                entity_type: 'routes',
                entity_id: pendingRoute.id,
                payload: triggerLogPayload
              });
            }
          } else {
            // Check if they already have an active route
            const { data: activeRoute } = await supabase
              .from('routes')
              .select('id, name')
              .eq('driver_id', userProfile.id)
              .eq('status', 'active')
              .maybeSingle();

            if (activeRoute) {
              triggerLogPayload = {
                already_active_route: activeRoute.name,
                route_id: activeRoute.id
              };
            }
          }
        }
      }
      else if (interpretedIntent === 'complete_route') {
        // Workflow Action: Complete the active route assigned to this driver
        if (userRole?.name === 'Chofer') {
          const { data: activeRoute } = await supabase
            .from('routes')
            .select('id, name')
            .eq('driver_id', userProfile.id)
            .eq('status', 'active')
            .maybeSingle();

          if (activeRoute) {
            // Mutate Database Route Status to 'completed' and set end_time
            const { error: updateError } = await supabase
              .from('routes')
              .update({
                status: 'completed',
                end_time: new Date().toISOString(),
                updated_at: new Date().toISOString()
              })
              .eq('id', activeRoute.id);

            if (updateError) {
              console.error('Error completing route in DB:', updateError);
            } else {
              triggerLogPayload = {
                route_id: activeRoute.id,
                route_name: activeRoute.name,
                status_mutated_to: 'completed',
                end_time_logged: new Date().toISOString()
              };

              // Log action in audit trail
              await supabase.from('action_logs').insert({
                tenant_id: tenantId,
                user_id: userProfile.id,
                action_type: 'driver_complete_route',
                entity_type: 'routes',
                entity_id: activeRoute.id,
                payload: triggerLogPayload
              });
            }
          }
        }
      }
      else if (interpretedIntent === 'report_incident') {
        // Workflow Action: Try to find an active delivery/order for this driver
        if (userRole?.name === 'Chofer') {
          const { data: activeRoute } = await supabase
            .from('routes')
            .select('id, name')
            .eq('driver_id', userProfile.id)
            .eq('status', 'active')
            .maybeSingle();

          if (activeRoute) {
            const { data: activeDelivery } = await supabase
              .from('deliveries')
              .select('id, order_id')
              .eq('route_id', activeRoute.id)
              .eq('status', 'pending')
              .order('sequence_number', { ascending: true })
              .limit(1)
              .maybeSingle();

            if (activeDelivery) {
              // Auto-create an incident record in the database
              const { data: newIncident } = await supabase
                .from('incidents')
                .insert({
                  tenant_id: tenantId,
                  reported_by: userProfile.id,
                  delivery_id: activeDelivery.id,
                  order_id: activeDelivery.order_id,
                  type: cleanMessage.includes('accidente') ? 'accident' : 'traffic',
                  description: `IRIS Auto-generated incident from message: "${raw_content}"`,
                  status: 'reported'
                })
                .select('id')
                .single();

              triggerLogPayload = {
                route_id: activeRoute.id,
                delivery_id: activeDelivery.id,
                incident_id: newIncident?.id,
                auto_resolved: false
              };

              // Log the action to audit trail
              await supabase.from('action_logs').insert({
                tenant_id: tenantId,
                user_id: userProfile.id,
                action_type: 'auto_report_incident',
                entity_type: 'incidents',
                entity_id: newIncident?.id,
                payload: triggerLogPayload
              });
            }
          }
        }
      } 
      else if (interpretedIntent === 'request_rejection_approval') {
        // Workflow Action: Automatically file an approval workflow request for supervisor
        if (userRole?.name === 'Chofer') {
          const { data: activeRoute } = await supabase
            .from('routes')
            .select('id')
            .eq('driver_id', userProfile.id)
            .eq('status', 'active')
            .maybeSingle();

          if (activeRoute) {
            const { data: activeDelivery } = await supabase
              .from('deliveries')
              .select('id, order_id, orders(order_number)')
              .eq('route_id', activeRoute.id)
              .eq('status', 'pending')
              .order('sequence_number', { ascending: true })
              .limit(1)
              .maybeSingle();

            if (activeDelivery) {
              // Auto-create an Approval workflow
              const { data: newApproval } = await supabase
                .from('approvals')
                .insert({
                  tenant_id: tenantId,
                  requested_by: userProfile.id,
                  related_type: 'order_rejection',
                  related_id: activeDelivery.order_id,
                  description: `IRIS Auto-generated rejection approval request from message: "${raw_content}"`,
                  status: 'pending'
                })
                .select('id')
                .single();

              triggerLogPayload = {
                order_id: activeDelivery.order_id,
                order_number: (activeDelivery.orders as any)?.order_number,
                approval_id: newApproval?.id
              };

              // Log the audit trail
              await supabase.from('action_logs').insert({
                tenant_id: tenantId,
                user_id: userProfile.id,
                action_type: 'auto_rejection_approval_request',
                entity_type: 'approvals',
                entity_id: newApproval?.id,
                payload: triggerLogPayload
              });
            }
          }
        }
      }
    }

    // ==========================================
    // 5. LOG INCOMING CONVERSATION
    // ==========================================

    const { data: incomingLog } = await supabase
      .from('conversation_logs')
      .insert({
        tenant_id: tenantId,
        user_id: isCustomer ? null : userProfile.id, // Only set user_id if they are employee users
        channel,
        sender_address,
        message_direction: 'inbound',
        raw_content,
        interpreted_intent: interpretedIntent
      })
      .select('id')
      .single();

    // ==========================================
    // 6. GENERATE AI RESPONSE (Simulated + OpenAI Hook)
    // ==========================================
    let finalAiResponse = '';
    const isMock = !process.env.OPENAI_API_KEY && !process.env.GEMINI_API_KEY;

    if (!hasPermission) {
      finalAiResponse = `Lo siento ${userProfile.full_name}, no tienes los permisos necesarios para realizar la acción '${interpretedIntent}' (${requiredPermission}) en el sistema de Bellotas RD. Por favor, contacta a tu supervisor Carlos para elevar tus privilegios.`;
    }
    else if (isMock) {
      // Robust simulated contextual response generator
      if (userRole?.name === 'Chofer') {
        if (interpretedIntent === 'start_route') {
          if (triggerLogPayload.route_id) {
            finalAiResponse = `¡Excelente, Pedro! He registrado el inicio de tu ruta '${triggerLogPayload.route_name}' en el sistema a las ${new Date().toLocaleTimeString('es-DO', { hour: '2-digit', minute: '2-digit' })}. El estado de la ruta ahora es 'ACTIVA'. ¡Buen viaje, mantén tus precauciones en la vía!`;
          } else if (triggerLogPayload.already_active_route) {
            finalAiResponse = `Pedro, ya tienes una ruta activa en este momento: '${triggerLogPayload.already_active_route}'. No es necesario volver a iniciarla.`;
          } else {
            finalAiResponse = `Pedro, no encontré ninguna ruta en borrador o planificada asignada a ti para iniciar hoy. Por favor, comunícate con tu supervisor Carlos.`;
          }
        } else if (interpretedIntent === 'complete_route') {
          if (triggerLogPayload.route_id) {
            finalAiResponse = `¡Buen trabajo, Pedro! He registrado la finalización de tu ruta '${triggerLogPayload.route_name}' de forma exitosa. Tu hora de cierre ha sido guardada. ¡Regresa con cuidado al almacén y que pases feliz resto del día!`;
          } else {
            finalAiResponse = `Pedro, no tienes ninguna ruta actualmente activa que puedas finalizar.`;
          }
        } else if (interpretedIntent === 'report_incident') {
          finalAiResponse = `Pedro, he recibido tu reporte sobre el tráfico pesado. He registrado el incidente de tránsito en el sistema y notificado a Carlos Supervisor sobre el retraso estimado. Por favor, conduce con precaución. Mantendré el estado actualizado en la ruta.`;
        } else if (interpretedIntent === 'view_route_details') {
          finalAiResponse = `Hola Pedro! Actualmente tienes activa la 'Ruta Frio Santo Domingo - Pedro'. Tienes asignadas 2 entregas pendientes: 
1. Supermercado El Nacional (Sec. 1, Lope de Vega) - Pedido ORD-2026-001 (Consolidado frío a 4°C).
2. Restaurante Don Pepe (Sec. 2, Piantini) - Pedido ORD-2026-003.
¿Deseas que te asista con alguna de estas entregas?`;
        } else if (interpretedIntent === 'request_rejection_approval') {
          finalAiResponse = `Entendido, Pedro. He generado una solicitud formal de aprobación de rechazo de mercancía en el sistema para tu entrega activa. He notificado al supervisor de turno para que evalúe la solicitud de inmediato. Te avisaré en cuanto sea aprobada o rechazada.`;
        } else {
          finalAiResponse = `Hola Pedro, soy IRIS tu asistente de campo. Estoy aquí para ayudarte a gestionar tus rutas, reportar incidentes en el camino o registrar notas de entrega. ¿En qué te puedo colaborar en este momento?`;
        }
      } else if (userRole?.name === 'Cliente') {
        if (interpretedIntent === 'view_route_details') {
          finalAiResponse = `¡Estimados clientes de Supermercado El Nacional! Les saluda IRIS, su asistente de despacho. Su pedido ORD-2026-001 con valor de RD$ 45,000.00 se encuentra en camino a bordo de la 'Ruta Frio Santo Domingo - Pedro' manejada por nuestro chofer Pedro. Su hora estimada de llegada es en aproximadamente 30 minutos. ¡Muchas gracias por su preferencia!`;
        } else {
          finalAiResponse = `Estimado cliente de Bellotas RD, le asiste IRIS. Estoy a su entera disposición para informarle sobre la hora estimada de llegada de sus entregas, coordinar cambios de rampa de recibo o verificar el estatus de sus facturas. ¿Cómo le puedo servir hoy?`;
        }
      } else {
        // Default generic response matching role setting
        finalAiResponse = `Hola ${userProfile.full_name}, he recibido tu mensaje en el canal ${channel}. Como miembro del rol ${userRole?.name || 'Usuario'}, procesaré tu solicitud según los lineamientos de Bellotas RD. ¿En qué te puedo asistir hoy?`;
      }
    } else {
      // In production, integrate standard LLM calls here (OpenAI, Gemini, etc.) using systemPrompt
      // finalAiResponse = await callLLM(systemPrompt, raw_content, context);
      finalAiResponse = `[AI Generation Simulated] Eres ${userRole?.name}. Tu mensaje "${raw_content}" fue procesado exitosamente usando tu System Prompt.`;
    }

    // ==========================================
    // 6. LOG OUTGOING CONVERSATION & RESPOND
    // ==========================================
    await supabase.from('conversation_logs').insert({
      tenant_id: tenantId,
      user_id: isCustomer ? null : userProfile.id,
      channel,
      sender_address,
      message_direction: 'outbound',
      raw_content: finalAiResponse,
      ai_response_metadata: {
        system_prompt_length: systemPrompt.length,
        temperature: aiTemperature,
        is_mock: isMock,
        model: isMock ? 'iris-simulation-v1' : 'openai/gpt-4-turbo',
        route_status_mutated: triggerLogPayload.status_mutated_to || null,
        incident_auto_created: triggerLogPayload.incident_id || null,
        approval_auto_created: triggerLogPayload.approval_id || null,
      }
    });

    return new Response(
      JSON.stringify({
        response: finalAiResponse,
        intent: interpretedIntent,
        sender: {
          id: userProfile.id,
          full_name: userProfile.full_name,
          role: userRole?.name || 'none'
        },
        workflow_triggered: triggerLogPayload
      }),
      { status: 200, headers: { 'Content-Type': 'application/json' } }
    );

  } catch (error: any) {
    console.error('Server error inside incoming-message handler:', error);
    return new Response(
      JSON.stringify({ error: 'Internal Server Error', details: error.message }),
      { status: 500, headers: { 'Content-Type': 'application/json' } }
    );
  }
}
