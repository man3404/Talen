-- =====================================================================
-- Talent Scout • موهبة — الحسابات والجداول والصلاحيات
-- يُشغَّل مرة واحدة في SQL Editor على قاعدة فارغة (بعد 1_remove_demo.sql).
--
-- من يرى ماذا (تفرضه القاعدة نفسها عبر RLS وليس التطبيق فقط):
--   الزائر      : لا شيء. يرسل نموذج اهتمام الأندية فقط
--   ولي الأمر   : أطفاله وفيديوهاتهم وطلباتهم وتنبيهاته
--   الكشّاف     : بعد اعتماد الإدارة: اللاعبون المعتمدون وفيديوهاتهم المعتمدة
--   الإدارة     : كل شيء، وهي وحدها من يعتمد أو يرفض
-- =====================================================================
begin;

-- ---------------------------------------------------------------------
-- الجداول
-- ---------------------------------------------------------------------
create table public.profiles(
  id uuid primary key references auth.users(id) on delete cascade,
  role text not null default 'parent' check (role in ('parent', 'scout', 'admin')),
  full_name text not null default '',
  phone text not null default '',
  country_key text,
  relation text,
  created_at timestamptz not null default now()
);

create table public.players(
  id text primary key,
  owner uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  seq bigint generated always as identity,
  first_name text not null check (char_length(first_name) between 1 and 60),
  age integer not null check (age between 11 and 16),
  position_key text not null,
  secondary_position_key text,
  city_key text,
  country_key text,
  foot_key text,
  jersey integer,
  height_cm integer,
  weight_kg integer,
  club_key text,
  years_playing integer,
  vision integer,
  pass integer,
  dribble integer,
  color bigint,
  featured integer not null default 0,
  relation_key text not null default 'rel_other',
  verified integer not null default 0,
  created_at text
);
create index idx_players_owner on public.players(owner);

create table public.videos(
  id bigint generated always as identity primary key,
  player_id text not null references public.players(id) on delete cascade,
  title_key text not null,
  custom_title text,
  duration text,
  status text not null default 'pending' check (status in ('approved', 'pending', 'rejected')),
  highlight integer not null default 0,
  description text check (char_length(description) <= 2000),
  source text unique,
  created_at text
);
create index idx_videos_player on public.videos(player_id);

create table public.scout_applications(
  id bigint generated always as identity primary key,
  user_id uuid not null unique references public.profiles(id) on delete cascade,
  full_name text not null,
  nationality text,
  country_key text,
  city text,
  phone text,
  email text,
  scout_type text,
  org_name text,
  experience integer,
  regions text,
  website text,
  status text not null default 'pending' check (status in ('pending', 'approved', 'rejected')),
  created_at text
);

create table public.scout_requests(
  id text primary key,
  seq bigint generated always as identity,
  player_id text not null references public.players(id) on delete cascade,
  scout_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  name text not null default '',
  type_key text,
  country_key text,
  date text,
  status text not null default 'fresh' check (status in ('fresh', 'accepted', 'rejected')),
  unique (scout_id, player_id)
);
create index idx_scout_requests_player on public.scout_requests(player_id);

create table public.saved_players(
  scout_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  player_id text not null references public.players(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (scout_id, player_id)
);
create index idx_saved_players_player on public.saved_players(player_id);

-- يكتبها السيرفر فقط (المشغّلات أدناه)
create table public.notices(
  id bigint generated always as identity primary key,
  user_id uuid not null references public.profiles(id) on delete cascade,
  type text not null,
  title_key text not null,
  body_key text not null,
  args text,
  created_at timestamptz not null default now()
);
create index idx_notices_user on public.notices(user_id);

create table public.verification_requests(
  id text primary key,
  seq bigint generated always as identity,
  player_id text not null references public.players(id) on delete cascade,
  guardian_name text not null,
  name_on_doc text,
  relation_key text,
  child_name text,
  child_age integer,
  position_key text,
  city_key text,
  country_key text,
  email text,
  phone text,
  doc_type text,
  has_proof integer not null default 0,
  video_seconds integer,
  status text not null default 'pending' check (status in ('pending', 'approved', 'rejected')),
  reason_key text,
  note text,
  created_at text,
  reviewed_at text,
  review_seconds integer
);
create index idx_verification_player on public.verification_requests(player_id);
create unique index one_pending_verification on public.verification_requests(player_id) where status = 'pending';

-- بلا ربط بالطلب: يبقى السجل بعد حذف ملف الطفل، ولا يحوي أسماء
create table public.verification_audit(
  id text primary key,
  seq bigint generated always as identity,
  request_id text not null,
  approved integer not null,
  reason_key text,
  at text,
  reviewer uuid
);

create table public.club_interests(
  id bigint generated always as identity primary key,
  club_name text not null check (char_length(club_name) between 1 and 200),
  country text not null check (char_length(country) <= 100),
  contact_name text not null check (char_length(contact_name) <= 200),
  email text not null check (char_length(email) <= 200),
  message text not null default '' check (char_length(message) <= 2000),
  created_at timestamptz not null default now()
);

-- ---------------------------------------------------------------------
-- دوال مساعدة (في مخطط خاص غير مكشوف عبر الـ API)
-- ---------------------------------------------------------------------
create schema if not exists private;
revoke all on schema private from public;
grant usage on schema private to authenticated;

create or replace function private.has_role(r text) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.profiles where id = auth.uid() and role = r)
$$;

