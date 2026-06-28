# IRIS Database Schema & Security Design Documentation

This document describes the complete Postgres database schema, Row-Level Security (RLS) policies, helper functions, and the AI messaging simulation API design for the IRIS MVP.

IRIS is a multi-tenant operational assistant SaaS powered by AI, optimized for communication and field management for logistics and distribution SMEs.

---

## 1. Tenant Isolation & Security Architecture

To ensure strict compliance with multi-tenant data privacy requirements, IRIS employs database-level isolation using PostgreSQL **Row-Level Security (RLS)**.

### Isolation Strategy
* **Direct Tenant References**: Every table containing tenant-related operational data contains a `tenant_id` column referencing the central `tenants` table.
* **Database-Enforced Policies**: RLS is enabled on all tables. A central Postgres function, `public.get_tenant_id()`, is defined as a `SECURITY DEFINER` function (avoiding infinite recursion) to identify the logged-in user's tenant from their JWT or profile.
* **Tenant Isolation Policies**: All default queries execute within the user's tenant boundaries. A typical RLS rule enforces:
  ```sql
  WHERE tenant_id = public.get_tenant_id()
  ```
* **Bypass Capability**: Standard Supabase administrative calls or background workers using the `service_role` key bypass RLS completely.

---

## 2. Table Schemas

Below is the design of the 17 tables required for the IRIS MVP, mapped with proper foreign key relationships, indexes, and constraints.

### 1. `tenants`
Stores tenant/organization accounts.
* `id` (UUID, Primary Key, default `gen_random_uuid()`)
* `name` (TEXT, Not Null) - e.g., 'Bellotas RD'
* `plan` (TEXT, Default 'essential') - 'essential', 'professional', 'enterprise'
* `status` (TEXT, Default 'active') - 'active', 'suspended', 'trial'
* `created_at` (TIMESTAMPTZ, default `now()`)
* `updated_at` (TIMESTAMPTZ, default `now()`)

### 2. `users_profile`
User metadata extending Supabase Auth.
* `id` (UUID, Primary Key, references `auth.users(id) on delete cascade`)
* `tenant_id` (UUID, references `tenants(id) on delete cascade`)
* `email` (TEXT, Not Null, Unique)
* `full_name` (TEXT)
* `phone` (TEXT) - e.g., '+18295551234' for WhatsApp/Telegram identification
* `status` (TEXT, Default 'active') - 'active', 'inactive'
* `created_at` (TIMESTAMPTZ, default `now()`)
* `updated_at` (TIMESTAMPTZ, default `now()`)

### 3. `roles`
Role definitions per tenant.
* `id` (UUID, Primary Key, default `gen_random_uuid()`)
* `tenant_id` (UUID, references `tenants(id) on delete cascade`)
* `name` (TEXT, Not Null) - e.g., 'Gerente', 'Supervisor', 'Chofer', 'Almacén', 'Ventas', 'Cliente'
* `description` (TEXT)
* `created_at` (TIMESTAMPTZ, default `now()`)
* `updated_at` (TIMESTAMPTZ, default `now()`)
* *Unique Constraint*: `(tenant_id, name)`

### 4. `user_roles`
Mapping of users to roles.
* `user_id` (UUID, references `users_profile(id) on delete cascade`)
* `role_id` (UUID, references `roles(id) on delete cascade`)
* `tenant_id` (UUID, references `tenants(id) on delete cascade`)
* *Primary Key*: `(user_id, role_id)`

### 5. `role_permissions`
Granular permissions mapped to roles.
* `id` (UUID, Primary Key, default `gen_random_uuid()`)
* `tenant_id` (UUID, references `tenants(id) on delete cascade`)
* `role_id` (UUID, references `roles(id) on delete cascade`)
* `permission` (TEXT, Not Null) - e.g., 'orders:create', 'routes:view', 'incidents:resolve'
* `created_at` (TIMESTAMPTZ, default `now()`)
* *Unique Constraint*: `(role_id, permission)`

