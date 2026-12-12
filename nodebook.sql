create table if not exists nodebook_listings (
  owner uuid primary key references auth.users on delete cascade default auth.uid(),
  long_name text, short_name text, node_id text, hw text, role text, cx text,
  chapter text, area text, bio text, url text, updated_at timestamptz default now()
);
alter table nodebook_listings enable row level security;
drop policy if exists "anyone can read" on nodebook_listings;
create policy "anyone can read" on nodebook_listings for select using (true);
drop policy if exists "add your own" on nodebook_listings;
create policy "add your own" on nodebook_listings for insert to authenticated with check (owner = auth.uid());
drop policy if exists "edit your own" on nodebook_listings;
create policy "edit your own" on nodebook_listings for update to authenticated using (owner = auth.uid()) with check (owner = auth.uid());
drop policy if exists "remove your own" on nodebook_listings;
create policy "remove your own" on nodebook_listings for delete to authenticated using (owner = auth.uid());
grant select on nodebook_listings to anon, authenticated;
grant insert, update, delete on nodebook_listings to authenticated;

create table if not exists nodebook_requests (
  id bigserial primary key, name text, area text, contact text, need text, msg text,
  at timestamptz default now()
);
alter table nodebook_requests enable row level security;
drop policy if exists "anyone can send" on nodebook_requests;
create policy "anyone can send" on nodebook_requests for insert to anon, authenticated with check (true);
grant insert on nodebook_requests to anon, authenticated;
grant usage, select on sequence nodebook_requests_id_seq to anon, authenticated;