-- كشّاف اعتمدته الإدارة
create or replace function private.is_scout() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.scout_applications a
    join public.profiles p on p.id = a.user_id
    where a.user_id = auth.uid() and a.status = 'approved' and p.role = 'scout')
$$;

create or replace function private.owns_player(pid text) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.players where id = pid and owner = auth.uid())
$$;

create or replace function private.player_verified(pid text) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.players where id = pid and verified = 1)
$$;

-- هل يحق لكشّاف معتمد مشاهدة هذا الملف؟
create or replace function private.can_watch(file_name text) returns boolean
language sql stable security definer set search_path = '' as $$
  select private.is_scout() and exists (
    select 1 from public.videos v
    join public.players p on p.id = v.player_id
    where v.source = file_name and v.status = 'approved' and p.verified = 1)
$$;

create or replace function private.notify(pid text, n_type text, n_title text, n_body text) returns void
language sql security definer set search_path = '' as $$
  insert into public.notices(user_id, type, title_key, body_key, args)
  select owner, n_type, n_title, n_body, jsonb_build_object('name', first_name)::text
  from public.players where id = pid
$$;
revoke all on function private.notify(text, text, text, text) from public;

-- ---------------------------------------------------------------------
-- المشغّلات
-- ---------------------------------------------------------------------
-- حساب جديد: ينشئ الملف، وللكشّاف طلب اعتماد بحالة "قيد المراجعة".
-- لا يمكن طلب دور الإدارة من التطبيق.
create or replace function private.handle_new_user() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  m jsonb := coalesce(new.raw_user_meta_data, '{}'::jsonb);
  a jsonb := coalesce(m -> 'application', '{}'::jsonb);
  r text := case when m ->> 'role' = 'scout' then 'scout' else 'parent' end;
begin
  if coalesce(new.is_anonymous, false) then
    return new;
  end if;

  insert into public.profiles(id, role, full_name, phone, country_key, relation)
  values (new.id, r, left(coalesce(m ->> 'full_name', ''), 200), left(coalesce(m ->> 'phone', ''), 40),
          left(m ->> 'country_key', 40), left(m ->> 'relation', 100));

  if r = 'scout' then
    insert into public.scout_applications(user_id, full_name, nationality, country_key, city, phone, email,
                                          scout_type, org_name, experience, regions, website, created_at)
    values (new.id, left(coalesce(m ->> 'full_name', ''), 200), left(a ->> 'nationality', 100),
            left(a ->> 'country_key', 40), left(a ->> 'city', 100), left(m ->> 'phone', 40), new.email,
            left(a ->> 'scout_type', 40), left(a ->> 'org_name', 200),
            case when a ->> 'experience' ~ '^[0-9]{1,2}$' then (a ->> 'experience')::integer else 0 end,
            left(a ->> 'regions', 500), left(a ->> 'website', 300),
            to_char(now() at time zone 'Asia/Riyadh', 'YYYY-MM-DD'));
  end if;
  return new;
end $$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function private.handle_new_user();

-- ملف الطفل يبدأ غير معتمد دائماً، وتغيير صلة القرابة يلغي الاعتماد
create or replace function private.guard_player() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if tg_op = 'INSERT' then
    new.owner := auth.uid();
    new.verified := 0;
  elsif new.relation_key is distinct from old.relation_key then
    new.verified := 0;
  end if;
  return new;
