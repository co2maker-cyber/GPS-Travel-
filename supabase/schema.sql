-- 여행 기록장: 친구와 함께 기록하기 서버 설정
-- Supabase 대시보드 → SQL Editor → New query 에 전체를 붙여 넣고 Run 을 누르세요.
-- 여러 번 실행해도 괜찮아요.

-- 초대 코드 만들기 (헷갈리는 0/O, 1/I/L 제외 6자리)
create or replace function public.gen_code() returns text
language plpgsql volatile set search_path = public as $$
declare
  abc text := 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  c text;
begin
  loop
    c := '';
    for i in 1..6 loop
      c := c || substr(abc, 1 + floor(random() * length(abc))::int, 1);
    end loop;
    exit when not exists (select 1 from public.trips where code = c);
  end loop;
  return c;
end $$;

create table if not exists public.trips (
  id          text primary key check (id ~ '^[A-Za-z0-9_-]{4,64}$'),
  code        text unique,
  title       text not null default '',
  start_date  text,
  end_date    text,
  friends     text[] not null default '{}',
  created_by  uuid default auth.uid(),
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

create table if not exists public.members (
  trip_id    text not null references public.trips(id) on delete cascade,
  user_id    uuid not null default auth.uid(),
  name       text not null default '',
  joined_at  timestamptz not null default now(),
  primary key (trip_id, user_id)
);

create table if not exists public.stops (
  id          text primary key check (id ~ '^[A-Za-z0-9_-]{2,64}$'),
  trip_id     text not null references public.trips(id) on delete cascade,
  name        text not null default '',
  time        text,
  lat         double precision,
  lng         double precision,
  note        text not null default '',
  ord         double precision not null default 0,
  created_by  uuid default auth.uid(),
  updated_at  timestamptz not null default now()
);

create table if not exists public.photos (
  id          text primary key check (id ~ '^[A-Za-z0-9_-]{2,64}$'),
  trip_id     text not null references public.trips(id) on delete cascade,
  stop_id     text,
  lat         double precision,
  lng         double precision,
  time        text,
  cap         text not null default '',
  path        text,
  created_by  uuid default auth.uid(),
  updated_at  timestamptz not null default now()
);

create index if not exists stops_trip_idx   on public.stops(trip_id);
create index if not exists photos_trip_idx  on public.photos(trip_id);
create index if not exists members_user_idx on public.members(user_id);

-- 이 여행의 멤버인지
create or replace function public.is_member(t text) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.members where trip_id = t and user_id = auth.uid());
$$;

-- 여행을 만들면 만든 사람을 멤버로 넣고 초대 코드를 붙여요
create or replace function public.on_trip_insert() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.code is null then new.code := public.gen_code(); end if;
  new.created_by := auth.uid();
  return new;
end $$;
create or replace function public.after_trip_insert() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.members(trip_id, user_id) values (new.id, auth.uid()) on conflict do nothing;
  return new;
end $$;
drop trigger if exists trips_before_insert on public.trips;
create trigger trips_before_insert before insert on public.trips for each row execute function public.on_trip_insert();
drop trigger if exists trips_after_insert on public.trips;
create trigger trips_after_insert after insert on public.trips for each row execute function public.after_trip_insert();

create or replace function public.touch() returns trigger language plpgsql as $$
begin new.updated_at := now(); return new; end $$;
drop trigger if exists trips_touch on public.trips;
create trigger trips_touch before update on public.trips for each row execute function public.touch();
drop trigger if exists stops_touch on public.stops;
create trigger stops_touch before update on public.stops for each row execute function public.touch();
drop trigger if exists photos_touch on public.photos;
create trigger photos_touch before update on public.photos for each row execute function public.touch();

-- 초대 코드로 참여
create or replace function public.join_trip(p_code text, p_name text) returns text
language plpgsql security definer set search_path = public as $$
declare t text; n text := nullif(trim(coalesce(p_name, '')), '');
begin
  if auth.uid() is null then raise exception 'login required'; end if;
  select id into t from public.trips where code = upper(trim(p_code));
  if t is null then raise exception 'invalid code'; end if;
  insert into public.members(trip_id, user_id, name) values (t, auth.uid(), coalesce(n, '친구'))
    on conflict (trip_id, user_id) do update set name = excluded.name;
  if n is not null then
    update public.trips set friends = friends || n where id = t and not (n = any(friends));
  end if;
  return t;
end $$;
revoke all on function public.join_trip(text, text) from public, anon;
grant execute on function public.join_trip(text, text) to authenticated;

-- 접근 규칙: 같은 여행의 멤버만 보고 고칠 수 있어요
alter table public.trips   enable row level security;
alter table public.members enable row level security;
alter table public.stops   enable row level security;
alter table public.photos  enable row level security;

