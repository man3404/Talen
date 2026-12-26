/// إعدادات الاتصال بمشروع Supabase (talent_scout).
///
/// ضع هنا المفتاح العام فقط (Publishable / anon). هذا المفتاح مصمم ليكون داخل
/// التطبيق، والحماية تأتي من سياسات RLS في supabase/schema.sql.
/// لا تضع أبداً مفتاح secret / service_role ولا كلمة مرور القاعدة.
class SupabaseConfig {
  SupabaseConfig._();

  static const url = 'https://bquidwesibxrjsvbrbka.supabase.co';

  /// من لوحة Supabase: Settings → API Keys → Publishable key
  static const publishableKey = 'sb_publishable___qnbCP66UaFWJrryj0f2g_r15KwKYw';

  /// بدون مفتاح يعمل التطبيق بالتخزين المحلي كما كان
  static bool get isConfigured => publishableKey.isNotEmpty;
}
