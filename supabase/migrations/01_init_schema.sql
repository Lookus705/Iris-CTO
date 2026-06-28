-- =====================================================================
-- IRIS MVP DATABASE SCHEMA MIGRATION
-- Migration Version: 01_init_schema
-- Description: Core schema setup, indexes, helper functions, and RLS policies
-- =====================================================================

-- Enable necessary Postgres extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- =====================================================================
-- 1. TABLE DEFINITIONS
-- =====================================================================

-- 1.1 Tenants Table
CREATE TABLE IF NOT EXISTS public.tenants (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    plan TEXT NOT NULL DEFAULT 'essential' CHECK (plan IN ('essential', 'professional', 'enterprise')),
    status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'suspended', 'trial')),
    created_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 1.2 Users Profile Table (Extends Supabase Auth users)
CREATE TABLE IF NOT EXISTS public.users_profile (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    tenant_id UUID NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
    email TEXT NOT NULL,
    full_name TEXT,
    phone TEXT,
    status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'inactive')),
    created_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 1.3 Roles Table
CREATE TABLE IF NOT EXISTS public.roles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    description TEXT,
    created_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL,
    CONSTRAINT roles_tenant_name_key UNIQUE (tenant_id, name)
);

-- 1.4 User Roles Table (Many-to-Many mapping)
CREATE TABLE IF NOT EXISTS public.user_roles (
    user_id UUID NOT NULL REFERENCES public.users_profile(id) ON DELETE CASCADE,
    role_id UUID NOT NULL REFERENCES public.roles(id) ON DELETE CASCADE,
    tenant_id UUID NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
    PRIMARY KEY (user_id, role_id)
);

-- 1.5 Role Permissions Table
CREATE TABLE IF NOT EXISTS public.role_permissions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
    role_id UUID NOT NULL REFERENCES public.roles(id) ON DELETE CASCADE,
    permission TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL,
    CONSTRAINT role_permissions_role_permission_key UNIQUE (role_id, permission)
);

-- 1.6 AI Role Settings Table
CREATE TABLE IF NOT EXISTS public.ai_role_settings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
    role_id UUID NOT NULL REFERENCES public.roles(id) ON DELETE CASCADE,
    system_prompt TEXT NOT NULL,
    temperature NUMERIC DEFAULT 0.7,
    max_tokens INTEGER DEFAULT 1000,
    channel TEXT NOT NULL DEFAULT 'all' CHECK (channel IN ('whatsapp', 'telegram', 'web', 'all')),
    created_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL,
    CONSTRAINT ai_role_settings_role_channel_key UNIQUE (role_id, channel)
);

-- 1.7 Customers Table
CREATE TABLE IF NOT EXISTS public.customers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    contact_email TEXT,
    contact_phone TEXT,
    address TEXT NOT NULL,
    latitude NUMERIC,
    longitude NUMERIC,
    status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'inactive')),
    created_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 1.8 Vehicles Table
CREATE TABLE IF NOT EXISTS public.vehicles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
    plate_number TEXT NOT NULL,
    model TEXT,
    capacity_weight NUMERIC, -- weight capacity e.g. in kg
    capacity_volume NUMERIC, -- volumetric capacity e.g. in cubic meters
    status TEXT NOT NULL DEFAULT 'available' CHECK (status IN ('available', 'in_use', 'maintenance')),
    created_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL,
    CONSTRAINT vehicles_tenant_plate_number_key UNIQUE (tenant_id, plate_number)
);

-- 1.9 Routes Table
CREATE TABLE IF NOT EXISTS public.routes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
    driver_id UUID REFERENCES public.users_profile(id) ON DELETE SET NULL,
    vehicle_id UUID REFERENCES public.vehicles(id) ON DELETE SET NULL,
    name TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'optimized', 'active', 'completed', 'cancelled')),
    start_time TIMESTAMPTZ,
    end_time TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 1.10 Orders Table
CREATE TABLE IF NOT EXISTS public.orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
    customer_id UUID NOT NULL REFERENCES public.customers(id) ON DELETE CASCADE,
    order_number TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'assigned', 'in_transit', 'delivered', 'rejected', 'partially_delivered')),
    total_amount NUMERIC(12,2) NOT NULL DEFAULT 0.00,
    items_summary TEXT,
    special_instructions TEXT,
    delivery_due_date DATE,
    created_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL,
    CONSTRAINT orders_tenant_order_number_key UNIQUE (tenant_id, order_number)
);

