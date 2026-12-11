-- Run once in Supabase SQL Editor. This does NOT delete bookings.
create table if not exists staff (
  user_id uuid primary key references auth.users on delete cascade,
  barber  int            -- 0 Omar, 1 Sami, 2 Yousef, empty = owner (sees all)
);
alter table staff enable row level security;
revoke all on staff from anon, authenticated;
grant select on staff to authenticated;
drop policy if exists "own row" on staff;
create policy "own row" on staff for select to authenticated using (user_id = auth.uid());

-- Only people listed in staff can see or cancel bookings
grant select, delete on bookings to authenticated;
drop policy if exists "staff read" on bookings;
create policy "staff read" on bookings for select to authenticated using (
  exists (select 1 from staff s where s.user_id = auth.uid() and (s.barber is null or s.barber = bookings.barber)));
drop policy if exists "staff cancel" on bookings;
create policy "staff cancel" on bookings for delete to authenticated using (
  exists (select 1 from staff s where s.user_id = auth.uid() and (s.barber is null or s.barber = bookings.barber)));

-- After adding a user (Authentication > Users), make them the owner:
-- insert into staff (user_id) select id from auth.users where email = 'owner@example.com';
-- Or one barber (here Sami):
-- insert into staff (user_id, barber) select id, 1 from auth.users where email = 'sami@example.com';
