-- =====================================================================
-- السلامة والمراجعة: توثيق الكشافين، مراجعة الفيديو بسبب واضح، البلاغات،
-- الحظر، سحب الموافقة، الإشعارات المقروءة، البحث المحفوظ، إقرار قواعد FIFA
-- يُشغَّل بعد 4_public_profiles.sql. إعادة تشغيله آمنة ولا تحذف بيانات.
-- =====================================================================
begin;

-- ---------------------------------------------------------------------
-- أعمدة جديدة
-- ---------------------------------------------------------------------
alter table public.players add column if not exists withdrawn integer not null default 0;
grant update (withdrawn, height_cm) on public.players to authenticated;

alter table public.videos add column if not exists reason_key text not null default '';

alter table public.scout_applications add column if not exists reason_key text not null default '';
alter table public.scout_applications add column if not exists reviewed_at timestamptz;
alter table public.scout_applications add column if not exists valid_until date;
-- الكشافون المعتمدون قبل هذا الملف: سنة من اليوم
update public.scout_applications set valid_until = current_date + interval '1 year'
where status = 'approved' and valid_until is null;

alter table public.notices add column if not exists read_at timestamptz;
grant update (read_at) on public.notices to authenticated;
drop policy if exists mark_notices on public.notices;
create policy mark_notices on public.notices for update to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

-- ---------------------------------------------------------------------
-- جداول جديدة
-- ---------------------------------------------------------------------
-- حظر ولي الأمر لكشّاف: يسري على كل أطفاله
create table if not exists public.scout_blocks(
  guardian_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  scout_id uuid not null references public.profiles(id) on delete cascade,
  scout_name text not null default '',
  created_at timestamptz not null default now(),
  primary key (guardian_id, scout_id)
);
create index if not exists idx_blocks_scout on public.scout_blocks(scout_id);

-- البلاغ يبقى بعد حذف الملف أو الحساب، لذلك لا يُحذف تبعاً لهما
create table if not exists public.reports(
  id bigint generated always as identity primary key,
  reporter uuid default auth.uid() references public.profiles(id) on delete set null,
  kind text not null check (kind in ('scout', 'video')),
  scout_id uuid references public.profiles(id) on delete set null,
  scout_name text not null default '',
  video_id bigint references public.videos(id) on delete set null,
  player_name text not null default '',
  reason_key text not null check (char_length(reason_key) between 1 and 40),
  details text not null default '' check (char_length(details) <= 2000),
  evidence text not null default '' check (char_length(evidence) <= 1000),
  urgency text not null default 'medium' check (urgency in ('low', 'medium', 'high', 'urgent')),
  status text not null default 'open' check (status in ('open', 'reviewing', 'resolved', 'dismissed')),
  created_at timestamptz not null default now(),
  reviewed_at timestamptz
);
create index if not exists idx_reports_reporter on public.reports(reporter);
create index if not exists idx_reports_scout on public.reports(scout_id);
create index if not exists idx_reports_video on public.reports(video_id);

create table if not exists public.saved_searches(
  id bigint generated always as identity primary key,
  scout_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  name text not null check (char_length(name) between 1 and 80),
  min_age integer not null default 11,
  max_age integer not null default 16,
  positions text[] not null default '{}' check (coalesce(array_length(positions, 1), 0) <= 20),
  foot_key text,
  country_key text,
  city_key text,
  min_height integer,
  max_height integer,
  with_video boolean not null default false,
  alert boolean not null default true,
  created_at timestamptz not null default now()
);
create index if not exists idx_searches_scout on public.saved_searches(scout_id);

-- سجل قرارات الإدارة والأحداث الحساسة. لا يحوي أسماء أطفال، ولا يُعدَّل ولا يُحذف من التطبيق
create table if not exists public.safety_log(
  id bigint generated always as identity primary key,
  action text not null,
  target text not null,
  reason_key text not null default '',
  note text not null default '',
  actor uuid,
  at timestamptz not null default now()
);

create table if not exists public.policy_acks(
  user_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  policy text not null check (char_length(policy) <= 40),
  version text not null check (char_length(version) <= 40),
  at timestamptz not null default now(),
  primary key (user_id, policy, version)
);

