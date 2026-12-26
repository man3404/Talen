import 'package:flutter/material.dart';

import '../app.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../widgets/account_widgets.dart';
import '../widgets/common.dart';

/// بوابة الكشّافين — تسجيل الكشّاف في 3 خطوات (Meta AI)
class ScoutRegistrationScreen extends StatefulWidget {
  const ScoutRegistrationScreen({super.key});

  @override
  State<ScoutRegistrationScreen> createState() => _ScoutRegistrationScreenState();
}

class _ScoutRegistrationScreenState extends State<ScoutRegistrationScreen> {
  int _step = 0;
  bool _submitted = false;
  bool _saving = false;
  bool _confirmEmail = false;

  // 1) البيانات الشخصية
  final _name = TextEditingController();
  final _nationality = TextEditingController();
  String? _country;
  final _city = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  // 2) البيانات المهنية
  String? _scoutType;
  final _org = TextEditingController();
  int _experience = 1;
  final Set<String> _regions = {};
  final _website = TextEditingController();

  // 3) التحقق والإقرار
  bool _idUploaded = false;
  bool _d1 = false, _d2 = false, _d3 = false;

  @override
  void initState() {
    super.initState();
    for (final c in [_name, _nationality, _city, _email, _password, _org]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _nationality, _city, _phone, _email, _password, _org, _website]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _valid1 =>
      _name.text.trim().length >= 3 &&
      _nationality.text.trim().isNotEmpty &&
      _country != null &&
      _city.text.trim().isNotEmpty &&
      _phone.text.replaceAll(RegExp(r'\D'), '').length >= 8 &&
      isValidEmail(_email.text) &&
      _password.text.length >= 6;

  bool get _valid2 => _scoutType != null && (_scoutType == 'scout_independent' || _org.text.trim().isNotEmpty) && _regions.isNotEmpty;

  bool get _valid3 => _idUploaded && _d1 && _d2 && _d3;

  bool get _canNext => switch (_step) { 0 => _valid1, 1 => _valid2, _ => _valid3 };

  @override
  Widget build(BuildContext context) {
    final labels = [context.t('sreg_s1'), context.t('sreg_s2'), context.t('sreg_s3')];
    return Scaffold(
      backgroundColor: AppColors.greenDeep,
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveCenter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                DarkHeader(title: context.t('scout_portal'), subtitle: context.t('platform_name'), letter: 'S'),
                const SizedBox(height: 14),
                const Divider(color: AppColors.white10),
                const SizedBox(height: 14),
                Text(context.t('sreg_title'), style: AppTheme.display(32, color: AppColors.white, weight: FontWeight.w900)),
                const SizedBox(height: 6),
                Text(context.t('sreg_body'), style: const TextStyle(color: AppColors.white70, height: 1.7)),
                const SizedBox(height: 18),
                if (_submitted)
                  _success()
                else ...[
                  AppCard(child: StepBar(current: _step, labels: labels, onTap: (i) => setState(() => _step = i))),
                  const SizedBox(height: 14),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          child: KeyedSubtree(
                            key: ValueKey(_step),
                            child: switch (_step) { 0 => _personal(), 1 => _professional(), _ => _verification() },
                          ),
                        ),
                        const SizedBox(height: 14),
                        if (!_canNext)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Text(context.t('complete_required'), style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
                          ),
                        Row(
                          children: [
                            if (_step > 0) ...[
                              Expanded(
                                child: AppButton(
                                  label: context.t('back'),
                                  style: BtnStyle.light,
                                  onPressed: () => setState(() => _step--),
                                ),
                              ),
                              const SizedBox(width: 12),
                            ],
                            Expanded(
                              child: AppButton(
                                label: _step == 2 ? context.t('send_for_review') : context.t('next'),
                                icon: _step == 2 ? Icons.send_rounded : (context.isRtl ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded),
                                iconAfter: true,
                                onPressed: !_canNext || _saving
                                    ? null
                                    : () {
                                        if (_step < 2) {
                                          setState(() => _step++);
                                        } else {
                                          _submit();
                                        }
                                      },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                if (context.app.cloud == null) Text(context.t('sreg_demo'), textAlign: TextAlign.center, style: const TextStyle(color: AppColors.white70, fontSize: 12)),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final application = ScoutApplication(
      fullName: _name.text.trim(),
      nationality: _nationality.text.trim(),
      countryKey: _country!,
      city: _city.text.trim(),
      phone: _phone.text.trim(),
      email: _email.text.trim(),
      scoutType: _scoutType!,
      orgName: _org.text.trim(),
      experience: _experience,
      regions: _regions.toList(),
      website: _website.text.trim(),
      createdAt: DateTime.now().toIso8601String().substring(0, 10),
    );
    try {
      final active = await context.app.submitScoutApplication(application, password: _password.text);
      if (!mounted) return;
      setState(() {
        _submitted = true;
        _confirmEmail = !active;
      });
    } catch (e) {
      debugPrint('Scout sign up failed: $e');
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(backgroundColor: AppColors.danger, content: Text(errorText(context, e))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _success() {
    if (_confirmEmail) {
      return SuccessPanel(
        icon: Icons.mark_email_unread_outlined,
        title: context.t('confirm_t'),
        body: context.t('confirm_scout_b', {'email': _email.text.trim()}),
        actions: [
          AppButton(
            label: context.t('login'),
            icon: Icons.login_rounded,
            onPressed: () => Navigator.of(context).pushReplacementNamed(Routes.login),
          ),
        ],
      );
    }
    return Column(
      children: [
        SuccessPanel(
          icon: Icons.hourglass_top_rounded,
          title: context.t('sreg_done_t'),
          body: context.t('sreg_done_b'),
          actions: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.goldSoft, borderRadius: BorderRadius.circular(14)),
              child: Row(
                children: [
                  const Icon(Icons.pending_actions_rounded, color: AppColors.goldText),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text('${context.t('status')}: ${context.t('under_review')}',
                        style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.goldText)),
                  ),
                ],
              ),
            ),
            AppButton(
              label: context.t('nav_scout_dashboard'),
              icon: Icons.dashboard_outlined,
              onPressed: () => Navigator.of(context).pushNamed(Routes.scoutDashboard),
            ),
            if (context.app.cloud == null) AppButton(
              label: context.t('view_in_admin'),
              style: BtnStyle.gold,
              icon: Icons.admin_panel_settings_outlined,
              onPressed: () => Navigator.of(context).pushReplacementNamed(Routes.admin),
            ),
            AppButton(
              label: context.t('back_home'),
              icon: Icons.home_outlined,
              onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(Routes.home, (_) => false),
            ),
          ],
        ),
      ],
    );
  }

  Widget _personal() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldLabel(context.t('full_name'), required: true),
        TextField(controller: _name, decoration: InputDecoration(hintText: context.t('full_name_hint'))),
        FieldLabel(context.t('nationality'), required: true),
        TextField(controller: _nationality, decoration: InputDecoration(hintText: context.t('nationality_hint'))),
        FieldLabel(context.t('residence_country'), required: true),
        KeyDropdown(
          value: _country,
          keys: Lists.countries,
          hint: context.t('choose_residence'),
          onChanged: (v) => setState(() => _country = v),
        ),
        FieldLabel(context.t('city'), required: true),
        TextField(controller: _city, decoration: InputDecoration(hintText: context.t('city_hint'))),
        FieldLabel(context.t('phone'), required: true),
        PhoneVerifyField(controller: _phone, hint: '+20 100 000 0000', onChanged: () => setState(() {})),
        FieldLabel(context.t('email'), required: true),
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          textDirection: TextDirection.ltr,
          decoration: const InputDecoration(hintText: 'name@example.com'),
        ),
        FieldLabel(context.t('password'), required: true),
        TextField(
          controller: _password,
          obscureText: _obscure,
          decoration: InputDecoration(
            hintText: context.t('password_hint'),
            suffixIcon: IconButton(
              onPressed: () => setState(() => _obscure = !_obscure),
              icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
            ),
          ),
        ),
      ],
    );
  }

