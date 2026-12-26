-- =====================================================================
-- يحذف جداول النسخة التجريبية وكل ما فيها + الحسابات المجهولة.
-- تحذير: الحذف نهائي. شغّله مرة واحدة فقط قبل 2_schema.sql،
-- ولا تشغّله أبداً بعد أن يسجّل مستخدمون حقيقيون.
-- =====================================================================
begin;

drop table if exists
  public.settings, public.verification_audit, public.verification_requests,
  public.parent_accounts, public.scout_applications, public.contact_requests,
  public.saved_players, public.notices, public.scout_requests,
  public.videos, public.players
  cascade;

delete from auth.users where is_anonymous;

commit;
