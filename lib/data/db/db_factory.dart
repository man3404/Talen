// يختار محرّك SQLite المناسب للمنصّة:
// - Android / iOS: sqflite
// - Windows / macOS / Linux: sqflite_common_ffi
// - Web: sqflite_common_ffi_web (يحتاج: dart run sqflite_common_ffi_web:setup)
export 'db_factory_io.dart' if (dart.library.js_interop) 'db_factory_web.dart';
