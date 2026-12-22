// حفظ مقاطع الفيديو على جهاز المستخدم وفتحها:
// - الجوال وسطح المكتب: نسخة من الملف بجانب قاعدة البيانات
// - الويب: Cache Storage في المتصفح (يبقى المقطع بعد تحديث الصفحة)
export 'video_store_io.dart' if (dart.library.js_interop) 'video_store_web.dart';
