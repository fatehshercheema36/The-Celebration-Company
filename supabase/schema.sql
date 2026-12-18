-- Run in a new Supabase project. Review and test before production.
create table public.staff (user_id uuid primary key references auth.users(id) on delete cascade);
alter table public.staff enable row level security;
create policy staff_self on public.staff for select to authenticated using (user_id=auth.uid());
create table public.enquiries (id uuid primary key default gen_random_uuid(), owner_id uuid not null default auth.uid() references auth.users(id), created_at timestamptz not null default now(), event text not null check(length(event) between 1 and 100), city text not null check(length(city) between 1 and 100), phone text not null check(length(phone) between 3 and 40), details text not null default '' check(length(details)<=4000), status text not null default 'Requested' check(status in ('Requested','Confirmed','Consultation completed','Proposal sent','Contracted','Completed','Cancelled')));
alter table public.enquiries enable row level security;
revoke all on public.enquiries from anon, authenticated;
grant select on public.enquiries to authenticated;
grant insert(event,city,phone,details) on public.enquiries to authenticated;
grant update(status) on public.enquiries to authenticated;
create policy customer_insert on public.enquiries for insert to authenticated with check(owner_id=auth.uid() and status='Requested');
create policy customer_or_staff_read on public.enquiries for select to authenticated using(owner_id=auth.uid() or exists(select 1 from public.staff where user_id=auth.uid()));
create policy staff_update on public.enquiries for update to authenticated using(exists(select 1 from public.staff where user_id=auth.uid())) with check(exists(select 1 from public.staff where user_id=auth.uid()));
-- Add staff UUIDs manually via trusted SQL administrator; never from browser.