-- ---------------------------------------------------------------------
-- دوال مساعدة
-- ---------------------------------------------------------------------
-- كشّاف معتمد وتوثيقه غير منتهٍ
create or replace function private.is_scout() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.scout_applications a
    join public.profiles p on p.id = a.user_id
    where a.user_id = auth.uid() and a.status = 'approved' and p.role = 'scout'
      and (a.valid_until is null or a.valid_until >= current_date))
$$;

-- هل حظر صاحب هذا الملف الكشّافَ الحالي؟
create or replace function private.blocked_me(guardian uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.scout_blocks where guardian_id = guardian and scout_id = auth.uid())
$$;

-- الملف متاح للكشّاف الحالي: معتمد، والموافقة سارية، وولي الأمر لم يحظره.
-- تستخدمها سياسات الفيديو والطلبات والمحفوظات، فيسري الإخفاء عليها كلها
create or replace function private.player_verified(pid text) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.players p
    where p.id = pid and p.verified = 1 and p.withdrawn = 0 and not private.blocked_me(p.owner))
$$;

create or replace function private.can_watch(file_name text) returns boolean
language sql stable security definer set search_path = '' as $$
  select private.is_scout() and exists (
    select 1 from public.videos v
    where v.source = file_name and v.status = 'approved' and private.player_verified(v.player_id))
$$;

create or replace function private.notify_user(uid uuid, n_type text, n_title text, n_body text, n_args jsonb default '{}')
returns void language sql security definer set search_path = '' as $$
  insert into public.notices(user_id, type, title_key, body_key, args)
  select uid, n_type, n_title, n_body, n_args::text where uid is not null
$$;
revoke all on function private.notify_user(uuid, text, text, text, jsonb) from public;

create or replace function private.log(l_action text, l_target text, l_reason text default '', l_note text default '')
returns void language sql security definer set search_path = '' as $$
  insert into public.safety_log(action, target, reason_key, note, actor)
  values (l_action, l_target, coalesce(l_reason, ''), left(coalesce(l_note, ''), 1000), auth.uid())
$$;
revoke all on function private.log(text, text, text, text) from public;

-- تنبيه الكشافين الذين يطابق هذا اللاعب بحثهم المحفوظ
create or replace function private.match_searches(pid text, video_only boolean) returns void
language sql security definer set search_path = '' as $$
  insert into public.notices(user_id, type, title_key, body_key, args)
  select s.scout_id, 'searchMatch', 'n_match_t', 'n_match_b',
         jsonb_build_object('name', p.first_name, 'search', string_agg(s.name, '، '))::text
  from public.players p
  join public.saved_searches s on
        p.age between s.min_age and s.max_age
    and (cardinality(s.positions) = 0 or p.position_key = any(s.positions))
    and (s.foot_key is null or p.foot_key = s.foot_key)
    and (s.country_key is null or p.country_key = s.country_key)
    and (s.city_key is null or p.city_key = s.city_key)
    and (s.min_height is null or p.height_cm >= s.min_height)
    and (s.max_height is null or p.height_cm <= s.max_height)
  join public.scout_applications a on a.user_id = s.scout_id and a.status = 'approved'
    and (a.valid_until is null or a.valid_until >= current_date)
  where p.id = pid and p.verified = 1 and p.withdrawn = 0 and s.alert
    and (s.with_video or not video_only)
    and (not s.with_video or exists (select 1 from public.videos v where v.player_id = p.id and v.status = 'approved'))
    and not exists (select 1 from public.scout_blocks b where b.guardian_id = p.owner and b.scout_id = s.scout_id)
  group by s.scout_id, p.first_name
$$;
revoke all on function private.match_searches(text, boolean) from public;

-- ---------------------------------------------------------------------
-- المشغّلات
-- ---------------------------------------------------------------------
create or replace function private.guard_player() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if tg_op = 'INSERT' then
    new.owner := auth.uid();
    new.verified := 0;
    new.public_listed := 0;
    new.withdrawn := 0;
    return new;
  end if;
  if new.relation_key is distinct from old.relation_key then
    new.verified := 0;
  end if;
  -- سحب الموافقة يوقف العرض العام أيضاً، ولا يعود إلا بتفعيله من جديد
  if new.withdrawn = 1 then
    new.public_listed := 0;
  end if;
  return new;
end $$;