### 6. `ai_role_settings`
AI configuration and system prompts per role.
* `id` (UUID, Primary Key, default `gen_random_uuid()`)
* `tenant_id` (UUID, references `tenants(id) on delete cascade`)
* `role_id` (UUID, references `roles(id) on delete cascade`)
* `system_prompt` (TEXT, Not Null)
* `temperature` (NUMERIC, Default 0.7)
* `max_tokens` (INTEGER, Default 1000)
* `channel` (TEXT, Default 'all') - 'whatsapp', 'telegram', 'web', 'all'
* `created_at` (TIMESTAMPTZ, default `now()`)
* `updated_at` (TIMESTAMPTZ, default `now()`)
* *Unique Constraint*: `(role_id, channel)`

### 7. `customers`
Clients of the logistics companies.
* `id` (UUID, Primary Key, default `gen_random_uuid()`)
* `tenant_id` (UUID, references `tenants(id) on delete cascade`)
* `name` (TEXT, Not Null)
* `contact_email` (TEXT)
* `contact_phone` (TEXT)
* `address` (TEXT, Not Null)
* `latitude` (NUMERIC)
* `longitude` (NUMERIC)
* `status` (TEXT, Default 'active') - 'active', 'inactive'
* `created_at` (TIMESTAMPTZ, default `now()`)
* `updated_at` (TIMESTAMPTZ, default `now()`)

### 8. `vehicles`
Fleet vehicles.
* `id` (UUID, Primary Key, default `gen_random_uuid()`)
* `tenant_id` (UUID, references `tenants(id) on delete cascade`)
* `plate_number` (TEXT, Not Null)
* `model` (TEXT)
* `capacity_weight` (NUMERIC) - in kg or lbs
* `capacity_volume` (NUMERIC) - in m³
* `status` (TEXT, Default 'available') - 'available', 'in_use', 'maintenance'
* `created_at` (TIMESTAMPTZ, default `now()`)
* `updated_at` (TIMESTAMPTZ, default `now()`)
* *Unique Constraint*: `(tenant_id, plate_number)`

### 9. `routes`
Delivery routes.
* `id` (UUID, Primary Key, default `gen_random_uuid()`)
* `tenant_id` (UUID, references `tenants(id) on delete cascade`)
* `driver_id` (UUID, references `users_profile(id) on delete set null`)
* `vehicle_id` (UUID, references `vehicles(id) on delete set null`)
* `name` (TEXT, Not Null) - e.g. "Ruta Zona Norte - Chofer 1"
* `status` (TEXT, Default 'draft') - 'draft', 'optimized', 'active', 'completed', 'cancelled'
* `start_time` (TIMESTAMPTZ)
* `end_time` (TIMESTAMPTZ)
* `created_at` (TIMESTAMPTZ, default `now()`)
* `updated_at` (TIMESTAMPTZ, default `now()`)

### 10. `orders`
Invoices/orders for delivery.
* `id` (UUID, Primary Key, default `gen_random_uuid()`)
* `tenant_id` (UUID, references `tenants(id) on delete cascade`)
* `customer_id` (UUID, references `customers(id) on delete cascade`)
* `order_number` (TEXT, Not Null)
* `status` (TEXT, Default 'pending') - 'pending', 'assigned', 'in_transit', 'delivered', 'rejected', 'partially_delivered'
* `total_amount` (NUMERIC(12,2), Default 0.00)
* `items_summary` (TEXT) - raw items list or summary
* `special_instructions` (TEXT)
* `delivery_due_date` (DATE)
* `created_at` (TIMESTAMPTZ, default `now()`)
* `updated_at` (TIMESTAMPTZ, default `now()`)
* *Unique Constraint*: `(tenant_id, order_number)`