-- 1.11 Deliveries Table (Connects routes and orders)
CREATE TABLE IF NOT EXISTS public.deliveries (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
    route_id UUID NOT NULL REFERENCES public.routes(id) ON DELETE CASCADE,
    order_id UUID NOT NULL REFERENCES public.orders(id) ON DELETE CASCADE,
    sequence_number INTEGER NOT NULL,
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'in_transit', 'delivered', 'rejected', 'partially_delivered', 'skipped')),
    estimated_arrival_time TIMESTAMPTZ,
    actual_arrival_time TIMESTAMPTZ,
    notes TEXT,
    tracking_latitude NUMERIC,
    tracking_longitude NUMERIC,
    created_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL,
    CONSTRAINT deliveries_route_order_key UNIQUE (route_id, order_id)
);

-- 1.12 Incidents Table
CREATE TABLE IF NOT EXISTS public.incidents (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
    reported_by UUID NOT NULL REFERENCES public.users_profile(id) ON DELETE CASCADE,
    delivery_id UUID REFERENCES public.deliveries(id) ON DELETE SET NULL,
    order_id UUID REFERENCES public.orders(id) ON DELETE SET NULL,
    type TEXT NOT NULL CHECK (type IN ('traffic', 'accident', 'mechanical_failure', 'customer_absent', 'rejected_delivery', 'damaged_goods', 'other')),
    description TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'reported' CHECK (status IN ('reported', 'investigating', 'resolved', 'dismissed')),
    resolution TEXT,
    resolved_at TIMESTAMPTZ,
    resolved_by UUID REFERENCES public.users_profile(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 1.13 Approvals Table
CREATE TABLE IF NOT EXISTS public.approvals (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
    requested_by UUID NOT NULL REFERENCES public.users_profile(id) ON DELETE CASCADE,
    assigned_approver_id UUID REFERENCES public.users_profile(id) ON DELETE SET NULL,
    related_type TEXT NOT NULL CHECK (related_type IN ('order_rejection', 'delivery_exception', 'route_modification', 'other')),
    related_id UUID NOT NULL, -- UUID of the referenced order, delivery, route, etc.
    description TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
    comment TEXT,
    actioned_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 1.14 Internal Notes Table
CREATE TABLE IF NOT EXISTS public.internal_notes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
    author_id UUID NOT NULL REFERENCES public.users_profile(id) ON DELETE CASCADE,
    related_type TEXT NOT NULL CHECK (related_type IN ('order', 'delivery', 'route', 'customer', 'incident')),
    related_id UUID NOT NULL,
    content TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 1.15 Reminders Table
CREATE TABLE IF NOT EXISTS public.reminders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.users_profile(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    description TEXT,
    due_at TIMESTAMPTZ NOT NULL,
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'completed', 'dismissed')),
    created_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 1.16 Conversation Logs Table (WhatsApp, Telegram, and chatbot logs)
CREATE TABLE IF NOT EXISTS public.conversation_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
    user_id UUID REFERENCES public.users_profile(id) ON DELETE SET NULL,
    channel TEXT NOT NULL CHECK (channel IN ('whatsapp', 'telegram', 'web')),
    sender_address TEXT NOT NULL, -- Phone number, chat id, etc.
    message_direction TEXT NOT NULL CHECK (message_direction IN ('inbound', 'outbound')),
    raw_content TEXT NOT NULL,
    interpreted_intent TEXT,
    ai_response_metadata JSONB,
    created_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 1.17 Action Logs Table (Audit Trail)
CREATE TABLE IF NOT EXISTS public.action_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
    user_id UUID REFERENCES public.users_profile(id) ON DELETE SET NULL,
    action_type TEXT NOT NULL, -- e.g., 'create_order', 'complete_delivery'
    entity_type TEXT NOT NULL, -- e.g., 'orders', 'deliveries'
    entity_id UUID,
    payload JSONB,
    ip_address TEXT,
    created_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL
);


-- =====================================================================
-- 2. INDEXES
-- =====================================================================
-- Creating foreign key and status indexes for extremely fast query performance in multi-tenant contexts

CREATE INDEX IF NOT EXISTS idx_users_profile_tenant ON public.users_profile (tenant_id);
CREATE INDEX IF NOT EXISTS idx_roles_tenant ON public.roles (tenant_id);
CREATE INDEX IF NOT EXISTS idx_user_roles_user ON public.user_roles (user_id);
CREATE INDEX IF NOT EXISTS idx_user_roles_tenant ON public.user_roles (tenant_id);
CREATE INDEX IF NOT EXISTS idx_role_permissions_role ON public.role_permissions (role_id);
CREATE INDEX IF NOT EXISTS idx_ai_role_settings_role ON public.ai_role_settings (role_id);

CREATE INDEX IF NOT EXISTS idx_customers_tenant ON public.customers (tenant_id);
CREATE INDEX IF NOT EXISTS idx_customers_phone ON public.customers (contact_phone);

CREATE INDEX IF NOT EXISTS idx_vehicles_tenant ON public.vehicles (tenant_id);

CREATE INDEX IF NOT EXISTS idx_routes_tenant ON public.routes (tenant_id);
CREATE INDEX IF NOT EXISTS idx_routes_driver ON public.routes (driver_id);
CREATE INDEX IF NOT EXISTS idx_routes_status ON public.routes (status);

CREATE INDEX IF NOT EXISTS idx_orders_tenant ON public.orders (tenant_id);
CREATE INDEX IF NOT EXISTS idx_orders_customer ON public.orders (customer_id);
CREATE INDEX IF NOT EXISTS idx_orders_status ON public.orders (status);

CREATE INDEX IF NOT EXISTS idx_deliveries_route ON public.deliveries (route_id);
CREATE INDEX IF NOT EXISTS idx_deliveries_order ON public.deliveries (order_id);
CREATE INDEX IF NOT EXISTS idx_deliveries_status ON public.deliveries (status);

CREATE INDEX IF NOT EXISTS idx_incidents_tenant ON public.incidents (tenant_id);
CREATE INDEX IF NOT EXISTS idx_incidents_delivery ON public.incidents (delivery_id);
CREATE INDEX IF NOT EXISTS idx_incidents_order ON public.incidents (order_id);
CREATE INDEX IF NOT EXISTS idx_incidents_status ON public.incidents (status);

CREATE INDEX IF NOT EXISTS idx_approvals_tenant ON public.approvals (tenant_id);
CREATE INDEX IF NOT EXISTS idx_approvals_requester ON public.approvals (requested_by);
CREATE INDEX IF NOT EXISTS idx_approvals_status ON public.approvals (status);

CREATE INDEX IF NOT EXISTS idx_internal_notes_related ON public.internal_notes (related_type, related_id);
CREATE INDEX IF NOT EXISTS idx_reminders_user_due ON public.reminders (user_id, due_at);

CREATE INDEX IF NOT EXISTS idx_conversation_logs_tenant_sender ON public.conversation_logs (tenant_id, sender_address);
CREATE INDEX IF NOT EXISTS idx_action_logs_tenant ON public.action_logs (tenant_id);


-- =====================================================================
-- 3. FUNCTIONS & SECURITY CONTROLS
-- =====================================================================

-- 3.1 Get Current User's Tenant ID (Avoids infinite recursion using SECURITY DEFINER)
CREATE OR REPLACE FUNCTION public.get_tenant_id()
RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
STABLE
AS $$
DECLARE
    v_tenant_id UUID;
BEGIN
    -- 1. Try to read tenant_id from JWT user_metadata first (Optimal for Supabase Auth)
    v_tenant_id := coalesce(
        (nullif(current_setting('request.jwt.claims', true), '')::jsonb -> 'user_metadata' ->> 'tenant_id')::UUID,
        NULL
    );

    -- 2. Fallback to querying the users_profile directly (Bypasses RLS since this is SECURITY DEFINER)
    IF v_tenant_id IS NULL AND auth.uid() IS NOT NULL THEN
        SELECT tenant_id INTO v_tenant_id
        FROM public.users_profile
        WHERE id = auth.uid();
    END IF;

    RETURN v_tenant_id;
END;
$$;

-- 3.2 Check if the Current Session has a Given Permission
CREATE OR REPLACE FUNCTION public.has_permission(p_permission TEXT)
RETURNS BOOLEAN
LANGUAGE sql
SECURITY DEFINER
STABLE
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM public.user_roles ur
        JOIN public.role_permissions rp ON ur.role_id = rp.role_id
        WHERE ur.user_id = auth.uid()
          AND rp.permission = p_permission
    );