-- سحب الموافقة أو إعادتها، وتنبيه البحث المحفوظ عند ظهور الملف
create or replace function private.after_player_change() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if new.withdrawn = 1 and old.withdrawn = 0 then
    update public.scout_requests set status = 'rejected'
    where player_id = new.id and status in ('fresh', 'accepted');
    perform private.notify_user(new.owner, 'consentWithdrawn', 'n_withdrawn_t', 'n_withdrawn_b',
                                jsonb_build_object('name', new.first_name));
    perform private.log('consent_withdrawn', new.id);
  elsif new.withdrawn = 0 and old.withdrawn = 1 then
    perform private.notify_user(new.owner, 'consentRestored', 'n_restored_t', 'n_restored_b',
                                jsonb_build_object('name', new.first_name));
    perform private.log('consent_restored', new.id);
  end if;
  if new.verified = 1 and new.withdrawn = 0 and (old.verified = 0 or old.withdrawn = 1) then
    perform private.match_searches(new.id, false);
  end if;
  return null;
end $$;
drop trigger if exists after_player_change on public.players;
create trigger after_player_change after update of withdrawn, verified, relation_key on public.players
  for each row execute function private.after_player_change();

-- الحظر يقطع كل طلبات هذا الكشّاف فوراً، ومنها بيانات التواصل التي سبق قبولها
create or replace function private.fill_block() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  new.guardian_id := auth.uid();
  if not exists (select 1 from public.scout_requests r join public.players p on p.id = r.player_id
                 where r.scout_id = new.scout_id and p.owner = auth.uid()) then
    raise exception 'unknown_scout';
  end if;
  select coalesce(max(a.full_name), '') into new.scout_name
  from public.scout_applications a where a.user_id = new.scout_id;
  return new;
end $$;
drop trigger if exists fill_block on public.scout_blocks;
create trigger fill_block before insert on public.scout_blocks
  for each row execute function private.fill_block();

create or replace function private.after_block() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  update public.scout_requests r set status = 'rejected'
  from public.players p
  where p.id = r.player_id and p.owner = new.guardian_id and r.scout_id = new.scout_id
    and r.status in ('fresh', 'accepted');
  perform private.notify_user(new.guardian_id, 'scoutBlocked', 'n_blocked_t', 'n_blocked_b',
                              jsonb_build_object('name', new.scout_name));
  perform private.log('scout_blocked', new.scout_id::text);
  return null;
end $$;
drop trigger if exists after_block on public.scout_blocks;
create trigger after_block after insert on public.scout_blocks
  for each row execute function private.after_block();

-- بيانات الكشّاف في الطلب من ملفه المعتمد + حد يومي يمنع المراسلة الجماعية
create or replace function private.fill_scout_request() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if (select count(*) from public.scout_requests
      where scout_id = auth.uid() and requested_at > now() - interval '1 day') >= 10 then
    raise exception 'contact_limit';
  end if;
  new.scout_id := auth.uid();
  new.status := 'fresh';
  new.requested_at := now();
  new.date := to_char(now() at time zone 'Asia/Riyadh', 'YYYY-MM-DD');
  select a.full_name, a.scout_type, a.country_key, a.org_name
    into new.name, new.type_key, new.country_key, new.org_name
  from public.scout_applications a where a.user_id = auth.uid();
  new.name := coalesce(new.name, '');
  return new;
end $$;
alter table public.scout_requests add column if not exists requested_at timestamptz;

-- لا يعود الطلب للعمل ما دام الكشّاف محظوراً أو الموافقة مسحوبة
create or replace function private.guard_answer() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if new.status <> 'rejected' and exists (
    select 1 from public.players p where p.id = new.player_id and (p.withdrawn = 1 or exists (
      select 1 from public.scout_blocks b where b.guardian_id = p.owner and b.scout_id = new.scout_id))) then
    raise exception 'request_closed';
  end if;
  return new;
end $$;
drop trigger if exists guard_answer on public.scout_requests;
create trigger guard_answer before update of status on public.scout_requests
  for each row execute function private.guard_answer();

create or replace function private.after_answer() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if new.status = 'accepted' then
    perform private.notify_user(new.scout_id, 'contactAccepted', 'sd_al_accepted_t', 'n_contact_ok_b');
  else
    perform private.notify_user(new.scout_id, 'contactRejected', 'sd_al_rejected_t', 'sd_al_rejected_b');
  end if;
  return null;