### 11. `deliveries`
Route-to-order associations and sequences.
* `id` (UUID, Primary Key, default `gen_random_uuid()`)
* `tenant_id` (UUID, references `tenants(id) on delete cascade`)
* `route_id` (UUID, references `routes(id) on delete cascade`)
* `order_id` (UUID, references `orders(id) on delete cascade`)
* `sequence_number` (INTEGER, Not Null)
* `status` (TEXT, Default 'pending') - 'pending', 'in_transit', 'delivered', 'rejected', 'partially_delivered', 'skipped'
* `estimated_arrival_time` (TIMESTAMPTZ)
* `actual_arrival_time` (TIMESTAMPTZ)
* `notes` (TEXT)
* `tracking_latitude` (NUMERIC)
* `tracking_longitude` (NUMERIC)
* `created_at` (TIMESTAMPTZ, default `now()`)
* `updated_at` (TIMESTAMPTZ, default `now()`)
* *Unique Constraint*: `(route_id, order_id)`

### 12. `incidents`
Field incidents logged during routes or warehouse operations.
* `id` (UUID, Primary Key, default `gen_random_uuid()`)
* `tenant_id` (UUID, references `tenants(id) on delete cascade`)
* `reported_by` (UUID, references `users_profile(id) on delete cascade`)
* `delivery_id` (UUID, references `deliveries(id) on delete set null`)
* `order_id` (UUID, references `orders(id) on delete set null`)
* `type` (TEXT, Not Null) - 'traffic', 'accident', 'mechanical_failure', 'customer_absent', 'rejected_delivery', 'damaged_goods', 'other'
* `description` (TEXT, Not Null)
* `status` (TEXT, Default 'reported') - 'reported', 'investigating', 'resolved', 'dismissed'
* `resolution` (TEXT)
* `resolved_at` (TIMESTAMPTZ)
* `resolved_by` (UUID, references `users_profile(id) on delete set null`)
* `created_at` (TIMESTAMPTZ, default `now()`)
* `updated_at` (TIMESTAMPTZ, default `now()`)

### 13. `approvals`
Requests requiring review from supervisors or gerencia.
* `id` (UUID, Primary Key, default `gen_random_uuid()`)
* `tenant_id` (UUID, references `tenants(id) on delete cascade`)
* `requested_by` (UUID, references `users_profile(id) on delete cascade`)
* `assigned_approver_id` (UUID, references `users_profile(id) on delete set null`)
* `related_type` (TEXT, Not Null) - 'order_rejection', 'delivery_exception', 'route_modification', 'other'
* `related_id` (UUID, Not Null)
* `description` (TEXT, Not Null)
* `status` (TEXT, Default 'pending') - 'pending', 'approved', 'rejected'
* `comment` (TEXT)
* `actioned_at` (TIMESTAMPTZ)
* `created_at` (TIMESTAMPTZ, default `now()`)
* `updated_at` (TIMESTAMPTZ, default `now()`)

### 14. `internal_notes`
Internal comments and annotations across various entities.
* `id` (UUID, Primary Key, default `gen_random_uuid()`)
* `tenant_id` (UUID, references `tenants(id) on delete cascade`)
* `author_id` (UUID, references `users_profile(id) on delete cascade`)
* `related_type` (TEXT, Not Null) - 'order', 'delivery', 'route', 'customer', 'incident'
* `related_id` (UUID, Not Null)
* `content` (TEXT, Not Null)
* `created_at` (TIMESTAMPTZ, default `now()`)
* `updated_at` (TIMESTAMPTZ, default `now()`)

### 15. `reminders`
Reminders scheduled for specific users.
* `id` (UUID, Primary Key, default `gen_random_uuid()`)
* `tenant_id` (UUID, references `tenants(id) on delete cascade`)
* `user_id` (UUID, references `users_profile(id) on delete cascade`)
* `title` (TEXT, Not Null)
* `description` (TEXT)
* `due_at` (TIMESTAMPTZ, Not Null)
* `status` (TEXT, Default 'pending') - 'pending', 'completed', 'dismissed'
* `created_at` (TIMESTAMPTZ, default `now()`)
* `updated_at` (TIMESTAMPTZ, default `now()`)