$$;

-- 3.3 Check if a Specific User ID has a Given Permission
CREATE OR REPLACE FUNCTION public.user_has_permission(p_user_id UUID, p_permission TEXT)
RETURNS BOOLEAN
LANGUAGE sql
SECURITY DEFINER
STABLE
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM public.user_roles ur
        JOIN public.role_permissions rp ON ur.role_id = rp.role_id
        WHERE ur.user_id = p_user_id
          AND rp.permission = p_permission
    );
$$;

-- 3.4 Auto-create User Profile from Supabase auth.users Signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    v_tenant_id UUID;
    v_tenant_name TEXT;
BEGIN
    -- Extract tenant_id from signup user_metadata
    v_tenant_id := (new.raw_user_meta_data ->> 'tenant_id')::UUID;

    -- If no tenant was supplied, search for an existing tenant_name in metadata or create a new one
    IF v_tenant_id IS NULL THEN
        v_tenant_name := coalesce(new.raw_user_meta_data ->> 'tenant_name', 'Nuevo Tenant');
        INSERT INTO public.tenants (name, plan, status)
        VALUES (v_tenant_name, 'essential', 'active')
        RETURNING id INTO v_tenant_id;
    END IF;

    -- Create user profile matching the tenant
    INSERT INTO public.users_profile (id, tenant_id, email, full_name, phone, status)
    VALUES (
        new.id,
        v_tenant_id,
        new.email,
        coalesce(new.raw_user_meta_data ->> 'full_name', ''),
        new.raw_user_meta_data ->> 'phone',
        'active'
    );

    RETURN new;