end $$;
drop trigger if exists after_answer on public.scout_requests;
create trigger after_answer after update of status on public.scout_requests
  for each row when (old.status is distinct from new.status and new.status <> 'fresh')
  execute function private.after_answer();

create or replace function private.after_video_review() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  who uuid;
  a jsonb;
begin
  select p.owner, jsonb_build_object('name', p.first_name) into who, a
  from public.players p where p.id = new.player_id;
  if new.status = 'approved' then
    perform private.notify_user(who, 'videoApproved', 'n_approved_t', 'n_video_ok_b', a);
    if not exists (select 1 from public.videos v
                   where v.player_id = new.player_id and v.status = 'approved' and v.id <> new.id) then
      perform private.match_searches(new.player_id, true);
    end if;
  elsif new.reason_key <> '' then
    perform private.notify_user(who, 'videoRejected', 'n_rejected_t', 'n_video_bad_r',
                                a || jsonb_build_object('reason', new.reason_key));
  else
    perform private.notify_user(who, 'videoRejected', 'n_rejected_t', 'n_video_bad_b', a);
  end if;
  return null;
end $$;

-- البلاغ: المُبلِّغ والاسم والحالة تكتبها القاعدة، ولا يُقبل بلاغ عن شيء لا يراه المُبلِّغ
create or replace function private.fill_report() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  new.reporter := auth.uid();
  new.status := 'open';
  new.created_at := now();
  new.reviewed_at := null;
  new.scout_name := '';
  new.player_name := '';
  if (select count(*) from public.reports
      where reporter = auth.uid() and created_at > now() - interval '1 day') >= 20 then
    raise exception 'report_limit';
  end if;
  if new.kind = 'scout' then
    new.video_id := null;
    if not exists (select 1 from public.scout_requests r join public.players p on p.id = r.player_id
                   where r.scout_id = new.scout_id and p.owner = auth.uid()) then
      raise exception 'unknown_scout';
    end if;
    select coalesce(max(a.full_name), '') into new.scout_name
    from public.scout_applications a where a.user_id = new.scout_id;
  else
    new.scout_id := null;
    select p.first_name into new.player_name
    from public.videos v join public.players p on p.id = v.player_id
    where v.id = new.video_id and v.status = 'approved'
      and private.is_scout() and private.player_verified(p.id);
    if not found then
      raise exception 'unknown_video';
    end if;
  end if;
  return new;
end $$;
drop trigger if exists fill_report on public.reports;
create trigger fill_report before insert on public.reports
  for each row execute function private.fill_report();

create or replace function private.after_report() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  perform private.notify_user(new.reporter, 'reportReceived', 'n_report_t', 'n_report_b',
                              jsonb_build_object('id', new.id));
  return null;
end $$;
drop trigger if exists after_report on public.reports;
create trigger after_report after insert on public.reports
  for each row execute function private.after_report();

-- ---------------------------------------------------------------------
-- قرارات الإدارة: القرار والسبب والسجل والتنبيه في عملية واحدة
-- ---------------------------------------------------------------------
create or replace function private.need_admin() returns void
language plpgsql stable security definer set search_path = '' as $$
begin
  if not private.has_role('admin') then
    raise exception 'admins only' using errcode = '42501';
  end if;
end $$;

-- أي تغيير في حالة طلب الكشّاف (من هنا أو من نسخة أقدم من التطبيق)
create or replace function private.guard_application() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  new.reviewed_at := now();
  if new.status = 'approved' then
    new.valid_until := current_date + interval '1 year';
    new.reason_key := '';
  end if;
  return new;
end $$;
drop trigger if exists guard_application on public.scout_applications;
create trigger guard_application before update of status on public.scout_applications
  for each row execute function private.guard_application();

create or replace function private.after_application() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if new.status = 'approved' then
    perform private.notify_user(new.user_id, 'scoutApproved', 'n_scout_ok_t', 'n_scout_ok_b',
                                jsonb_build_object('date', new.valid_until));
  elsif new.status = 'rejected' then
    perform private.notify_user(new.user_id, 'scoutRejected', 'n_scout_bad_t', 'n_scout_bad_b',
                                jsonb_build_object('reason', coalesce(nullif(new.reason_key, ''), 'rr_other')));
  end if;
  return null;
