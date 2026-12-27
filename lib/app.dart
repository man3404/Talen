import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/app_state.dart';
import 'core/theme.dart';
import 'data/db/cloud_database.dart';
import 'screens/add_talent_screen.dart';
import 'screens/admin_safety_screen.dart';
import 'screens/admin_screen.dart';
import 'screens/admin_verification_screen.dart';
import 'screens/clubs_screen.dart';
import 'screens/family_safety_screen.dart';
import 'screens/fifa_screen.dart';
import 'screens/guardian_verification_screen.dart';
import 'screens/home_screen.dart';
import 'screens/legal_screen.dart';
import 'screens/login_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/parent_dashboard_screen.dart';
import 'screens/photo_upload_screen.dart';
import 'screens/player_profile_screen.dart';
import 'screens/player_registration_screen.dart';
import 'screens/register_gateway_screen.dart';
import 'screens/scout_dashboard_screen.dart';
import 'screens/scout_registration_screen.dart';
import 'screens/user_policies_screen.dart';
import 'screens/video_upload_screen.dart';
import 'widgets/account_widgets.dart';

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
  static const login = '/login';
  static const fifa = '/fifa';
  static const photos = '/photos';
  static const notifications = '/notifications';
  static const adminSafety = '/admin-safety';

  /// المعامل: رقم التبويب، أو معرّف الكشّاف للإبلاغ عنه مباشرة
  static const familySafety = '/family-safety';
}

/// true في تطبيق الإدارة المستقل (main_admin.dart)
bool isAdminApp = false;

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
            content: Text(app.cloud != null && messengerKey.currentContext != null
                ? errorText(messengerKey.currentContext!, e)
                : 'خطأ في قاعدة البيانات: $e'),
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
      title: isAdminApp ? 'إدارة موهبة' : 'Talent Scout • موهبة',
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
        if (isAdminApp) {
          // صفحات الإدارة فقط، وكل ما عداها يعود إلى لوحة الإدارة
          page = RoleGate(
            roles: const {AccountRole.admin},
            child: switch (settings.name) {
              Routes.adminVerify => const AdminVerificationScreen(),
              Routes.adminSafety => AdminSafetyScreen(initialTab: arg is int ? arg : 0),
              _ => const AdminScreen(),
            },
          );
          return MaterialPageRoute(builder: (_) => page, settings: settings);
        }
        switch (settings.name) {
          case Routes.registerPlayer:
            page = const GuestGate(child: PlayerRegistrationScreen());
          case Routes.registerScout:
            page = const GuestGate(child: ScoutRegistrationScreen());
          case Routes.profile:
            page = RoleGate(
              roles: const {AccountRole.parent, AccountRole.scout, AccountRole.admin},
              child: PlayerProfileScreen(playerId: arg is String ? arg : 'youssef'),
            );
          case Routes.upload:
            page = RoleGate(
              roles: const {AccountRole.parent},
              child: VideoUploadScreen(playerId: arg is String ? arg : 'youssef'),
            );
          case Routes.dashboard:
            page = const RoleGate(roles: {AccountRole.parent}, child: ParentDashboardScreen());
          case Routes.admin:
            page = const RoleGate(roles: {AccountRole.admin}, child: AdminScreen());
          case Routes.register:
            page = const RegisterGatewayScreen();
          case Routes.scoutDashboard:
            page = const RoleGate(roles: {AccountRole.scout}, child: ScoutDashboardScreen());
          case Routes.clubs:
            page = const ClubsScreen();
          case Routes.legal:
            page = LegalScreen(initialDoc: arg is int ? arg : null);
          case Routes.addTalent:
            page = const RoleGate(roles: {AccountRole.parent}, child: AddTalentScreen());
          case Routes.verifyGuardian:
            page = RoleGate(
              roles: const {AccountRole.parent},
              child: GuardianVerificationScreen(childId: arg is String ? arg : null),
            );
          case Routes.adminVerify:
            page = const RoleGate(roles: {AccountRole.admin}, child: AdminVerificationScreen());
          case Routes.fifa:
            page = const FifaScreen();
          case Routes.photos:
            page = RoleGate(roles: const {AccountRole.parent}, child: PhotoUploadScreen(playerId: arg is String ? arg : ''));
          case Routes.notifications:
            page = const RoleGate(roles: {AccountRole.parent}, child: NotificationsScreen());
          case Routes.familySafety:
            page = RoleGate(
              roles: const {AccountRole.parent},
              child: FamilySafetyScreen(initialTab: arg is int ? arg : 0, scoutId: arg is String ? arg : null),
            );
          case Routes.adminSafety:
            page = RoleGate(
              roles: const {AccountRole.admin},
              child: AdminSafetyScreen(initialTab: arg is int ? arg : 0),
            );
          case Routes.login:
            page = const LoginScreen();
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
