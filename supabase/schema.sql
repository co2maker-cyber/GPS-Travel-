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
