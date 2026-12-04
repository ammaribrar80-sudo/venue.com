begin;

create table if not exists public.wedding_inquiries (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  name text not null check (char_length(btrim(name)) between 1 and 100),
  contact text not null check (char_length(btrim(contact)) between 3 and 120),
  example_id text not null check (char_length(btrim(example_id)) between 1 and 100),
  example_name text not null check (char_length(btrim(example_name)) between 1 and 120),
  category text not null check (char_length(btrim(category)) between 1 and 80),
  city text not null check (char_length(btrim(city)) between 1 and 80),
  event_date date,
  guest_count integer check (guest_count between 1 and 100000),
  budget_band text not null default '' check (char_length(budget_band) <= 60),
  message text not null default '' check (char_length(message) <= 500)
);

create table if not exists public.vendor_applications (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  business_name text not null check (char_length(btrim(business_name)) between 1 and 100),
  contact text not null check (char_length(btrim(contact)) between 3 and 120),
  category text not null check (char_length(btrim(category)) between 1 and 80),
  city text not null check (char_length(btrim(city)) between 1 and 80),
  locality text not null default '' check (char_length(locality) <= 120),
  budget_band text not null default '' check (char_length(budget_band) <= 60),
  price_info text not null default '' check (char_length(price_info) <= 120),
  description text not null default '' check (char_length(description) <= 500)
);

alter table public.wedding_inquiries enable row level security;
alter table public.vendor_applications enable row level security;

revoke all on table public.wedding_inquiries from public, anon, authenticated;
revoke all on table public.vendor_applications from public, anon, authenticated;
grant usage on schema public to anon;

grant insert (name, contact, example_id, example_name, category, city, event_date, guest_count, budget_band, message)
  on table public.wedding_inquiries to anon;
grant insert (business_name, contact, category, city, locality, budget_band, price_info, description)
  on table public.vendor_applications to anon;

drop policy if exists public_submit_wedding_inquiries on public.wedding_inquiries;
create policy public_submit_wedding_inquiries
  on public.wedding_inquiries
  for insert
  to anon
  with check (true);

drop policy if exists public_submit_vendor_applications on public.vendor_applications;
create policy public_submit_vendor_applications
  on public.vendor_applications
  for insert
  to anon
  with check (true);

commit;
