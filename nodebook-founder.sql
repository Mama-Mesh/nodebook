-- NodeBook founder badge + automatic founder friendship (the "Tom from MySpace" feature).
-- Run AFTER nodebook-profiles.sql. Supabase: SQL Editor -> New query -> paste -> Run. Safe to run again.
-- If your NodeBook account uses a different email, change it on the line marked CHANGE ME.

-- Badges people can see but only you (in Supabase) can give out
create table if not exists nodebook_badges (
  owner uuid primary key references auth.users on delete cascade,
  label text not null
);
alter table nodebook_badges enable row level security;
drop policy if exists "anyone can see badges" on nodebook_badges;
create policy "anyone can see badges" on nodebook_badges for select using (true);
grant select on nodebook_badges to anon, authenticated;

insert into nodebook_badges (owner, label)
select id, 'Founder' from auth.users where lower(email) = lower('technicallychelsea@yahoo.com')  -- CHANGE ME if needed
on conflict (owner) do update set label = excluded.label;

-- Everyone who creates a profile starts out friends with the founder
create or replace function nodebook_founder_friends() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into nodebook_friends (requester, addressee, status)
  select b.owner, new.owner, 'accepted' from nodebook_badges b
  where b.label = 'Founder' and b.owner <> new.owner
    and not exists (select 1 from nodebook_friends f where f.requester = new.owner and f.addressee = b.owner)
  on conflict (requester, addressee) do update set status = 'accepted';
  return new;
end $$;
drop trigger if exists nodebook_welcome_friend on nodebook_listings;
create trigger nodebook_welcome_friend after insert on nodebook_listings
  for each row execute function nodebook_founder_friends();

-- Make the founder friends with everyone already listed
insert into nodebook_friends (requester, addressee, status)
select b.owner, l.owner, 'accepted'
from nodebook_badges b cross join nodebook_listings l
where b.label = 'Founder' and l.owner <> b.owner
  and not exists (select 1 from nodebook_friends f where f.requester = l.owner and f.addressee = b.owner)
on conflict (requester, addressee) do update set status = 'accepted';
update nodebook_friends f set status = 'accepted'
from nodebook_badges b where b.label = 'Founder' and f.addressee = b.owner;