drop policy if exists trips_select on public.trips;
create policy trips_select on public.trips for select to authenticated using (created_by = auth.uid() or public.is_member(id));
drop policy if exists trips_insert on public.trips;
create policy trips_insert on public.trips for insert to authenticated with check (true);
drop policy if exists trips_update on public.trips;
create policy trips_update on public.trips for update to authenticated using (public.is_member(id)) with check (public.is_member(id));
drop policy if exists trips_delete on public.trips;
create policy trips_delete on public.trips for delete to authenticated using (created_by = auth.uid());

drop policy if exists members_select on public.members;
create policy members_select on public.members for select to authenticated using (public.is_member(trip_id));
drop policy if exists members_update on public.members;
create policy members_update on public.members for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
drop policy if exists members_delete on public.members;
create policy members_delete on public.members for delete to authenticated using (user_id = auth.uid());

drop policy if exists stops_all on public.stops;
create policy stops_all on public.stops for all to authenticated using (public.is_member(trip_id)) with check (public.is_member(trip_id));
drop policy if exists photos_all on public.photos;
create policy photos_all on public.photos for all to authenticated using (public.is_member(trip_id)) with check (public.is_member(trip_id));

-- 사진 저장소 (비공개). 파일 경로는 "여행ID/사진ID.jpg"
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('photos', 'photos', false, 10485760, array['image/jpeg'])
on conflict (id) do nothing;

drop policy if exists photos_read on storage.objects;
create policy photos_read on storage.objects for select to authenticated
  using (bucket_id = 'photos' and public.is_member((storage.foldername(name))[1]));
drop policy if exists photos_write on storage.objects;
create policy photos_write on storage.objects for insert to authenticated
  with check (bucket_id = 'photos' and public.is_member((storage.foldername(name))[1]));
drop policy if exists photos_update on storage.objects;
create policy photos_update on storage.objects for update to authenticated
  using (bucket_id = 'photos' and public.is_member((storage.foldername(name))[1]));
drop policy if exists photos_delete on storage.objects;
create policy photos_delete on storage.objects for delete to authenticated
  using (bucket_id = 'photos' and public.is_member((storage.foldername(name))[1]));

-- 실시간 알림 (친구가 올리면 바로 보이게)
do $$ begin
  begin alter publication supabase_realtime add table public.trips;   exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.stops;   exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.photos;  exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.members; exception when duplicate_object then null; end;
end $$;

-- ─────────────────────────────────────────────
-- GPS 이동 경로 (사람(기기)마다 한 줄씩, 서로 덮어쓰지 않아요)
create table if not exists public.tracks (
  trip_id     text not null references public.trips(id) on delete cascade,
  user_id     uuid not null default auth.uid(),
  data        jsonb not null default '[]',
  updated_at  timestamptz not null default now(),
  primary key (trip_id, user_id)
);
drop trigger if exists tracks_touch on public.tracks;
create trigger tracks_touch before update on public.tracks for each row execute function public.touch();
alter table public.tracks enable row level security;
drop policy if exists tracks_select on public.tracks;
create policy tracks_select on public.tracks for select to authenticated using (public.is_member(trip_id));
drop policy if exists tracks_insert on public.tracks;
create policy tracks_insert on public.tracks for insert to authenticated with check (user_id = auth.uid() and public.is_member(trip_id));
drop policy if exists tracks_update on public.tracks;
create policy tracks_update on public.tracks for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid() and public.is_member(trip_id));
drop policy if exists tracks_delete on public.tracks;
create policy tracks_delete on public.tracks for delete to authenticated using (user_id = auth.uid());

-- ─────────────────────────────────────────────
-- 내 기기 연결: 휴대폰 앱과 웹처럼 내 기기끼리 모든 여행을 자동으로 맞춰요
create table if not exists public.links (
  code        text primary key,
  created_at  timestamptz not null default now()
);
create table if not exists public.link_members (
  code       text not null references public.links(code) on delete cascade,
  user_id    uuid not null unique,
  joined_at  timestamptz not null default now(),
  primary key (code, user_id)
);
alter table public.links        enable row level security;  -- 정책 없음: 아래 함수로만 사용
alter table public.link_members enable row level security;

create or replace function public.gen_link_code() returns text
language plpgsql volatile set search_path = public as $$
declare abc text := 'ABCDEFGHJKMNPQRSTUVWXYZ23456789'; c text;
begin
  loop
    c := '';
    for i in 1..8 loop c := c || substr(abc, 1 + floor(random() * length(abc))::int, 1); end loop;
    exit when not exists (select 1 from public.links where code = c);
  end loop;
  return c;
end $$;

