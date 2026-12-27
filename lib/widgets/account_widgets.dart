import 'dart:async';

import 'package:flutter/material.dart';

import '../app.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/db/cloud_database.dart';
import '../data/models.dart';
import '../screens/login_screen.dart';
import 'common.dart';

/// لوحة كل نوع حساب
String homeRouteFor(AccountRole role) => switch (role) {
      AccountRole.parent => Routes.dashboard,
      AccountRole.scout => Routes.scoutDashboard,
      AccountRole.admin => Routes.admin,
    };

/// نص الخطأ: المترجم إن كان معروفاً، وإلا رسالة عامة
String errorText(BuildContext context, Object error) =>
    context.t(error is AppError ? error.key : 'auth_failed');

Future<void> logOut(BuildContext context) async {
  final nav = Navigator.of(context);
  await context.app.signOut();
  nav.pushNamedAndRemoveUntil(Routes.home, (_) => false);
}

/// زر الحساب في الترويسات: "تسجيل الدخول" للزائر، وقائمة للمسجّل
class AccountButton extends StatelessWidget {
  const AccountButton({super.key, this.onDark = true});

  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    if (app.cloud == null) return const SizedBox.shrink();
    final color = onDark ? AppColors.white : AppColors.green;
    final account = app.account;
    if (account == null) {
      return TextButton.icon(
        onPressed: () => Navigator.of(context).pushNamed(Routes.login),
        icon: Icon(Icons.login_rounded, color: color, size: 19),
        label: Text(context.t('login'), style: TextStyle(color: color, fontWeight: FontWeight.w800)),
      );
    }
    return PopupMenuButton<bool>(
      tooltip: account.shortName,
      onSelected: (open) =>
          open ? Navigator.of(context).pushNamed(homeRouteFor(account.role)) : logOut(context),
      itemBuilder: (_) => [
        PopupMenuItem(
          enabled: false,
          child: Text('${account.shortName} • ${context.t('role_${account.role.name}')}',
              style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.text)),
        ),
        if (!isAdminApp) PopupMenuItem(value: true, child: Text(context.t('my_dashboard'))),
        PopupMenuItem(value: false, child: Text(context.t('logout'))),
      ],
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Icon(Icons.account_circle_rounded, color: color, size: 28),
      ),
    );
  }
}

/// يحمي الصفحة حسب نوع الحساب. القاعدة تفرض الصلاحيات أيضاً، وهذا للواجهة.
class RoleGate extends StatefulWidget {
  const RoleGate({super.key, required this.roles, required this.child});

  final Set<AccountRole> roles;
  final Widget child;

  @override
  State<RoleGate> createState() => _RoleGateState();
}

class _RoleGateState extends State<RoleGate> {
  Timer? _timer;
  @override
  void initState() {
    super.initState();
    // نجلب آخر البيانات عند فتح الصفحة (قرارات الإدارة، طلبات جديدة…)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && context.app.account != null) context.app.refresh();
    });
    // تطبيق الإدارة يجلب الطلبات الجديدة تلقائياً، إلا أثناء مراجعة طلب مفتوح فوقه
    if (isAdminApp) {
      _timer = Timer.periodic(const Duration(seconds: 45), (_) {
        if (mounted && context.app.account != null && ModalRoute.of(context)?.isCurrent == true) {
          context.app.refresh();
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    if (app.cloud == null) return widget.child;
    final account = app.account;
    if (account == null) return const LoginScreen(embedded: true);
    if (!widget.roles.contains(account.role)) {
      return AccountNotice(
        icon: Icons.lock_outline_rounded,
        title: context.t('denied_t'),
        body: context.t(isAdminApp ? 'admin_only_b' : 'denied_b', {'role': context.t('role_${account.role.name}')}),
        showDashboard: !isAdminApp,
      );
    }
    if (account.role == AccountRole.scout && !account.scoutApproved) {
      final a = account.application;
      final rejected = a?.status == AppStatus.rejected;
      if (account.scoutExpired) {
        return AccountNotice(
          icon: Icons.event_busy_outlined,
          title: context.t('scout_exp_t'),
          body: context.t('scout_exp_b'),
          showDashboard: false,
        );
      }
      return AccountNotice(
        icon: rejected ? Icons.cancel_outlined : Icons.hourglass_top_rounded,
        title: context.t(rejected ? 'scout_no_t' : 'scout_wait_t'),
        body: rejected && a!.reasonKey.isNotEmpty
            ? '${context.t('scout_why', {'reason': context.t(a.reasonKey)})}\n${context.t('scout_no_b')}'
            : context.t(rejected ? 'scout_no_b' : 'scout_wait_b'),
        showDashboard: false,
      );
    }
    return widget.child;
  }
}

/// صفحات التسجيل للزائر فقط. يُفحص عند الفتح لا بعده،
/// حتى تبقى رسالة النجاح ظاهرة بعد إنشاء الحساب.
class GuestGate extends StatefulWidget {
  const GuestGate({super.key, required this.child});

  final Widget child;

  @override
  State<GuestGate> createState() => _GuestGateState();
}

class _GuestGateState extends State<GuestGate> {
  bool? _guest;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _guest ??= context.app.account == null;
  }

  @override
  Widget build(BuildContext context) {
    if (_guest! || context.app.account == null) return widget.child;
    return AccountNotice(
      icon: Icons.how_to_reg_outlined,
      title: context.t('already_t'),
      body: context.t('already_b'),
    );
  }
}

/// صفحة رسالة بسيطة عن حالة الحساب
class AccountNotice extends StatelessWidget {
  const AccountNotice({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.showDashboard = true,
  });

  final IconData icon;
  final String title;
  final String body;
  final bool showDashboard;

  @override
  Widget build(BuildContext context) {
    final account = context.app.account;
    return Scaffold(
      backgroundColor: AppColors.greenDeep,
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveCenter(
            maxWidth: 560,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                DarkHeader(title: context.t('platform_name')),
                const SizedBox(height: 24),
                SuccessPanel(
                  icon: icon,
                  title: title,
                  body: body,
                  actions: [
                    if (showDashboard && account != null)
                      AppButton(
                        label: context.t('my_dashboard'),
                        icon: Icons.dashboard_outlined,
                        onPressed: () => Navigator.of(context).pushReplacementNamed(homeRouteFor(account.role)),
                      )
                    else
                      AppButton(
                        label: context.t('refresh'),
                        icon: Icons.refresh_rounded,
                        onPressed: context.app.refresh,
                      ),
                    if (!isAdminApp) AppButton(
                      label: context.t('back_home'),
                      style: BtnStyle.outline,
                      icon: Icons.home_outlined,
                      onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(Routes.home, (_) => false),
                    ),
                    AppButton(
                      label: context.t('logout'),
                      style: BtnStyle.light,
                      icon: Icons.logout_rounded,
                      onPressed: () => logOut(context),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
