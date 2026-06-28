-- =====================================================================
-- IRIS MVP SEED DATA MIGRATION
-- Migration Version: 02_seed_demo_data
-- Description: Provision demo tenant 'Bellotas RD', setup roles,
--              permissions, AI settings, demo users, fleet, customers,
--              routes, orders, deliveries, and conversational logs.
-- =====================================================================

-- We wrapper this in a transaction block
BEGIN;

-- =====================================================================
-- 1. TENANT PROVISIONING
-- =====================================================================
-- Hardcoded ID for absolute reference throughout the seed scripts
INSERT INTO public.tenants (id, name, plan, status)
VALUES (
    'e7b8f9a2-5d41-4c12-9842-83b584b4bf10',
    'Bellotas RD',
    'professional',
    'active'
) ON CONFLICT (id) DO NOTHING;


-- =====================================================================
-- 2. ROLES & PERMISSIONS PROVISIONING
-- =====================================================================

-- Insert Tenant-specific Roles
INSERT INTO public.roles (id, tenant_id, name, description)
VALUES
    ('a1b2c3d4-e5f6-7a8b-9c0d-1e2f3a4b5c6d', 'e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'Gerente', 'Director general con acceso a toda la administración.'),
    ('b2c3d4e5-f6a7-8b9c-0d1e-2f3a4b5c6d7e', 'e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'Supervisor', 'Encargado de despacho, asignación de rutas y aprobaciones.'),
    ('c3d4e5f6-a7b8-9c0d-1e2f-3a4b5c6d7e8f', 'e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'Chofer', 'Personal de campo encargado de ejecutar las entregas.'),
    ('d4e5f6a7-b8c9-0d1e-2f3a-4b5c6d7e8f9a', 'e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'Almacén', 'Personal encargado de la carga y preparación de mercancías.'),
    ('e5f6a7b8-c90d-1e2f-3a4b-5c6d7e8f9a0b', 'e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'Ventas', 'Personal encargado de crear órdenes y dar de alta clientes.'),
    ('f6a7b8c9-0d1e-2f3a-4b5c-6d7e8f9a0b1c', 'e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'Cliente', 'Clientes finales que reciben los pedidos.')
ON CONFLICT (id) DO NOTHING;

-- Insert Granular Permissions to Roles
-- Gerente permissions (everything)
INSERT INTO public.role_permissions (tenant_id, role_id, permission)
VALUES
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'a1b2c3d4-e5f6-7a8b-9c0d-1e2f3a4b5c6d', 'tenant:write'),
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'a1b2c3d4-e5f6-7a8b-9c0d-1e2f3a4b5c6d', 'users:write'),
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'a1b2c3d4-e5f6-7a8b-9c0d-1e2f3a4b5c6d', 'roles:write'),
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'a1b2c3d4-e5f6-7a8b-9c0d-1e2f3a4b5c6d', 'settings:write'),
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'a1b2c3d4-e5f6-7a8b-9c0d-1e2f3a4b5c6d', 'customers:write'),
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'a1b2c3d4-e5f6-7a8b-9c0d-1e2f3a4b5c6d', 'fleet:write'),
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'a1b2c3d4-e5f6-7a8b-9c0d-1e2f3a4b5c6d', 'routes:write'),
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'a1b2c3d4-e5f6-7a8b-9c0d-1e2f3a4b5c6d', 'orders:write'),
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'a1b2c3d4-e5f6-7a8b-9c0d-1e2f3a4b5c6d', 'deliveries:write'),
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'a1b2c3d4-e5f6-7a8b-9c0d-1e2f3a4b5c6d', 'incidents:write'),
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'a1b2c3d4-e5f6-7a8b-9c0d-1e2f3a4b5c6d', 'approvals:write'),
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'a1b2c3d4-e5f6-7a8b-9c0d-1e2f3a4b5c6d', 'logs:read')
ON CONFLICT DO NOTHING;