-- 같은 연결 그룹의 기기들이 서로의 여행에 모두 들어가게 하고, 내 여행 목록을 돌려줘요
create or replace function public.sync_link() returns setof text
language plpgsql security definer set search_path = public as $$
declare c text;
begin
  if auth.uid() is null then raise exception 'login required'; end if;
  select code into c from public.link_members where user_id = auth.uid();
  if c is not null then
    insert into public.members(trip_id, user_id, name)
      select distinct on (m.trip_id, g.user_id) m.trip_id, g.user_id, m.name
      from public.link_members s
      join public.members m on m.user_id = s.user_id
      join public.link_members g on g.code = s.code
      where s.code = c
      on conflict do nothing;
  end if;
  return query select trip_id from public.members where user_id = auth.uid();
end $$;

create or replace function public.my_link() returns text
language sql stable security definer set search_path = public as $$
  select code from public.link_members where user_id = auth.uid();
$$;

create or replace function public.create_link() returns text
language plpgsql security definer set search_path = public as $$
declare c text;
begin
  if auth.uid() is null then raise exception 'login required'; end if;
  select code into c from public.link_members where user_id = auth.uid();
  if c is not null then return c; end if;
  c := public.gen_link_code();
  insert into public.links(code) values (c);
  insert into public.link_members(code, user_id) values (c, auth.uid());
  return c;
end $$;

create or replace function public.join_link(p_code text) returns text
language plpgsql security definer set search_path = public as $$
declare c text := upper(trim(coalesce(p_code, '')));
begin
  if auth.uid() is null then raise exception 'login required'; end if;
  if not exists (select 1 from public.links where code = c) then raise exception 'invalid code'; end if;
  delete from public.link_members where user_id = auth.uid();
  insert into public.link_members(code, user_id) values (c, auth.uid());
  perform public.sync_link();
  return c;
end $$;

create or replace function public.leave_link() returns void
language plpgsql security definer set search_path = public as $$
declare c text;
begin
  delete from public.link_members where user_id = auth.uid() returning code into c;
  if c is not null and not exists (select 1 from public.link_members where code = c) then
    delete from public.links where code = c;
  end if;
end $$;

-- 여행 지우기/나가기: 나(와 연결된 내 기기들)를 여행에서 빼고, 남은 사람이 없으면 여행을 지워요
create or replace function public.drop_trip(p_trip text) returns boolean
language plpgsql security definer set search_path = public as $$
declare c text;
begin
  if auth.uid() is null then raise exception 'login required'; end if;
  if not public.is_member(p_trip) then return false; end if;
  select code into c from public.link_members where user_id = auth.uid();
  delete from public.members where trip_id = p_trip
    and (user_id = auth.uid() or user_id in (select user_id from public.link_members where code = c));
  if not exists (select 1 from public.members where trip_id = p_trip) then
    delete from public.trips where id = p_trip;
    return true;
  end if;
  return false;
end $$;

revoke all on function public.sync_link()      from public, anon;
revoke all on function public.my_link()        from public, anon;
revoke all on function public.create_link()    from public, anon;
revoke all on function public.join_link(text)  from public, anon;
revoke all on function public.leave_link()     from public, anon;
revoke all on function public.drop_trip(text)  from public, anon;
grant execute on function public.sync_link()     to authenticated;
grant execute on function public.my_link()       to authenticated;
grant execute on function public.create_link()   to authenticated;
grant execute on function public.join_link(text) to authenticated;
grant execute on function public.leave_link()    to authenticated;
grant execute on function public.drop_trip(text) to authenticated;

do $$ begin
  begin alter publication supabase_realtime add table public.tracks; exception when duplicate_object then null; end;
end $$;

-- ─────────────────────────────────────────────
-- 만난 날(D+일): 연결된 내 기기끼리 맞춰요. 더 나중에 바꾼 값이 이겨요(met_at = 바꾼 시각, ms)
alter table public.links add column if not exists met    text;
alter table public.links add column if not exists met_at bigint not null default 0;

create or replace function public.link_met() returns table(met text, met_at bigint)
language sql stable security definer set search_path = public as $$
  select l.met, l.met_at from public.links l
  join public.link_members m on m.code = l.code
  where m.user_id = auth.uid();
$$;

create or replace function public.set_link_met(p_met text, p_at bigint) returns void
language plpgsql security definer set search_path = public as $$
declare v text := nullif(trim(coalesce(p_met, '')), '');
begin
  if auth.uid() is null then raise exception 'login required'; end if;
  if v is not null and v !~ '^\d{4}-\d{2}-\d{2}$' then raise exception 'invalid date'; end if;
  update public.links set met = v, met_at = p_at
   where code = (select code from public.link_members where user_id = auth.uid())
     and p_at > met_at;
end $$;

revoke all on function public.link_met()                    from public, anon;
revoke all on function public.set_link_met(text, bigint)    from public, anon;
grant execute on function public.link_met()                 to authenticated;
grant execute on function public.set_link_met(text, bigint) to authenticated;
