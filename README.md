# Talent Scout • موهبة — نسخة Flutter

تحويل صفحات HTML (منصة مواهب كرة القدم 11–16 سنة) إلى تطبيق Flutter يعمل على الجوال والتابلت والويب.
يدعم ثلاث لغات (العربية RTL / English / Français) مع مبدّل لغة في كل شاشة.

## التشغيل

```bash
cd talent_scout
flutter create . --platforms=android,ios,web,windows --project-name talent_scout
flutter pub get
dart run sqflite_common_ffi_web:setup   # مرة واحدة فقط — لتشغيل SQLite على الويب
flutter run            # أو: flutter run -d chrome  /  flutter run -d windows
```

أمر `flutter create .` يولّد مجلدات المنصّات فقط (android / ios / web / windows) ولا يغيّر ملفات `lib`.
أمر `sqflite_common_ffi_web:setup` ينسخ ملفي `sqlite3.wasm` و `sqflite_sw.js` إلى مجلد `web/` (لازم للويب فقط).

## قاعدة البيانات (SQLite)

- الملف: `talent_scout.db` — يُنشأ تلقائياً عند أول تشغيل ويُملأ بالبيانات التجريبية.
- كل شيء يُحفظ ويبقى بعد إغلاق التطبيق: تسجيل اللاعبين وأولياء الأمور، تسجيل الكشافين، الفيديوهات، طلبات التواصل، القبول والرفض، التنبيهات، اللاعبون المحفوظون، واللغة.
- يعمل على: Android / iOS (`sqflite`)، Windows / macOS / Linux (`sqflite_common_ffi`)، الويب (`sqflite_common_ffi_web` بدون Worker — يُحفظ في IndexedDB بالمتصفح).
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
- للانتقال لاحقاً إلى خادم حقيقي (Firebase أو MySQL): كل الوصول للبيانات في `app_database.dart`، فيكفي استبداله دون تغيير الشاشات.