-- Supervisor permissions
INSERT INTO public.role_permissions (tenant_id, role_id, permission)
VALUES
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'b2c3d4e5-f6a7-8b9c-0d1e-2f3a4b5c6d7e', 'customers:write'),
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'b2c3d4e5-f6a7-8b9c-0d1e-2f3a4b5c6d7e', 'fleet:write'),
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'b2c3d4e5-f6a7-8b9c-0d1e-2f3a4b5c6d7e', 'routes:write'),
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'b2c3d4e5-f6a7-8b9c-0d1e-2f3a4b5c6d7e', 'orders:write'),
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'b2c3d4e5-f6a7-8b9c-0d1e-2f3a4b5c6d7e', 'deliveries:write'),
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'b2c3d4e5-f6a7-8b9c-0d1e-2f3a4b5c6d7e', 'incidents:write'),
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'b2c3d4e5-f6a7-8b9c-0d1e-2f3a4b5c6d7e', 'approvals:write'),
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'b2c3d4e5-f6a7-8b9c-0d1e-2f3a4b5c6d7e', 'logs:read')
ON CONFLICT DO NOTHING;

-- Chofer permissions
INSERT INTO public.role_permissions (tenant_id, role_id, permission)
VALUES
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'c3d4e5f6-a7b8-9c0d-1e2f-3a4b5c6d7e8f', 'routes:view'),
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'c3d4e5f6-a7b8-9c0d-1e2f-3a4b5c6d7e8f', 'deliveries:update'),
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'c3d4e5f6-a7b8-9c0d-1e2f-3a4b5c6d7e8f', 'incidents:create'),
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'c3d4e5f6-a7b8-9c0d-1e2f-3a4b5c6d7e8f', 'notes:create')
ON CONFLICT DO NOTHING;

-- Almacén permissions
INSERT INTO public.role_permissions (tenant_id, role_id, permission)
VALUES
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'd4e5f6a7-b8c9-0d1e-2f3a-4b5c6d7e8f9a', 'routes:view'),
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'd4e5f6a7-b8c9-0d1e-2f3a-4b5c6d7e8f9a', 'deliveries:update'),
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'd4e5f6a7-b8c9-0d1e-2f3a-4b5c6d7e8f9a', 'notes:create')
ON CONFLICT DO NOTHING;

-- Ventas permissions
INSERT INTO public.role_permissions (tenant_id, role_id, permission)
VALUES
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'e5f6a7b8-c90d-1e2f-3a4b-5c6d7e8f9a0b', 'customers:write'),
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'e5f6a7b8-c90d-1e2f-3a4b-5c6d7e8f9a0b', 'orders:write'),
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'e5f6a7b8-c90d-1e2f-3a4b-5c6d7e8f9a0b', 'orders:view')
ON CONFLICT DO NOTHING;

-- Cliente permissions
INSERT INTO public.role_permissions (tenant_id, role_id, permission)
VALUES
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'f6a7b8c9-0d1e-2f3a-4b5c-6d7e8f9a0b1c', 'orders:view'),
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'f6a7b8c9-0d1e-2f3a-4b5c-6d7e8f9a0b1c', 'deliveries:view'),
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'f6a7b8c9-0d1e-2f3a-4b5c-6d7e8f9a0b1c', 'notes:create')
ON CONFLICT DO NOTHING;


