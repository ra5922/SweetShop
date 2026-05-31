-- ═══════════════════════════════════════════════════════════
--  SWEET SHOP — SUPABASE DATABASE SETUP
--  Run this entire file in: Supabase → SQL Editor → New Query
-- ═══════════════════════════════════════════════════════════

-- 1. USERS TABLE
create table if not exists public.users (
  id          uuid primary key references auth.users(id) on delete cascade,
  email       text not null,
  name        text not null,
  phone       text,
  role        text not null default 'customer' check (role in ('owner', 'customer')),
  address     text,
  created_at  timestamptz default now()
);

-- 2. PRODUCTS TABLE
create table if not exists public.products (
  id            uuid primary key default gen_random_uuid(),
  name          text not null,
  description   text,
  price         numeric(10,2) not null check (price >= 0),
  category      text not null,
  image_url     text,
  is_available  boolean default true,
  stock         int default 0 check (stock >= 0),
  unit          text default 'per piece',
  created_at    timestamptz default now(),
  updated_at    timestamptz default now()
);

-- 3. ORDERS TABLE
create table if not exists public.orders (
  id               uuid primary key,
  customer_id      uuid references public.users(id) on delete set null,
  customer_name    text not null,
  customer_phone   text,
  items            jsonb not null,   -- array of cart items snapshot
  total_amount     numeric(10,2) not null,
  status           text default 'pending'
                   check (status in ('pending','confirmed','preparing','ready','delivered','cancelled')),
  payment_status   text default 'pending' check (payment_status in ('pending','paid','failed')),
  payment_id       text,
  delivery_address text,
  notes            text,
  created_at       timestamptz default now(),
  updated_at       timestamptz default now()
);

-- ═══════════════════════════════════════════════════════════
--  ROW LEVEL SECURITY (RLS)
-- ═══════════════════════════════════════════════════════════

alter table public.users    enable row level security;
alter table public.products enable row level security;
alter table public.orders   enable row level security;

-- USERS policies
create policy "Users can read their own profile"
  on public.users for select using (auth.uid() = id);

create policy "Users can update their own profile"
  on public.users for update using (auth.uid() = id);

create policy "Users can insert their own profile"
  on public.users for insert with check (auth.uid() = id);

create policy "Owners can read all users"
  on public.users for select
  using (exists (select 1 from public.users where id = auth.uid() and role = 'owner'));

-- PRODUCTS policies
create policy "Anyone authenticated can read products"
  on public.products for select using (auth.role() = 'authenticated');

create policy "Owners can insert products"
  on public.products for insert
  with check (exists (select 1 from public.users where id = auth.uid() and role = 'owner'));

create policy "Owners can update products"
  on public.products for update
  using (exists (select 1 from public.users where id = auth.uid() and role = 'owner'));

create policy "Owners can delete products"
  on public.products for delete
  using (exists (select 1 from public.users where id = auth.uid() and role = 'owner'));

-- ORDERS policies
create policy "Customers can read their own orders"
  on public.orders for select using (customer_id = auth.uid());

create policy "Customers can insert orders"
  on public.orders for insert with check (customer_id = auth.uid());

create policy "Owners can read all orders"
  on public.orders for select
  using (exists (select 1 from public.users where id = auth.uid() and role = 'owner'));

create policy "Owners can update orders"
  on public.orders for update
  using (exists (select 1 from public.users where id = auth.uid() and role = 'owner'));

-- ═══════════════════════════════════════════════════════════
--  STORAGE BUCKET (run separately or in dashboard)
-- ═══════════════════════════════════════════════════════════
-- Go to Supabase → Storage → New Bucket
-- Name: product-images
-- Public bucket: YES (so images load without auth)
--
-- Then add this policy for authenticated uploads:
-- insert into storage.policies ...
-- OR just use the Supabase dashboard UI to allow:
--   INSERT for authenticated users
--   SELECT for all (public)

-- ═══════════════════════════════════════════════════════════
--  MAKE YOURSELF AN OWNER
--  After registering with the app, run this query:
-- ═══════════════════════════════════════════════════════════
-- update public.users set role = 'owner' where email = 'your@email.com';

-- ═══════════════════════════════════════════════════════════
--  SAMPLE DATA (optional — for testing)
-- ═══════════════════════════════════════════════════════════
insert into public.products (name, description, price, category, image_url, is_available, stock, unit)
values
  ('Kaju Katli',   'Premium cashew fudge made with pure ghee and silver varak', 80,  'Mithai',    '', true, 100, 'per 100g'),
  ('Gulab Jamun',  'Soft milk-solid dumplings soaked in rose-flavoured sugar syrup', 30, 'Mithai', '', true, 200, 'per piece'),
  ('Rasgulla',     'Spongy cottage cheese balls in light sugar syrup',              25, 'Mithai',  '', true, 150, 'per piece'),
  ('Besan Ladoo',  'Traditional gram-flour sweets with ghee and cardamom',          50, 'Mithai',  '', true, 80,  'per 100g'),
  ('Mixed Dry Fruits Box', 'Assorted cashews, almonds, raisins and pistachios',    350, 'Dry Fruits','', true, 30, 'per 250g'),
  ('Soan Papdi',   'Flaky cardamom-flavoured sweet — perfect gift box',             120, 'Mithai',  '', true, 60,  'per 200g')
on conflict do nothing;
