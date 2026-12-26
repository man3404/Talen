import 'package:flutter/material.dart';

import '../app.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../widgets/account_widgets.dart';
import '../widgets/common.dart';

/// تسجيل الدخول لكل أنواع الحسابات.
/// [embedded]: تظهر مكان صفحة محمية، وبعد الدخول تظهر الصفحة نفسها.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    for (final c in [_email, _password]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  bool get _valid => isValidEmail(_email.text) && _password.text.isNotEmpty;

  Future<void> _submit() async {
    if (!_valid || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final app = context.app;
    final nav = Navigator.of(context);
    try {
      await app.signIn(_email.text, _password.text);
      final account = app.account;
      if (!widget.embedded && account != null) {
        nav.pushNamedAndRemoveUntil(homeRouteFor(account.role), (r) => r.isFirst);
      }
    } catch (e) {
      debugPrint('Sign in failed: $e');
      if (mounted) setState(() => _error = errorText(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    return Scaffold(
      backgroundColor: AppColors.greenDeep,
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveCenter(
            maxWidth: 520,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                DarkHeader(title: context.t(isAdminApp ? 'admin_panel' : 'platform_name')),
                const SizedBox(height: 20),
                Text(context.t('login_title'), style: AppTheme.display(30, color: AppColors.white, weight: FontWeight.w900)),
                const SizedBox(height: 6),
                Text(context.t('login_sub'), style: const TextStyle(color: AppColors.white70, height: 1.7)),
                if (widget.embedded) ...[
                  const SizedBox(height: 14),
                  DemoNotice(context.t('login_needed'), onDark: true, icon: Icons.lock_outline_rounded),
                ],
                const SizedBox(height: 18),
                AppCard(
                  child: AutofillGroup(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        FieldLabel(context.t('email'), required: true),
                        TextField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          textDirection: TextDirection.ltr,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          decoration: const InputDecoration(hintText: 'name@example.com'),
                        ),
                        FieldLabel(context.t('password'), required: true),
                        TextField(
                          controller: _password,
                          obscureText: _obscure,
                          textDirection: TextDirection.ltr,
                          autofillHints: const [AutofillHints.password],
                          onSubmitted: (_) => _submit(),
                          decoration: InputDecoration(
                            suffixIcon: IconButton(
                              onPressed: () => setState(() => _obscure = !_obscure),
                              icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                            ),
                          ),
                        ),
                        if (error != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Text(error,
                                style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w700)),
                          ),
                        const SizedBox(height: 18),
                        AppButton(
                          label: context.t('login'),
                          icon: Icons.login_rounded,
                          onPressed: _valid && !_busy ? _submit : null,
                        ),
                        if (!isAdminApp) ...[
                          const SizedBox(height: 10),
                          AppButton(
                            label: context.t('login_no_account'),
                            style: BtnStyle.outline,
                            icon: Icons.how_to_reg_outlined,
                            onPressed: () => Navigator.of(context).pushNamed(Routes.register),
                          ),
                        ],
                      ],
                    ),
                  ),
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
