# Talent Scout • موهبة — نسخة Flutter

تحويل صفحات HTML (منصة مواهب كرة القدم 11–16 سنة) إلى تطبيق Flutter يعمل على الجوال والتابلت والويب.
يدعم ثلاث لغات (العربية RTL / English / Français) مع مبدّل لغة في كل شاشة.

## التشغيل

```bash
cd talent_scout
flutter create . --platforms=android,ios,web,windows --project-name talent_scout
flutter pub get
flutter run            # أو: flutter run -d chrome  /  flutter run -d windows
```

أمر `flutter create .` يولّد مجلدات المنصّات فقط (android / ios / web / windows) ولا يغيّر ملفات `lib`.

## القاعدة السحابية والحسابات (Supabase)

1. في SQL Editor نفّذ بالترتيب: `supabase/1_remove_demo.sql` (يحذف الجداول التجريبية، مرة واحدة فقط) ثم `supabase/2_schema.sql` ثم `supabase/4_public_profiles.sql`.
2. في Authentication → Sign In / Providers أغلق **Allow anonymous sign-ins**.
3. المدير: سجّل حساباً عادياً من التطبيق، ثم ضع بريده في `supabase/3_make_admin.sql` ونفّذه.
4. المفتاح العام (Publishable) في `lib/data/db/supabase_config.dart`. لا تضع مفتاح secret / service_role.

| الحساب | يرى |
|---|---|
| زائر | الصفحات العامة، وبطاقة مختصرة (الاسم الأول، العمر، المركز، القدم، الدولة) لمن فعّلها ولي أمره |
| ولي أمر | أطفاله وفيديوهاتهم وطلباتهم وتنبيهاته |
| كشّاف | بعد اعتماد الإدارة: اللاعبون المعتمدون وفيديوهاتهم المعتمدة، ورقم ولي الأمر وبريده بعد قبوله الطلب |
| إدارة | كل شيء، وهي وحدها من يعتمد أو يرفض |

- الصلاحيات تفرضها القاعدة (RLS)، والواجهة تخفي فقط ما لا يخص الحساب.
- الفيديوهات في مجلد خاص (Storage) وتُفتح برابط مؤقت، والحد 50 ميجابايت للملف.
- وثيقة ولي الأمر وفيديو الإقرار ورمز الجوال ما زالت محاكاة ولا تُرفع.
- تأكيد البريد يحتاج خادم بريد خاص (Authentication → SMTP) قبل الإطلاق.
- إفراغ `publishableKey` يعيد التطبيق إلى الوضع المحلي ببيانات تجريبية وبلا حسابات.

## تطبيق الإدارة

تطبيق مستقل من المشروع نفسه، نقطة تشغيله `lib/main_admin.dart` ولا يفتح إلا لحساب مدير:

```bash
flutter run -t lib/main_admin.dart -d chrome
flutter build apk -t lib/main_admin.dart
flutter build web -t lib/main_admin.dart -o build/web_admin
```

عند النشر على GitHub Pages يُبنى تلقائياً على `https://USERNAME.github.io/REPO/admin/`.

على أندرويد له معرّف مستقل (`.admin`) فيُثبَّت بجانب التطبيق الأساسي. ملف الـ APK يُكتب في المكان نفسه لكلا التطبيقين، فانسخه قبل بناء الآخر.

## التخزين المحلي (SQLite)

- الملف: `talent_scout.db` — يُنشأ تلقائياً عند أول تشغيل ويُملأ بالبيانات التجريبية.
- كل شيء يُحفظ ويبقى بعد إغلاق التطبيق: تسجيل اللاعبين وأولياء الأمور، تسجيل الكشافين، الفيديوهات، طلبات التواصل، القبول والرفض، التنبيهات، اللاعبون المحفوظون، واللغة.
- Android / iOS: SQLite (`sqflite`) — Windows / macOS / Linux: SQLite (`sqflite_common_ffi`).
- **الويب:** تخزين المتصفح المحلي (`shared_preferences` → localStorage) — يعمل على أي استضافة بدون ملفات wasm أو إعدادات سيرفر، ويبقى بعد تحديث الصفحة.
- إذا تعذّر فتح القاعدة لأي سبب، يعمل التطبيق بالبيانات التجريبية من الذاكرة (بدون حفظ) وتظهر رسالة بالسبب في لوحة الإدارة.
- **لوحة الإدارة** (`/admin` — من القائمة أو أيقونة الإدارة): اعتماد/رفض الفيديوهات وطلبات الكشافين، عدد السجلات في كل جدول، وزر **إعادة ضبط البيانات التجريبية** لتبدأ كل عرض من بيانات نظيفة.
- كلمات المرور لا تُحفظ في هذه النسخة التجريبية.
- **تنبيه للويب:** `flutter run -d chrome` يفتح متصفحاً مؤقتاً في كل مرة، فتضيع البيانات عند كل تشغيل جديد. لتبقى محفوظة:
  ```bash
  flutter run -d web-server --web-port 8080
  ```
  ثم افتح `http://localhost:8080` في متصفح Chrome العادي (نفس المنفذ دائماً).

