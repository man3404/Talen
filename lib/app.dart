import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/app_state.dart';
import 'core/theme.dart';
import 'screens/add_talent_screen.dart';
import 'screens/admin_screen.dart';
import 'screens/admin_verification_screen.dart';
import 'screens/clubs_screen.dart';
import 'screens/guardian_verification_screen.dart';
import 'screens/home_screen.dart';
import 'screens/legal_screen.dart';
import 'screens/parent_dashboard_screen.dart';
import 'screens/player_profile_screen.dart';
import 'screens/player_registration_screen.dart';
import 'screens/register_gateway_screen.dart';
import 'screens/scout_dashboard_screen.dart';
import 'screens/scout_registration_screen.dart';
import 'screens/user_policies_screen.dart';
import 'screens/video_upload_screen.dart';

class Routes {
  Routes._();
  static const home = '/';
  static const registerPlayer = '/register-player';
  static const registerScout = '/register-scout';
  static const profile = '/profile';
  static const upload = '/upload';
  static const dashboard = '/dashboard';
  static const admin = '/admin';
  static const register = '/register';
  static const scoutDashboard = '/scout-dashboard';
  static const clubs = '/clubs';
  static const legal = '/legal';
  static const userPolicies = '/user-policies';
  static const addTalent = '/add-talent';
  static const verifyGuardian = '/verify-guardian';
  static const adminVerify = '/admin-verify';
}

final messengerKey = GlobalKey<ScaffoldMessengerState>();
bool _memoryNoticeShown = false;

class TalentScoutApp extends StatelessWidget {
  const TalentScoutApp({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    app.onDbError ??= (e) => messengerKey.currentState?.showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFFB4232A),
            duration: const Duration(seconds: 8),
            content: Text('خطأ في قاعدة البيانات: $e'),
          ),
        );
    if (!app.hasDatabase && !_memoryNoticeShown) {
      _memoryNoticeShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        messengerKey.currentState?.showSnackBar(
          const SnackBar(
            backgroundColor: Color(0xFFB4232A),
            duration: Duration(seconds: 6),
            content: Text('تعذّر فتح قاعدة البيانات — التطبيق يعمل بدون حفظ. التفاصيل في لوحة الإدارة.'),
          ),
        );
      });
    }
    return MaterialApp(
      scaffoldMessengerKey: messengerKey,
      title: 'Talent Scout • موهبة',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      locale: app.locale,
      supportedLocales: const [Locale('ar'), Locale('en'), Locale('fr')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      initialRoute: Routes.home,
      onGenerateRoute: (settings) {
        final arg = settings.arguments;
        Widget page;
        switch (settings.name) {
          case Routes.registerPlayer:
            page = const PlayerRegistrationScreen();
          case Routes.registerScout:
            page = const ScoutRegistrationScreen();
          case Routes.profile:
            page = PlayerProfileScreen(playerId: arg is String ? arg : 'youssef');
          case Routes.upload:
            page = VideoUploadScreen(playerId: arg is String ? arg : 'youssef');
          case Routes.dashboard:
            page = const ParentDashboardScreen();
          case Routes.admin:
            page = const AdminScreen();
          case Routes.register:
            page = const RegisterGatewayScreen();
          case Routes.scoutDashboard:
            page = const ScoutDashboardScreen();
          case Routes.clubs:
            page = const ClubsScreen();
          case Routes.legal:
            page = LegalScreen(initialDoc: arg is int ? arg : null);
          case Routes.addTalent:
            page = const AddTalentScreen();
          case Routes.verifyGuardian:
            page = GuardianVerificationScreen(childId: arg is String ? arg : null);
          case Routes.adminVerify:
            page = const AdminVerificationScreen();
          case Routes.userPolicies:
            page = UserPoliciesScreen(initialTab: arg is int ? arg : 0);
          default:
            page = const HomeScreen();
        }
        return MaterialPageRoute(builder: (_) => page, settings: settings);
      },
    );
  }
}
