-- Food Quest Ghana fast-food starter database (Supabase/Postgres)
create extension if not exists pgcrypto;

create table if not exists public.menu_categories (
  id uuid primary key default gen_random_uuid(), name text not null unique, sort_order int not null default 0, created_at timestamptz not null default now()
);
create table if not exists public.menu_items (
  id uuid primary key default gen_random_uuid(), slug text unique not null, name text not null, description text,
  category text not null, min_price numeric(10,2) not null check(min_price >= 0), max_price numeric(10,2) not null check(max_price >= min_price),
  available boolean not null default true, preorder_only boolean not null default false, image_url text, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.toppings (
  id uuid primary key default gen_random_uuid(), name text unique not null, min_price numeric(10,2) not null check(min_price >= 0), max_price numeric(10,2) not null check(max_price >= min_price), available boolean not null default true
);
create table if not exists public.vegetables (
  id uuid primary key default gen_random_uuid(), name text unique not null, available boolean not null default true
);
create table if not exists public.customers (
  id uuid primary key default gen_random_uuid(), auth_user_id uuid unique, name text not null, phone text not null, email text, created_at timestamptz not null default now()
);
create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(), order_number text unique not null, customer_id uuid references public.customers(id), customer_name text not null, phone text not null,
  items jsonb not null, subtotal numeric(10,2) not null check(subtotal >= 0), total numeric(10,2) not null check(total >= 0),
  payment_method text not null, payment_status text not null default 'pending', delivery_method text not null, address text,
  status text not null default 'new', created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.order_items (
  id uuid primary key default gen_random_uuid(), order_id uuid not null references public.orders(id) on delete cascade,
  menu_item_id uuid references public.menu_items(id), item_name text not null, portion text not null, base_price numeric(10,2) not null,
  pepper_percent int not null check(pepper_percent between 1 and 100), vegetables text[] not null default '{}', toppings jsonb not null default '[]',
  allergies text, notes text, line_total numeric(10,2) not null
);
create table if not exists public.preorders (
  id uuid primary key default gen_random_uuid(), order_id uuid references public.orders(id) on delete cascade, requested_date date not null, requested_time text, status text not null default 'pending', created_at timestamptz not null default now()
);
create table if not exists public.conversations (
  id uuid primary key default gen_random_uuid(), customer_id uuid references public.customers(id), customer_name text, phone text,
  status text not null default 'open', assigned_staff uuid, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(), conversation_id uuid references public.conversations(id) on delete cascade,
  sender_id uuid, sender_name text not null, content text not null, created_at timestamptz not null default now(), read_at timestamptz
);
create table if not exists public.payments (
  id uuid primary key default gen_random_uuid(), order_id uuid references public.orders(id) on delete cascade,
  provider text, provider_reference text unique, amount numeric(10,2) not null, currency text not null default 'GHS',
  status text not null default 'pending', created_at timestamptz not null default now()
);
create table if not exists public.refunds (
  id uuid primary key default gen_random_uuid(), payment_id uuid references public.payments(id), order_id uuid references public.orders(id),
  amount numeric(10,2) not null, reason text, status text not null default 'requested', created_at timestamptz not null default now()
);
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade, display_name text, role text not null default 'customer' check(role in ('customer','staff','admin')), created_at timestamptz not null default now()
);

insert into public.menu_items(slug,name,description,category,min_price,max_price,preorder_only) values
('indomie','Special Indomie','Loaded noodles with customisable veggies and extras','Noodles',25,60,false),
('spaghetti','Spaghetti','Saucy spaghetti with vegetables and optional protein','Noodles',30,70,false),
('fried-rice','Fried Rice','Ghana-style fried rice','Rice',35,90,false),
('jollof','Ghana Jollof','Smoky Ghanaian jollof rice','Rice',35,90,false),
('banku-otro','Banku & Otro Stew','Banku paired with rich otro stew','Local favourites',35,100,false),
('fried-yam','Fried Yam (Pre-order)','Golden fried yam, scheduled in advance','Pre-orders',25,60,true)
on conflict(slug) do nothing;
insert into public.toppings(name,min_price,max_price) values ('Fried chicken',20,45),('Gizzard',15,35),('Fried egg',5,12),('Canned beef',10,25) on conflict(name) do nothing;
insert into public.vegetables(name) values ('Cabbage'),('Carrots'),('Green pepper'),('Onions'),('Tomatoes'),('Spring onions'),('Cucumber') on conflict(name) do nothing;
-- RLS enabled. These demo policies permit public menu browsing and order/message creation.
-- Before live launch, replace open insert policies with authenticated/customer validation and add admin-only policies.
alter table public.menu_items enable row level security;
alter table public.toppings enable row level security;
alter table public.vegetables enable row level security;
alter table public.orders enable row level security;
alter table public.messages enable row level security;
alter table public.conversations enable row level security;
create policy "public can read available menu" on public.menu_items for select using (available=true);
create policy "public can read available toppings" on public.toppings for select using (available=true);
create policy "public can read available veggies" on public.vegetables for select using (available=true);
create policy "demo order insert" on public.orders for insert with check (true);
create policy "demo chat message insert" on public.messages for insert with check (true);
create policy "demo chat read" on public.messages for select using (true);
-- Enable Supabase Realtime for messages in the dashboard (Database -> Replication) or uncomment:
-- alter publication supabase_realtime add table public.messages;
