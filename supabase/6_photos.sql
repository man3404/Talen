-- =====================================================================
-- صور اللاعب، وقبول كل صيغ الفيديو
-- يُشغَّل بعد 5_safety.sql. إعادة تشغيله آمنة ولا تحذف بيانات.
-- الصور تُحفظ في جدول videos نفسه (kind = 'photo')، فتسري عليها قواعد
-- المراجعة والحظر وسحب الموافقة والبلاغات كما هي.
-- =====================================================================
begin;

alter table public.videos add column if not exists kind text not null default 'video';
alter table public.videos drop constraint if exists videos_kind_check;
alter table public.videos add constraint videos_kind_check check (kind in ('video', 'photo'));

-- المجلد الخاص نفسه: كل صيغ الفيديو + صورتان بصيغة موحدة يجهزها التطبيق
update storage.buckets
set public = false, allowed_mime_types = array['video/*', 'image/jpeg', 'image/png']
where id = 'videos';

-- 6 صور لكل لاعب كحد أعلى، ولا تُحسب المرفوضة
create or replace function private.guard_photo() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if new.kind = 'photo' and (select count(*) from public.videos
      where player_id = new.player_id and kind = 'photo' and status <> 'rejected') >= 6 then
    raise exception 'photo_limit';
  end if;
  return new;
end $$;
drop trigger if exists guard_photo on public.videos;
create trigger guard_photo before insert on public.videos
  for each row execute function private.guard_photo();

-- "لديه فيديو" في البحث المحفوظ تعني فيديو، لا صورة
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
    and (not s.with_video or exists (select 1 from public.videos v where v.player_id = p.id and v.status = 'approved' and v.kind = 'video'))
    and not exists (select 1 from public.scout_blocks b where b.guardian_id = p.owner and b.scout_id = s.scout_id)
  group by s.scout_id, p.first_name
$$;

create or replace function private.after_video_review() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  who uuid;
  a jsonb;
  word text := new.kind;  -- video أو photo، وهو جزء من مفتاح النص في التطبيق
begin
  select p.owner, jsonb_build_object('name', p.first_name) into who, a
  from public.players p where p.id = new.player_id;
  if new.status = 'approved' then
    perform private.notify_user(who, 'videoApproved',
      case word when 'photo' then 'n_photo_ok_t' else 'n_approved_t' end, 'n_' || word || '_ok_b', a);
    if word = 'video' and not exists (select 1 from public.videos v
        where v.player_id = new.player_id and v.status = 'approved' and v.kind = 'video' and v.id <> new.id) then
      perform private.match_searches(new.player_id, true);
    end if;
  elsif new.status = 'rejected' then
    perform private.notify_user(who, 'videoRejected',
      case word when 'photo' then 'n_photo_bad_t' else 'n_rejected_t' end,
      'n_' || word || case when new.reason_key <> '' then '_bad_r' else '_bad_b' end,
      case when new.reason_key <> '' then a || jsonb_build_object('reason', new.reason_key) else a end);
  end if;
  return null;
end $$;

create or replace function public.admin_review_video(vid bigint, new_status text, reason text, note text)
returns void language plpgsql security definer set search_path = '' as $$
declare
  was text;
  word text;
begin
  perform private.need_admin();
  if new_status not in ('approved', 'rejected') or (new_status = 'rejected' and coalesce(reason, '') = '') then
    raise exception 'bad decision';
  end if;
  select status, kind into was, word from public.videos where id = vid for update;
  if not found then raise exception 'not found'; end if;
  update public.videos
  set status = new_status, reason_key = case when new_status = 'approved' then '' else left(reason, 40) end
  where id = vid;
  perform private.log(case
    when new_status = 'approved' then word || '_approved'
    when was = 'approved' then word || '_removed'
    else word || '_rejected' end,
    case word when 'photo' then 'PH-' else 'VD-' end || vid, reason, note);
end $$;

commit;

notify pgrst, 'reload schema';