-- =====================================================================
-- 3. AI ROLE SETTINGS (AI Personalities per Role)
-- =====================================================================
INSERT INTO public.ai_role_settings (tenant_id, role_id, system_prompt, temperature, max_tokens, channel)
VALUES
    -- Chofer AI Settings
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'c3d4e5f6-a7b8-9c0d-1e2f-3a4b5c6d7e8f', 
     'Eres IRIS, el asistente de campo de Bellotas RD. Tu objetivo es guiar a los choferes durante sus rutas de entrega. Sé sumamente conciso, directo y comprensivo. El chofer suele estar conduciendo o entregando, por lo que tus respuestas deben ser cortas (máximo 2 párrafos cortos o viñetas). Puedes procesar reportes de incidentes de tráfico, accidentes, rechazos de mercancía u ausencias del cliente. Cuando te reporten un incidente, solicítales confirmación detallada y registra la novedad de forma estructurada.', 
     0.5, 800, 'all'),

    -- Cliente AI Settings
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'f6a7b8c9-0d1e-2f3a-4b5c-6d7e8f9a0b1c', 
     'Eres IRIS, el asistente de atención al cliente de Bellotas RD. Tu misión es informar amablemente a los clientes sobre el estado de sus pedidos, hora aproximada de entrega de su ruta y responder preguntas sobre facturas. Mantén siempre un tono sumamente educado, servicial y empático. Si un cliente solicita cancelar o cambiar una entrega de última hora, infórmale amablemente que procesarás la solicitud con un supervisor y manténle al tanto.', 
     0.7, 1000, 'all'),

    -- Supervisor AI Settings
    ('e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'b2c3d4e5-f6a7-8b9c-0d1e-2f3a4b5c6d7e', 
     'Eres IRIS, el copiloto analítico para Supervisores en Bellotas RD. Tu rol es alertar proactivamente al supervisor sobre retrasos en ruta, reportes de incidentes en tiempo real y solicitudes de aprobación de rechazos de pedidos. Mantén un tono sumamente profesional, ágil y centrado en la resolución rápida. Estructura la información de los incidentes detallando el chofer, pedido afectado, gravedad y opciones de resolución recomendadas.', 
     0.4, 1200, 'all')
ON CONFLICT DO NOTHING;


-- =====================================================================
-- 4. DEMO USERS IN auth.users & public.users_profile
-- =====================================================================
-- In Supabase, standard signup inputs are stored in auth.users.
-- We mock standard auth.users inserts, which will run our trigger handles.
-- To prevent trigger execution issues due to metadata constraint checks, we provide complete raw metadata.

-- 4.1 Manuel Gerente
INSERT INTO auth.users (id, instance_id, email, encrypted_password, email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at, role, aud)
VALUES (
    '11111111-1111-1111-1111-111111111111',
    '00000000-0000-0000-0000-000000000000',
    'manuel.gerente@bellotas.com',
    crypt('password123', gen_salt('bf')),
    now(),
    '{"provider": "email", "providers": ["email"]}',
    '{"tenant_id": "e7b8f9a2-5d41-4c12-9842-83b584b4bf10", "full_name": "Manuel Gerente", "phone": "+18295550001"}',
    now(),
    now(),
    'authenticated',
    'authenticated'
) ON CONFLICT (id) DO NOTHING;

-- 4.2 Carlos Supervisor
INSERT INTO auth.users (id, instance_id, email, encrypted_password, email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at, role, aud)
VALUES (
    '22222222-2222-2222-2222-222222222222',
    '00000000-0000-0000-0000-000000000000',
    'carlos.supervisor@bellotas.com',
    crypt('password123', gen_salt('bf')),
    now(),
    '{"provider": "email", "providers": ["email"]}',
    '{"tenant_id": "e7b8f9a2-5d41-4c12-9842-83b584b4bf10", "full_name": "Carlos Supervisor", "phone": "+18295550002"}',
    now(),
    now(),
    'authenticated',
    'authenticated'
) ON CONFLICT (id) DO NOTHING;

-- 4.3 Pedro Chofer
INSERT INTO auth.users (id, instance_id, email, encrypted_password, email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at, role, aud)
VALUES (
    '33333333-3333-3333-3333-333333333333',
    '00000000-0000-0000-0000-000000000000',
    'pedro.chofer@bellotas.com',
    crypt('password123', gen_salt('bf')),
    now(),
    '{"provider": "email", "providers": ["email"]}',
    '{"tenant_id": "e7b8f9a2-5d41-4c12-9842-83b584b4bf10", "full_name": "Pedro Chofer 1", "phone": "+18295550003"}',
    now(),
    now(),
    'authenticated',
    'authenticated'
) ON CONFLICT (id) DO NOTHING;

-- 4.4 Ramón Almacén
INSERT INTO auth.users (id, instance_id, email, encrypted_password, email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at, role, aud)
VALUES (
    '44444444-4444-4444-4444-444444444444',
    '00000000-0000-0000-0000-000000000000',
    'ramon.almacen@bellotas.com',
    crypt('password123', gen_salt('bf')),
    now(),
    '{"provider": "email", "providers": ["email"]}',
    '{"tenant_id": "e7b8f9a2-5d41-4c12-9842-83b584b4bf10", "full_name": "Ramón Almacén 1", "phone": "+18295550004"}',
    now(),
    now(),
    'authenticated',
    'authenticated'
) ON CONFLICT (id) DO NOTHING;