### 16. `conversation_logs`
Saves historical incoming and outgoing messages from communication channels.
* `id` (UUID, Primary Key, default `gen_random_uuid()`)
* `tenant_id` (UUID, references `tenants(id) on delete cascade`)
* `user_id` (UUID, references `users_profile(id) on delete set null`)
* `channel` (TEXT, Not Null) - 'whatsapp', 'telegram', 'web'
* `sender_address` (TEXT, Not Null) - phone number, telegram chat ID, etc.
* `message_direction` (TEXT, Not Null) - 'inbound', 'outbound'
* `raw_content` (TEXT, Not Null)
* `interpreted_intent` (TEXT) - e.g., 'report_accident', 'view_orders', 'customer_absent'
* `ai_response_metadata` (JSONB) - context tokens, temperature, confidence level
* `created_at` (TIMESTAMPTZ, default `now()`)

### 17. `action_logs`
Audit logs capturing operational modifications.
* `id` (UUID, Primary Key, default `gen_random_uuid()`)
* `tenant_id` (UUID, references `tenants(id) on delete cascade`)
* `user_id` (UUID, references `users_profile(id) on delete set null`)
* `action_type` (TEXT, Not Null) - e.g., 'create_order', 'update_delivery', 'approve_rejection', etc.
* `entity_type` (TEXT, Not Null) - e.g., 'orders', 'deliveries', 'approvals'
* `entity_id` (UUID)
* `payload` (JSONB) - JSON dump of modifications or context
* `ip_address` (TEXT)
* `created_at` (TIMESTAMPTZ, default `now()`)

---

## 3. Database Functions & RLS Helpers

To handle standard operations robustly, several Postgres functions are defined:

1. **`public.get_tenant_id()`**: 
   A `SECURITY DEFINER` function that first checks the current transaction setting for `request.jwt.claims` user metadata for optimal performance, and falls back to looking up the `users_profile` table.
2. **`public.has_permission(p_permission TEXT)`**:
   Determines if the current user profile has a role that contains the specific permission string within their tenant.
3. **`public.user_has_permission(p_user_id UUID, p_permission TEXT)`**:
   Determines if a specific user has the permission string. Great for API endpoints querying specific users.
4. **`public.handle_new_user()`**:
   Trigger function running `AFTER INSERT` on `auth.users` to automatically populate `public.users_profile` with the matching tenant (creating a new one if not supplied in metadata).

---

## 4. API Specification: AI Simulated Messaging Endpoint

### `/api/incoming-message`
An endpoint in Next.js + TypeScript representing the core of the IA operational assistant. It processes messages from drivers and clients.

#### Flow diagram:
1. Receive request with `channel`, `sender_address` (phone/ID), and `message`.
2. Locate user profile where `phone = sender_address` or `contact_phone = sender_address` (or matching custom mapping).
3. If no profile exists, return a generic friendly invitation message (or route to self-registration).
4. If a profile exists, fetch:
   * Tenant details and permissions.
   * Active roles for the user.
   * `ai_role_settings` prompt templates and settings for their primary role.
5. Identify basic intent using rule-based classification (or mock AI) for MVP:
   * "incidente", "choqué", "dañado" -> Classify as `report_incident`
   * "mis pedidos", "ordenes", "ruta" -> Classify as `view_route_details`
   * "rechazo", "no quiere" -> Classify as `request_rejection_approval`
6. Log incoming message into `conversation_logs`.
7. Execute automated operational operations based on intent:
   * E.g., if `report_incident`, insert a record into the `incidents` table and create a notification.
8. Compile custom role-based system prompts and call OpenAI/Anthropic/Gemini to generate a customized response matching their specific role authority.
9. Log outgoing message into `conversation_logs`.
10. Return the assistant response text.

This robust operational loop is fully detailed and implemented inside the SQL migrations and the typescript endpoints in this workspace.
