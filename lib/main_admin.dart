import 'package:flutter/material.dart';

import 'app.dart';
import 'main.dart' show Boot;

/// تطبيق الإدارة: نفس المشروع والقاعدة، ولا يفتح إلا لحساب مدير.
///
/// تشغيل: flutter run -t lib/main_admin.dart
/// جوال:  flutter build apk -t lib/main_admin.dart
/// ويب:   flutter build web -t lib/main_admin.dart -o build/web_admin
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  isAdminApp = true;
  runApp(const Boot(child: TalentScoutApp()));
}