end $$;
drop trigger if exists after_application on public.scout_applications;
create trigger after_application after update of status on public.scout_applications
  for each row execute function private.after_application();

-- اعتماد أو تجديد (approved)، أو رفض أو إيقاف (rejected)
create or replace function public.admin_review_scout(app_id bigint, new_status text, reason text, note text)
returns void language plpgsql security definer set search_path = '' as $$
declare was text;
begin
  perform private.need_admin();
  if new_status not in ('approved', 'rejected') or (new_status = 'rejected' and coalesce(reason, '') = '') then
    raise exception 'bad decision';
  end if;
  select status into was from public.scout_applications where id = app_id for update;
  if not found then raise exception 'not found'; end if;
  update public.scout_applications
  set status = new_status, reason_key = case when new_status = 'approved' then '' else left(reason, 40) end
  where id = app_id;
  perform private.log(case
    when new_status = 'approved' and was = 'approved' then 'scout_renewed'
    when new_status = 'approved' then 'scout_approved'
    when was = 'approved' then 'scout_suspended'
    else 'scout_rejected' end, 'SCV-' || app_id, reason, note);
end $$;

-- اعتماد فيديو، أو رفضه، أو إزالة فيديو سبق اعتماده
create or replace function public.admin_review_video(vid bigint, new_status text, reason text, note text)
returns void language plpgsql security definer set search_path = '' as $$
declare was text;
begin
  perform private.need_admin();
  if new_status not in ('approved', 'rejected') or (new_status = 'rejected' and coalesce(reason, '') = '') then
    raise exception 'bad decision';
  end if;
  select status into was from public.videos where id = vid for update;
  if not found then raise exception 'not found'; end if;
  update public.videos
  set status = new_status, reason_key = case when new_status = 'approved' then '' else left(reason, 40) end
  where id = vid;
  perform private.log(case
    when new_status = 'approved' then 'video_approved'
    when was = 'approved' then 'video_removed'
    else 'video_rejected' end, 'VD-' || vid, reason, note);
end $$;

-- إغلاق بلاغ. عند enforce يُوقف الكشّاف أو يُزال الفيديو في العملية نفسها
create or replace function public.admin_review_report(rid bigint, new_status text, enforce boolean, note text)
returns void language plpgsql security definer set search_path = '' as $$
declare
  r public.reports;
  app bigint;
begin
  perform private.need_admin();
  if new_status not in ('reviewing', 'resolved', 'dismissed') then raise exception 'bad decision'; end if;
  select * into r from public.reports where id = rid for update;
  if not found then raise exception 'not found'; end if;
  update public.reports
  set status = new_status, reviewed_at = case when new_status = 'reviewing' then null else now() end
  where id = rid;
  if enforce and new_status = 'resolved' then
    if r.kind = 'scout' then
      select id into app from public.scout_applications where user_id = r.scout_id and status = 'approved';
      if app is not null then
        perform public.admin_review_scout(app, 'rejected', 'sr_report', note);
      end if;
    elsif exists (select 1 from public.videos where id = r.video_id and status = 'approved') then
      perform public.admin_review_video(r.video_id, 'rejected', 'vr_report', note);
    end if;
  end if;
  perform private.log('report_' || new_status, 'RP-' || rid, r.reason_key, note);
  if new_status <> 'reviewing' then
    perform private.notify_user(r.reporter, 'reportResolved', 'n_report_done_t',
      case when enforce and new_status = 'resolved' then 'n_report_done_b' else 'n_report_closed_b' end,
      jsonb_build_object('id', rid));
  end if;
end $$;

revoke all on function public.admin_review_scout(bigint, text, text, text) from public, anon;
revoke all on function public.admin_review_video(bigint, text, text, text) from public, anon;
revoke all on function public.admin_review_report(bigint, text, boolean, text) from public, anon;
grant execute on function public.admin_review_scout(bigint, text, text, text) to authenticated;
grant execute on function public.admin_review_video(bigint, text, text, text) to authenticated;
grant execute on function public.admin_review_report(bigint, text, boolean, text) to authenticated;

