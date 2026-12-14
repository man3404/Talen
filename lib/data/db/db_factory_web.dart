import 'package:sqflite_common/sqlite_api.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart' as web;

/// على الويب نشغّل SQLite في الصفحة نفسها (بدون Service Worker)
/// لأن تحميل sqlite3.wasm داخل الـ Worker قد يتوقف في وضع debug.
/// البيانات تُحفظ في IndexedDB الخاص بالمتصفح.
Future<DatabaseFactory> initDatabaseFactory() async => web.databaseFactoryFfiWebNoWebWorker;
