begin;

create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

alter table public.admin_users enable row level security;

revoke all on table public.admin_users from public, anon, authenticated;
grant usage on schema public to authenticated;
grant select on table public.admin_users to authenticated;
grant select on table public.wedding_inquiries to authenticated;
grant select on table public.vendor_applications to authenticated;

drop policy if exists admin_users_read_self on public.admin_users;
create policy admin_users_read_self
  on public.admin_users
  for select
  to authenticated
  using (user_id = (select auth.uid()));

drop policy if exists admins_read_wedding_inquiries on public.wedding_inquiries;
create policy admins_read_wedding_inquiries
  on public.wedding_inquiries
  for select
  to authenticated
  using (
    exists (
      select 1
      from public.admin_users
      where user_id = (select auth.uid())
    )
  );

drop policy if exists admins_read_vendor_applications on public.vendor_applications;
create policy admins_read_vendor_applications
  on public.vendor_applications
  for select
  to authenticated
  using (
    exists (
      select 1
      from public.admin_users
      where user_id = (select auth.uid())
    )
  );

commit;