-- ---------------------------------------------------------------------
-- الصلاحيات
-- ---------------------------------------------------------------------
do $$
declare t text;
begin
  foreach t in array array['scout_blocks', 'reports', 'saved_searches', 'safety_log', 'policy_acks'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('revoke all on public.%I from anon, authenticated', t);
    execute format('grant select on public.%I to authenticated', t);
  end loop;
end $$;
grant insert (scout_id), delete on public.scout_blocks to authenticated;
grant insert (kind, scout_id, video_id, reason_key, details, evidence, urgency) on public.reports to authenticated;
grant insert, delete on public.saved_searches to authenticated;
grant update (alert) on public.saved_searches to authenticated;
grant insert (policy, version) on public.policy_acks to authenticated;

drop policy if exists read_players on public.players;
create policy read_players on public.players for select to authenticated
  using (owner = (select auth.uid()) or (select private.has_role('admin'))
         or (verified = 1 and withdrawn = 0 and (select private.is_scout()) and not private.blocked_me(owner)));

drop policy if exists read_blocks on public.scout_blocks;
create policy read_blocks on public.scout_blocks for select to authenticated
  using (guardian_id = (select auth.uid()) or (select private.has_role('admin')));
drop policy if exists add_blocks on public.scout_blocks;
create policy add_blocks on public.scout_blocks for insert to authenticated
  with check (guardian_id = (select auth.uid()) and (select private.has_role('parent')));
drop policy if exists delete_blocks on public.scout_blocks;
create policy delete_blocks on public.scout_blocks for delete to authenticated
  using (guardian_id = (select auth.uid()));

drop policy if exists read_reports on public.reports;
create policy read_reports on public.reports for select to authenticated
  using (reporter = (select auth.uid()) or (select private.has_role('admin')));
drop policy if exists add_reports on public.reports;
create policy add_reports on public.reports for insert to authenticated
  with check (reporter = (select auth.uid()));

drop policy if exists read_searches on public.saved_searches;
create policy read_searches on public.saved_searches for select to authenticated
  using (scout_id = (select auth.uid()));
drop policy if exists add_searches on public.saved_searches;
create policy add_searches on public.saved_searches for insert to authenticated
  with check (scout_id = (select auth.uid()) and (select private.is_scout()));
drop policy if exists edit_searches on public.saved_searches;
create policy edit_searches on public.saved_searches for update to authenticated
  using (scout_id = (select auth.uid())) with check (scout_id = (select auth.uid()));
drop policy if exists delete_searches on public.saved_searches;
create policy delete_searches on public.saved_searches for delete to authenticated
  using (scout_id = (select auth.uid()));

drop policy if exists read_safety_log on public.safety_log;
create policy read_safety_log on public.safety_log for select to authenticated
  using ((select private.has_role('admin')));

drop policy if exists read_acks on public.policy_acks;
create policy read_acks on public.policy_acks for select to authenticated
  using (user_id = (select auth.uid()) or (select private.has_role('admin')));
drop policy if exists add_acks on public.policy_acks;
create policy add_acks on public.policy_acks for insert to authenticated
  with check (user_id = (select auth.uid()));

-- ---------------------------------------------------------------------
-- ما يراه العامة، وبيانات ولي الأمر
-- ---------------------------------------------------------------------
create or replace function public.public_players()
returns table (card_id text, first_name text, age integer, position_key text, foot_key text, country_key text)
language sql stable security definer set search_path = '' as $$
  select md5(p.id), split_part(btrim(p.first_name), ' ', 1), p.age, p.position_key, p.foot_key, p.country_key
  from public.players p
  where p.verified = 1 and p.public_listed = 1 and p.withdrawn = 0
  order by p.seq desc
  limit 60
$$;

create or replace function public.guardian_contact(req text)
returns table (full_name text, phone text, email text)
language sql stable security definer set search_path = '' as $$
  select g.full_name, g.phone, u.email::text
  from public.scout_requests r
  join public.players p on p.id = r.player_id
  join public.profiles g on g.id = p.owner
  join auth.users u on u.id = p.owner
  where r.id = req and r.scout_id = auth.uid() and r.status = 'accepted' and private.is_scout()
    and p.withdrawn = 0 and not private.blocked_me(p.owner)
$$;

commit;

notify pgrst, 'reload schema';