-- =====================================================================
-- عرض الموهبة للعامة + بيانات التواصل بعد قبول ولي الأمر
-- يُشغَّل بعد 2_schema.sql. إعادة تشغيله آمنة ولا تحذف بيانات.
-- =====================================================================
begin;

-- مغلق افتراضياً: لا يظهر الملف للعامة حتى يفعّله ولي الأمر
alter table public.players add column if not exists public_listed integer not null default 0;
grant update (public_listed) on public.players to authenticated;

alter table public.scout_requests add column if not exists org_name text;

create or replace function private.guard_player() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if tg_op = 'INSERT' then
    new.owner := auth.uid();
    new.verified := 0;
    new.public_listed := 0;
  elsif new.relation_key is distinct from old.relation_key then
    new.verified := 0;
  end if;
  return new;
end $$;

create or replace function private.fill_scout_request() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  new.scout_id := auth.uid();
  new.status := 'fresh';
  new.date := to_char(now() at time zone 'Asia/Riyadh', 'YYYY-MM-DD');
  select a.full_name, a.scout_type, a.country_key, a.org_name
    into new.name, new.type_key, new.country_key, new.org_name
  from public.scout_applications a where a.user_id = auth.uid();
  new.name := coalesce(new.name, '');
  return new;
end $$;

-- ما يراه الزائر، ولا شيء غيره: بلا مدينة ولا نادٍ ولا فيديو ولا معرّف حقيقي،
-- وأول كلمة فقط من الاسم. الشرط: ملف معتمد + موافقة ولي الأمر على العرض
create or replace function public.public_players()
returns table (card_id text, first_name text, age integer, position_key text, foot_key text, country_key text)
language sql stable security definer set search_path = '' as $$
  select md5(p.id), split_part(btrim(p.first_name), ' ', 1), p.age, p.position_key, p.foot_key, p.country_key
  from public.players p
  where p.verified = 1 and p.public_listed = 1
  order by p.seq desc
  limit 60
$$;
revoke all on function public.public_players() from public;
grant execute on function public.public_players() to anon, authenticated;

-- بيانات ولي الأمر: للكشّاف صاحب الطلب فقط، وما دام الطلب مقبولاً
create or replace function public.guardian_contact(req text)
returns table (full_name text, phone text, email text)
language sql stable security definer set search_path = '' as $$
  select g.full_name, g.phone, u.email::text
  from public.scout_requests r
  join public.players p on p.id = r.player_id
  join public.profiles g on g.id = p.owner
  join auth.users u on u.id = p.owner
  where r.id = req and r.scout_id = auth.uid() and r.status = 'accepted' and private.is_scout()
$$;
revoke all on function public.guardian_contact(text) from public, anon;
grant execute on function public.guardian_contact(text) to authenticated;

commit;

notify pgrst, 'reload schema';