| الجدول | المحتوى |
|---|---|
| players | اللاعبون (+ is_child لأطفال ولي الأمر، featured للمميزين) |
| videos | الفيديوهات وحالتها: pending / approved / rejected |
| scout_requests | طلبات تواصل الكشافين مع ولي الأمر |
| notices | تنبيهات لوحة ولي الأمر |
| saved_players / contact_requests | لاعبون حفظهم الكشّاف / طلب التواصل معهم |
| scout_applications | طلبات تسجيل الكشافين (تراجعها الإدارة) |
| parent_accounts | حسابات أولياء الأمور المسجّلة |
| settings | اللغة واسم ولي الأمر |

### سيناريو عرض مقترح للمشتري
1. سجّل لاعباً جديداً من "سجّل ابنك" → يظهر في لوحة ولي الأمر.
2. ارفع له فيديو → يظهر في لوحة الإدارة "بانتظار المراجعة".
3. اعتمد الفيديو من لوحة الإدارة → يصل تنبيه لولي الأمر ويظهر الفيديو في ملف اللاعب.
4. من ملف يوسف اضغط "طلب التواصل مع ولي الأمر" → يظهر الطلب في لوحة ولي الأمر للقبول أو الرفض.
5. أغلق التطبيق وافتحه → كل شيء محفوظ. وفي النهاية: "إعادة ضبط البيانات التجريبية".

## الشاشات

| الشاشة | الملف | الصفحة الأصلية |
|---|---|---|
| الرئيسية (إعلانات، بحث، كيف يعمل، لاعبون مميزون، الأمان، للكشافين) | `lib/screens/home_screen.dart` | Meta AI3 |
| تسجيل لاعب (3 خطوات بواسطة ولي الأمر) | `lib/screens/player_registration_screen.dart` | Meta AI1 |
| تسجيل الكشّاف (3 خطوات) | `lib/screens/scout_registration_screen.dart` | Meta AI |
| الملف الشخصي للاعب + إجراءات الكشّاف | `lib/screens/player_profile_screen.dart` | Meta AI2 / AI6 |
| رفع فيديو (اختيار، فحوصات، إرسال وحالة) | `lib/screens/video_upload_screen.dart` | Meta AI4 |
| لوحة ولي الأمر (الأطفال، طلبات الكشافين، التنبيهات، الحذف) | `lib/screens/parent_dashboard_screen.dart` | Meta AI5 |
| لوحة الإدارة (مراجعة + قاعدة البيانات) | `lib/screens/admin_screen.dart` | جديدة |

## البنية

```
lib/
  main.dart / app.dart        نقطة البداية + المسارات
  core/theme.dart             الألوان والخطوط (Cairo, Barlow Condensed)
  core/strings.dart           كل النصوص بثلاث لغات
  core/l10n.dart              context.t('key')
  core/app_state.dart         الحالة — تُحمّل من SQLite وكل تعديل يُحفظ فيها
  data/models.dart            Player, ScoutRequest, ScoutApplication, ...
  data/seed.dart              البيانات التجريبية الأولية
  data/db/app_database.dart   الجداول + القراءة والكتابة
  data/db/db_factory*.dart    اختيار محرّك SQLite حسب المنصّة
  widgets/                    عناصر مشتركة
```

## ملاحظات

- نسخة عرض: رفع الفيديو ورمز التحقق تجريبيان (يُحفظ سجل الفيديو في القاعدة بدون ملف فعلي).
- للانتقال لاحقاً إلى خادم حقيقي (Firebase أو MySQL): نفّذ الواجهة `DataStore` في `data_store.dart` كما في `cloud_database.dart`، دون تغيير الشاشات.