END;
$$;

-- Connect trigger to auth.users schema
CREATE OR REPLACE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();


-- =====================================================================
-- 4. ROW-LEVEL SECURITY (RLS) POLICIES
-- =====================================================================

-- Enable RLS on all MVP tables
ALTER TABLE public.tenants ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.users_profile ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.roles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_roles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.role_permissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ai_role_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.customers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.vehicles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.routes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.deliveries ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.incidents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.approvals ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.internal_notes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reminders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.conversation_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.action_logs ENABLE ROW LEVEL SECURITY;

-- 4.1 RLS: tenants policies
CREATE POLICY tenants_isolation_select_policy ON public.tenants
    FOR SELECT USING (id = public.get_tenant_id());

CREATE POLICY tenants_isolation_update_policy ON public.tenants
    FOR UPDATE USING (id = public.get_tenant_id() AND public.has_permission('tenant:write'))
    WITH CHECK (id = public.get_tenant_id());

-- 4.2 RLS: users_profile policies
CREATE POLICY users_profile_select_policy ON public.users_profile
    FOR SELECT USING (tenant_id = public.get_tenant_id());

CREATE POLICY users_profile_all_policy ON public.users_profile
    FOR ALL USING (tenant_id = public.get_tenant_id() AND public.has_permission('users:write'))
    WITH CHECK (tenant_id = public.get_tenant_id());

-- 4.3 RLS: roles policies
CREATE POLICY roles_select_policy ON public.roles
    FOR SELECT USING (tenant_id = public.get_tenant_id());

CREATE POLICY roles_all_policy ON public.roles
    FOR ALL USING (tenant_id = public.get_tenant_id() AND public.has_permission('roles:write'))
    WITH CHECK (tenant_id = public.get_tenant_id());

-- 4.4 RLS: user_roles policies
CREATE POLICY user_roles_select_policy ON public.user_roles
    FOR SELECT USING (tenant_id = public.get_tenant_id());

CREATE POLICY user_roles_all_policy ON public.user_roles
    FOR ALL USING (tenant_id = public.get_tenant_id() AND public.has_permission('roles:write'))
    WITH CHECK (tenant_id = public.get_tenant_id());

-- 4.5 RLS: role_permissions policies
CREATE POLICY role_permissions_select_policy ON public.role_permissions
    FOR SELECT USING (tenant_id = public.get_tenant_id());

CREATE POLICY role_permissions_all_policy ON public.role_permissions
    FOR ALL USING (tenant_id = public.get_tenant_id() AND public.has_permission('roles:write'))
    WITH CHECK (tenant_id = public.get_tenant_id());

-- 4.6 RLS: ai_role_settings policies
CREATE POLICY ai_role_settings_select_policy ON public.ai_role_settings
    FOR SELECT USING (tenant_id = public.get_tenant_id());

CREATE POLICY ai_role_settings_all_policy ON public.ai_role_settings
    FOR ALL USING (tenant_id = public.get_tenant_id() AND public.has_permission('settings:write'))
    WITH CHECK (tenant_id = public.get_tenant_id());

-- 4.7 RLS: customers policies
CREATE POLICY customers_select_policy ON public.customers
    FOR SELECT USING (tenant_id = public.get_tenant_id());

CREATE POLICY customers_all_policy ON public.customers
    FOR ALL USING (tenant_id = public.get_tenant_id() AND public.has_permission('customers:write'))
    WITH CHECK (tenant_id = public.get_tenant_id());

-- 4.8 RLS: vehicles policies
CREATE POLICY vehicles_select_policy ON public.vehicles
    FOR SELECT USING (tenant_id = public.get_tenant_id());