  Widget _professional() {
    final types = [
      ('scout_independent', Icons.person_search_outlined),
      ('scout_academy', Icons.school_outlined),
      ('scout_club', Icons.shield_outlined),
    ];
    const regions = ['c_ma', 'c_eg', 'c_sa', 'c_ae', 'c_dz', 'c_tn', 'c_sn', 'c_ng', 'c_gh', 'c_ci', 'c_cm', 'c_ke', 'c_za'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldLabel(context.t('scout_type'), required: true),
        for (final t in types)
          ChoiceTile(
            title: context.t(t.$1),
            icon: t.$2,
            selected: _scoutType == t.$1,
            onTap: () => setState(() => _scoutType = t.$1),
          ),
        if (_scoutType != null && _scoutType != 'scout_independent') ...[
          FieldLabel(context.t('org_name'), required: true),
          TextField(controller: _org, decoration: InputDecoration(hintText: context.t('org_hint'))),
        ],
        FieldLabel(context.t('experience_years'), trailing: Text('$_experience', style: AppTheme.numbers(20))),
        Slider(
          value: _experience.toDouble(),
          min: 0,
          max: 30,
          divisions: 30,
          activeColor: AppColors.gold,
          label: '$_experience',
          onChanged: (v) => setState(() => _experience = v.round()),
        ),
        FieldLabel(context.t('regions_interest'), required: true),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final r in regions)
              FilterChip(
                label: Text(context.t(r)),
                selected: _regions.contains(r),
                selectedColor: AppColors.goldSoft,
                checkmarkColor: AppColors.goldText,
                backgroundColor: AppColors.white,
                shape: StadiumBorder(side: BorderSide(color: _regions.contains(r) ? AppColors.gold : AppColors.border)),
                onSelected: (s) => setState(() => s ? _regions.add(r) : _regions.remove(r)),
              ),
          ],
        ),
        FieldLabel(context.t('website_optional')),
        TextField(
          controller: _website,
          keyboardType: TextInputType.url,
          textDirection: TextDirection.ltr,
          decoration: const InputDecoration(hintText: 'https://'),
        ),
      ],
    );
  }

  Widget _verification() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldLabel(context.t('id_document'), required: true),
        InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => setState(() => _idUploaded = !_idUploaded),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: _idUploaded ? AppColors.successSoft : AppColors.creamCard,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: _idUploaded ? AppColors.success : AppColors.border, width: 1.4),
            ),
            child: Row(
              children: [
                Icon(_idUploaded ? Icons.verified_rounded : Icons.upload_file_rounded,
                    color: _idUploaded ? AppColors.success : AppColors.green, size: 30),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_idUploaded ? 'scout_id_demo.pdf' : context.t('id_upload'),
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                      Text(_idUploaded ? context.t('tap_remove') : context.t('id_upload_hint'),
                          style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        CheckTile(value: _d1, onChanged: (v) => setState(() => _d1 = v), label: context.t('decl_no_direct')),
        CheckTile(value: _d2, onChanged: (v) => setState(() => _d2 = v), label: context.t('decl_policy')),
        CheckTile(value: _d3, onChanged: (v) => setState(() => _d3 = v), label: context.t('decl_true')),
        const SizedBox(height: 6),
        DemoNotice(context.t('sreg_admin_note'), icon: Icons.admin_panel_settings_outlined),
      ],
    );
  }
}