end $$;
create trigger guard_player before insert or update on public.players
  for each row execute function private.guard_player();

-- بيانات الكشّاف في الطلب تؤخذ من طلبه المعتمد، لا من التطبيق
create or replace function private.fill_scout_request() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  new.scout_id := auth.uid();
  new.status := 'fresh';
  new.date := to_char(now() at time zone 'Asia/Riyadh', 'YYYY-MM-DD');
  select a.full_name, a.scout_type, a.country_key into new.name, new.type_key, new.country_key
  from public.scout_applications a where a.user_id = auth.uid();
  new.name := coalesce(new.name, '');
  return new;
end $$;
create trigger fill_scout_request before insert on public.scout_requests
  for each row execute function private.fill_scout_request();

create or replace function private.after_scout_request() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  perform private.notify(new.player_id, 'scoutRequest', 'n_scout_t', 'n_scout_for_b');
  return null;
end $$;
create trigger after_scout_request after insert on public.scout_requests
  for each row execute function private.after_scout_request();

create or replace function private.after_video_review() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if new.status = 'approved' then
    perform private.notify(new.player_id, 'videoApproved', 'n_approved_t', 'n_video_ok_b');
  else
    perform private.notify(new.player_id, 'videoRejected', 'n_rejected_t', 'n_video_bad_b');
  end if;
  return null;
end $$;
create trigger after_video_review after update of status on public.videos
  for each row when (old.status is distinct from new.status and new.status <> 'pending')
  execute function private.after_video_review();

-- قرار التحقق: سجل التدقيق + حالة ملف الطفل + التنبيه في عملية واحدة
create or replace function private.after_verification_review() returns trigger
language plpgsql security definer set search_path = '' as $$
declare ok boolean := new.status = 'approved';
begin
  insert into public.verification_audit(id, request_id, approved, reason_key, at, reviewer)
  values ('au_' || gen_random_uuid(), new.id, case when ok then 1 else 0 end,
          coalesce(new.reason_key, ''), new.reviewed_at, auth.uid());
  if ok then
    -- لا يُعتمد الملف إذا تغيّرت صلة القرابة بعد إرسال الطلب
    update public.players set verified = 1
    where id = new.player_id and relation_key = new.relation_key;
    perform private.notify(new.player_id, 'verifyApproved', 'n_verify_ok_t', 'n_verify_ok_b');
  else
    perform private.notify(new.player_id, 'verifyRejected', 'n_verify_bad_t', 'n_verify_bad_b');
  end if;
  return null;
end $$;
create trigger after_verification_review after update of status on public.verification_requests
  for each row when (old.status = 'pending' and new.status <> 'pending')
  execute function private.after_verification_review();

-- ---------------------------------------------------------------------
-- الصلاحيات: كل شيء مغلق، ثم نفتح المطلوب فقط
-- ---------------------------------------------------------------------
do $$
declare t text;
begin
  foreach t in array array[
    'profiles', 'players', 'videos', 'scout_applications', 'scout_requests', 'saved_players',
    'notices', 'verification_requests', 'verification_audit', 'club_interests'
  ] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('revoke all on public.%I from anon, authenticated', t);
    execute format('grant select on public.%I to authenticated', t);
  end loop;
end $$;

grant update (full_name, phone) on public.profiles to authenticated;
grant insert, delete on public.players to authenticated;
grant update (first_name, age, position_key, relation_key) on public.players to authenticated;
grant insert, delete on public.videos to authenticated;
grant update (status) on public.videos to authenticated;
grant update (status) on public.scout_applications to authenticated;
grant insert on public.scout_requests to authenticated;
grant update (status) on public.scout_requests to authenticated;
grant insert, delete on public.saved_players to authenticated;
grant insert, delete on public.verification_requests to authenticated;
grant update (status, reason_key, note, reviewed_at, review_seconds) on public.verification_requests to authenticated;
grant insert on public.club_interests to anon, authenticated;

-- الحسابات
create policy read_profile on public.profiles for select to authenticated
  using (id = (select auth.uid()) or (select private.has_role('admin')));
create policy edit_profile on public.profiles for update to authenticated
  using (id = (select auth.uid())) with check (id = (select auth.uid()));

-- اللاعبون
create policy read_players on public.players for select to authenticated
  using (owner = (select auth.uid()) or (select private.has_role('admin'))
         or (verified = 1 and (select private.is_scout())));