-- 4.5 Sofía Ventas
INSERT INTO auth.users (id, instance_id, email, encrypted_password, email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at, role, aud)
VALUES (
    '55555555-5555-5555-5555-555555555555',
    '00000000-0000-0000-0000-000000000000',
    'sofia.ventas@bellotas.com',
    crypt('password123', gen_salt('bf')),
    now(),
    '{"provider": "email", "providers": ["email"]}',
    '{"tenant_id": "e7b8f9a2-5d41-4c12-9842-83b584b4bf10", "full_name": "Sofía Ventas 1", "phone": "+18295550005"}',
    now(),
    now(),
    'authenticated',
    'authenticated'
) ON CONFLICT (id) DO NOTHING;

-- 4.6 Cliente Verificado
INSERT INTO auth.users (id, instance_id, email, encrypted_password, email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at, role, aud)
VALUES (
    '66666666-6666-6666-6666-666666666666',
    '00000000-0000-0000-0000-000000000000',
    'nacional.cliente@bellotas.com',
    crypt('password123', gen_salt('bf')),
    now(),
    '{"provider": "email", "providers": ["email"]}',
    '{"tenant_id": "e7b8f9a2-5d41-4c12-9842-83b584b4bf10", "full_name": "Cliente El Nacional", "phone": "+18295550006"}',
    now(),
    now(),
    'authenticated',
    'authenticated'
) ON CONFLICT (id) DO NOTHING;


-- Note: After inserting in auth.users, the triggers `on_auth_user_created`
-- automatically ran and inserted rows into public.users_profile!
-- Now, we assign the specific roles in user_roles table manually.

INSERT INTO public.user_roles (user_id, role_id, tenant_id)
VALUES
    ('11111111-1111-1111-1111-111111111111', 'a1b2c3d4-e5f6-7a8b-9c0d-1e2f3a4b5c6d', 'e7b8f9a2-5d41-4c12-9842-83b584b4bf10'), -- Gerente
    ('22222222-2222-2222-2222-222222222222', 'b2c3d4e5-f6a7-8b9c-0d1e-2f3a4b5c6d7e', 'e7b8f9a2-5d41-4c12-9842-83b584b4bf10'), -- Supervisor
    ('33333333-3333-3333-3333-333333333333', 'c3d4e5f6-a7b8-9c0d-1e2f-3a4b5c6d7e8f', 'e7b8f9a2-5d41-4c12-9842-83b584b4bf10'), -- Chofer
    ('44444444-4444-4444-4444-444444444444', 'd4e5f6a7-b8c9-0d1e-2f3a-4b5c6d7e8f9a', 'e7b8f9a2-5d41-4c12-9842-83b584b4bf10'), -- Almacén
    ('55555555-5555-5555-5555-555555555555', 'e5f6a7b8-c90d-1e2f-3a4b-5c6d7e8f9a0b', 'e7b8f9a2-5d41-4c12-9842-83b584b4bf10'), -- Ventas
    ('66666666-6666-6666-6666-666666666666', 'f6a7b8c9-0d1e-2f3a-4b5c-6d7e8f9a0b1c', 'e7b8f9a2-5d41-4c12-9842-83b584b4bf10')  -- Cliente
ON CONFLICT DO NOTHING;


-- =====================================================================
-- 5. FLEET, CUSTOMERS, ORDERS & LOGISTICS DATA
-- =====================================================================

