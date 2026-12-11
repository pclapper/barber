-- Run in Supabase: SQL Editor
-- WARNING: the two drop lines delete any old bookings
drop view if exists taken;
drop table if exists bookings;

create table bookings (
  id        bigint generated always as identity primary key,
  name      text not null check (char_length(name) between 1 and 60),
  phone     text not null check (phone ~ '^07[0-9]{8}$'),
  note      text check (char_length(note) <= 200),
  barber    int  not null check (barber between 0 and 2),
  day       date not null check (extract(dow from day) <> 5),
  hour      int  not null check (hour between 10 and 21),
  services  text not null check (char_length(services) <= 200),
  unique (barber, day, hour),
  constraint one_per_day unique (phone, day)
);

alter table bookings enable row level security;
create policy "anyone can book" on bookings for insert to anon with check (
  -- only future times, up to 7 days ahead (Amman time)
  day + make_time(hour, 0, 0) > now() at time zone 'Asia/Amman'
  and day <= (now() at time zone 'Asia/Amman')::date + 7
);
revoke all on bookings from anon, authenticated;
grant insert on bookings to anon;

create view taken as select barber, day, hour from bookings;
revoke all on taken from anon, authenticated;
grant select on taken to anon;