create policy add_players on public.players for insert to authenticated
  with check (owner = (select auth.uid()) and (select private.has_role('parent')));
create policy edit_players on public.players for update to authenticated
  using (owner = (select auth.uid())) with check (owner = (select auth.uid()));
create policy delete_players on public.players for delete to authenticated
  using (owner = (select auth.uid()));

-- الفيديوهات
create policy read_videos on public.videos for select to authenticated
  using ((select private.has_role('admin')) or private.owns_player(player_id)
         or (status = 'approved' and (select private.is_scout()) and private.player_verified(player_id)));
create policy add_videos on public.videos for insert to authenticated
  with check (status = 'pending' and private.owns_player(player_id)
              and (source is null or source like (select auth.uid())::text || '/%'));
create policy review_videos on public.videos for update to authenticated
  using ((select private.has_role('admin'))) with check ((select private.has_role('admin')));
create policy delete_videos on public.videos for delete to authenticated
  using (private.owns_player(player_id));

-- طلبات اعتماد الكشافين
create policy read_applications on public.scout_applications for select to authenticated
  using (user_id = (select auth.uid()) or (select private.has_role('admin')));
create policy review_applications on public.scout_applications for update to authenticated
  using ((select private.has_role('admin'))) with check ((select private.has_role('admin')));

-- طلبات التواصل
create policy read_requests on public.scout_requests for select to authenticated
  using (scout_id = (select auth.uid()) or (select private.has_role('admin')) or private.owns_player(player_id));
create policy add_requests on public.scout_requests for insert to authenticated
  with check ((select private.is_scout()) and scout_id = (select auth.uid()) and private.player_verified(player_id));
create policy answer_requests on public.scout_requests for update to authenticated
  using (private.owns_player(player_id)) with check (private.owns_player(player_id));

-- المحفوظات
create policy read_saved on public.saved_players for select to authenticated
  using (scout_id = (select auth.uid()));
create policy add_saved on public.saved_players for insert to authenticated
  with check (scout_id = (select auth.uid()) and (select private.is_scout()) and private.player_verified(player_id));
create policy delete_saved on public.saved_players for delete to authenticated
  using (scout_id = (select auth.uid()));

-- التنبيهات
create policy read_notices on public.notices for select to authenticated
  using (user_id = (select auth.uid()));

-- التحقق من ولي الأمر
create policy read_verifications on public.verification_requests for select to authenticated
  using ((select private.has_role('admin')) or private.owns_player(player_id));
create policy add_verifications on public.verification_requests for insert to authenticated
  with check (status = 'pending' and private.owns_player(player_id));
create policy review_verifications on public.verification_requests for update to authenticated
  using (status = 'pending' and (select private.has_role('admin')))
  with check ((select private.has_role('admin')));
create policy cancel_verifications on public.verification_requests for delete to authenticated
  using (status = 'pending' and private.owns_player(player_id));
create policy read_audit on public.verification_audit for select to authenticated
  using ((select private.has_role('admin')));

-- اهتمام الأندية: يرسله أي زائر، ولا يقرأه إلا الإدارة
create policy add_club_interest on public.club_interests for insert to anon, authenticated with check (true);
create policy read_club_interest on public.club_interests for select to authenticated
  using ((select private.has_role('admin')));

-- ---------------------------------------------------------------------
-- ملفات الفيديو: مجلد خاص غير عام، حد الملف 50 ميجابايت (حد الخطة المجانية)
-- ---------------------------------------------------------------------
insert into storage.buckets(id, name, public, file_size_limit, allowed_mime_types)
values ('videos', 'videos', false, 52428800, array['video/*'])
on conflict (id) do update
  set public = false, file_size_limit = excluded.file_size_limit, allowed_mime_types = excluded.allowed_mime_types;

create policy talent_read_files on storage.objects for select to authenticated
  using (bucket_id = 'videos' and ((storage.foldername(name))[1] = (select auth.uid())::text
         or (select private.has_role('admin')) or private.can_watch(name)));
create policy talent_add_files on storage.objects for insert to authenticated
  with check (bucket_id = 'videos' and (storage.foldername(name))[1] = (select auth.uid())::text
              and (select private.has_role('parent')));
create policy talent_delete_files on storage.objects for delete to authenticated
  using (bucket_id = 'videos' and (storage.foldername(name))[1] = (select auth.uid())::text);

commit;

notify pgrst, 'reload schema';