-- 5.1 Fleet Vehicles
INSERT INTO public.vehicles (id, tenant_id, plate_number, model, capacity_weight, capacity_volume, status)
VALUES
    ('99999999-1111-1111-1111-111111111111', 'e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'L102345', 'Isuzu NPR Camión Frío 2022', 4500.00, 18.5, 'available'),
    ('99999999-2222-2222-2222-222222222222', 'e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'L102346', 'Hyundai H100 Cargo 2021', 1500.00, 7.2, 'in_use')
ON CONFLICT (id) DO NOTHING;

-- 5.2 Customers
INSERT INTO public.customers (id, tenant_id, name, contact_email, contact_phone, address, latitude, longitude, status)
VALUES
    ('88888888-1111-1111-1111-111111111111', 'e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'Supermercado El Nacional (Lope de Vega)', 'compras@nacional.com.do', '+18295550006', 'Av. Lope de Vega, Santo Domingo', 18.4772, -69.9324, 'active'),
    ('88888888-2222-2222-2222-222222222222', 'e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'Colmado La Altagracia', 'altagracia@gmail.com', '+18295550010', 'Calle Duarte #15, Santiago', 19.4510, -70.6932, 'active'),
    ('88888888-3333-3333-3333-333333333333', 'e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 'Restaurante Don Pepe', 'reservas@donpepe.com', '+18295550020', 'Calle Piantini, Santo Domingo', 18.4715, -69.9301, 'active')
ON CONFLICT (id) DO NOTHING;

-- 5.3 Routes
INSERT INTO public.routes (id, tenant_id, driver_id, vehicle_id, name, status, start_time, end_time)
VALUES
    ('77777777-1111-1111-1111-111111111111', 'e7b8f9a2-5d41-4c12-9842-83b584b4bf10', '33333333-3333-3333-3333-333333333333', '99999999-1111-1111-1111-111111111111', 'Ruta Frio Santo Domingo - Pedro', 'active', now() - interval '2 hours', null)
ON CONFLICT (id) DO NOTHING;

-- 5.4 Orders
INSERT INTO public.orders (id, tenant_id, customer_id, order_number, status, total_amount, items_summary, special_instructions, delivery_due_date)
VALUES
    ('66666666-1111-1111-1111-111111111111', 'e7b8f9a2-5d41-4c12-9842-83b584b4bf10', '88888888-1111-1111-1111-111111111111', 'ORD-2026-001', 'assigned', 45000.00, '50 Cajas de Manzanas Importadas, 20 Cajas de Uvas Verdes', 'Mantener refrigeración estricta a 4°C. Entrega en rampa 2.', now()::DATE),
    ('66666666-2222-2222-2222-222222222222', 'e7b8f9a2-5d41-4c12-9842-83b584b4bf10', '88888888-2222-2222-2222-222222222222', 'ORD-2026-002', 'pending', 12500.00, '10 Cajas de Guineos Maduros, 5 Cajas de Peras', 'Llamar al dueño antes de salir del almacén.', (now() + interval '1 day')::DATE),
    ('66666666-3333-3333-3333-333333333333', 'e7b8f9a2-5d41-4c12-9842-83b584b4bf10', '88888888-3333-3333-3333-333333333333', 'ORD-2026-003', 'assigned', 8500.00, '5 Cajas de Naranjas para Jugo, 2 Cajas de Limones Amarillos', 'Entregar en cocina de servicio.', now()::DATE)
ON CONFLICT (id) DO NOTHING;

-- 5.5 Deliveries Sequence within the active route
INSERT INTO public.deliveries (id, tenant_id, route_id, order_id, sequence_number, status, estimated_arrival_time, actual_arrival_time, notes)
VALUES
    ('55555555-1111-1111-1111-111111111111', 'e7b8f9a2-5d41-4c12-9842-83b584b4bf10', '77777777-1111-1111-1111-111111111111', '66666666-1111-1111-1111-111111111111', 1, 'pending', now() + interval '30 minutes', null, 'Primera entrega del día.'),
    ('55555555-2222-2222-2222-222222222222', 'e7b8f9a2-5d41-4c12-9842-83b584b4bf10', '77777777-1111-1111-1111-111111111111', '66666666-3333-3333-3333-333333333333', 2, 'pending', now() + interval '1 hour 15 minutes', null, 'Segunda entrega en zona Piantini.')
ON CONFLICT (id) DO NOTHING;


-- =====================================================================
-- 6. INCIDENTS, NOTES, WORKFLOW APPROVALS & LOGS
-- =====================================================================

-- 6.1 Demo logged Incident
INSERT INTO public.incidents (id, tenant_id, reported_by, delivery_id, order_id, type, description, status)
VALUES (
    '44444444-1111-1111-1111-111111111111',
    'e7b8f9a2-5d41-4c12-9842-83b584b4bf10',
    '33333333-3333-3333-3333-333333333333', -- Pedro Chofer
    '55555555-2222-2222-2222-222222222222', -- Don Pepe delivery
    '66666666-3333-3333-3333-333333333333', -- Don Pepe order
    'traffic',
    'Tránsito pesado por bloqueo vial en Av. Churchill. Retraso estimado de 25 minutos para la entrega.',
    'reported'
) ON CONFLICT (id) DO NOTHING;

-- 6.2 Internal Note from Ramón Almacén on route preparation
INSERT INTO public.internal_notes (id, tenant_id, author_id, related_type, related_id, content)
VALUES (
    '33333333-1111-1111-1111-111111111111',
    'e7b8f9a2-5d41-4c12-9842-83b584b4bf10',
    '44444444-4444-4444-4444-444444444444', -- Ramón Almacén
    'route',
    '77777777-1111-1111-1111-111111111111', -- Pedro Active Route
    'Verificado: Todas las cajas fueron consolidadas y cargadas correctamente en frío a las 06:15 AM. Termómetro marca 3.8 grados.'
) ON CONFLICT (id) DO NOTHING;

-- 6.3 Pending rejection Approval
INSERT INTO public.approvals (id, tenant_id, requested_by, assigned_approver_id, related_type, related_id, description, status)
VALUES (
    '22222222-1111-1111-1111-111111111111',
    'e7b8f9a2-5d41-4c12-9842-83b584b4bf10',
    '33333333-3333-3333-3333-333333333333', -- Pedro Chofer
    '22222222-2222-2222-2222-222222222222', -- Carlos Supervisor
    'order_rejection',
    '66666666-3333-3333-3333-333333333333', -- Don Pepe order
    'Cliente Don Pepe solicita rechazo parcial de 1 caja de Limones Amarillos por maduración excesiva. Solicito aprobación para procesar factura con descuento.',
    'pending'
) ON CONFLICT (id) DO NOTHING;

-- 6.4 AI Conversation Logs (Mock conversational history)
INSERT INTO public.conversation_logs (id, tenant_id, user_id, channel, sender_address, message_direction, raw_content, interpreted_intent, ai_response_metadata)
VALUES
    -- Message 1: Inbound
    ('11111111-aa11-1111-1111-111111111111', 'e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 
     '33333333-3333-3333-3333-333333333333', 'whatsapp', '+18295550003', 'inbound', 
     'Hola IRIS, hay mucho tráfico en la Churchill por un choque. Voy a llegar tarde a Don Pepe.', 
     'report_incident', '{"confidence": 0.98, "tokens": 45}'),

    -- Message 2: Outbound (AI response)
    ('11111111-bb22-1111-1111-111111111111', 'e7b8f9a2-5d41-4c12-9842-83b584b4bf10', 
     '33333333-3333-3333-3333-333333333333', 'whatsapp', '+18295550003', 'outbound', 
     'Entendido, Pedro. He registrado el incidente de tráfico para tu entrega en Restaurante Don Pepe (ORD-2026-003). Le notificaré al supervisor Carlos para reprogramar la alerta y avisarle al cliente del retraso de 25 minutos. ¡Maneja con cuidado!', 
     NULL, '{"tokens_used": 150, "engine": "gemini-3.5-flash"}')
ON CONFLICT (id) DO NOTHING;


-- =====================================================================
-- 7. AUDIT TRAIL ACTION LOGS
-- =====================================================================
INSERT INTO public.action_logs (tenant_id, user_id, action_type, entity_type, entity_id, payload)
VALUES (
    'e7b8f9a2-5d41-4c12-9842-83b584b4bf10',
    '22222222-2222-2222-2222-222222222222', -- Carlos Supervisor
    'create_route',
    'routes',
    '77777777-1111-1111-1111-111111111111',
    '{"route_name": "Ruta Frio Santo Domingo - Pedro", "driver_assigned": "Pedro Chofer", "vehicle_assigned": "L102345"}'
) ON CONFLICT DO NOTHING;

-- Commit transactions
COMMIT;