CREATE POLICY vehicles_all_policy ON public.vehicles
    FOR ALL USING (tenant_id = public.get_tenant_id() AND public.has_permission('fleet:write'))
    WITH CHECK (tenant_id = public.get_tenant_id());

-- 4.9 RLS: routes policies
CREATE POLICY routes_select_policy ON public.routes
    FOR SELECT USING (tenant_id = public.get_tenant_id());

CREATE POLICY routes_all_policy ON public.routes
    FOR ALL USING (tenant_id = public.get_tenant_id() AND public.has_permission('routes:write'))
    WITH CHECK (tenant_id = public.get_tenant_id());

-- 4.10 RLS: orders policies
CREATE POLICY orders_select_policy ON public.orders
    FOR SELECT USING (tenant_id = public.get_tenant_id());

CREATE POLICY orders_all_policy ON public.orders
    FOR ALL USING (tenant_id = public.get_tenant_id() AND public.has_permission('orders:write'))
    WITH CHECK (tenant_id = public.get_tenant_id());

-- 4.11 RLS: deliveries policies
CREATE POLICY deliveries_select_policy ON public.deliveries
    FOR SELECT USING (tenant_id = public.get_tenant_id());

CREATE POLICY deliveries_all_policy ON public.deliveries
    FOR ALL USING (tenant_id = public.get_tenant_id() AND public.has_permission('deliveries:write'))
    WITH CHECK (tenant_id = public.get_tenant_id());

-- 4.12 RLS: incidents policies
CREATE POLICY incidents_select_policy ON public.incidents
    FOR SELECT USING (tenant_id = public.get_tenant_id());

-- Allows any driver/employee to report an incident
CREATE POLICY incidents_insert_policy ON public.incidents
    FOR INSERT WITH CHECK (tenant_id = public.get_tenant_id());

-- Only users with incidents:write can update/resolve incidents
CREATE POLICY incidents_update_policy ON public.incidents
    FOR UPDATE USING (tenant_id = public.get_tenant_id() AND (public.has_permission('incidents:write') OR reported_by = auth.uid()))
    WITH CHECK (tenant_id = public.get_tenant_id());

-- 4.13 RLS: approvals policies
CREATE POLICY approvals_select_policy ON public.approvals
    FOR SELECT USING (tenant_id = public.get_tenant_id());

CREATE POLICY approvals_insert_policy ON public.approvals
    FOR INSERT WITH CHECK (tenant_id = public.get_tenant_id());

CREATE POLICY approvals_update_policy ON public.approvals
    FOR UPDATE USING (tenant_id = public.get_tenant_id() AND (public.has_permission('approvals:write') OR assigned_approver_id = auth.uid()))
    WITH CHECK (tenant_id = public.get_tenant_id());

-- 4.14 RLS: internal_notes policies
CREATE POLICY internal_notes_select_policy ON public.internal_notes
    FOR SELECT USING (tenant_id = public.get_tenant_id());

CREATE POLICY internal_notes_insert_policy ON public.internal_notes
    FOR INSERT WITH CHECK (tenant_id = public.get_tenant_id());

CREATE POLICY internal_notes_all_policy ON public.internal_notes
    FOR ALL USING (tenant_id = public.get_tenant_id() AND author_id = auth.uid())
    WITH CHECK (tenant_id = public.get_tenant_id());

-- 4.15 RLS: reminders policies
CREATE POLICY reminders_select_policy ON public.reminders
    FOR SELECT USING (tenant_id = public.get_tenant_id() AND user_id = auth.uid());

CREATE POLICY reminders_all_policy ON public.reminders
    FOR ALL USING (tenant_id = public.get_tenant_id() AND user_id = auth.uid())
    WITH CHECK (tenant_id = public.get_tenant_id() AND user_id = auth.uid());

-- 4.16 RLS: conversation_logs policies
CREATE POLICY conversation_logs_select_policy ON public.conversation_logs
    FOR SELECT USING (tenant_id = public.get_tenant_id());

CREATE POLICY conversation_logs_insert_policy ON public.conversation_logs
    FOR INSERT WITH CHECK (tenant_id = public.get_tenant_id());

-- 4.17 RLS: action_logs policies
CREATE POLICY action_logs_select_policy ON public.action_logs
    FOR SELECT USING (tenant_id = public.get_tenant_id() AND public.has_permission('logs:read'));

CREATE POLICY action_logs_insert_policy ON public.action_logs
    FOR INSERT WITH CHECK (tenant_id = public.get_tenant_id());
