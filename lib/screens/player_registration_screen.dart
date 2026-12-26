import 'package:flutter/material.dart';

import '../app.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../widgets/account_widgets.dart';
import '../widgets/common.dart';

/// تسجيل لاعب (11–16) بواسطة ولي الأمر — 3 خطوات (Meta AI1)
class PlayerRegistrationScreen extends StatefulWidget {
  const PlayerRegistrationScreen({super.key});

  @override
  State<PlayerRegistrationScreen> createState() => _PlayerRegistrationScreenState();
}

class _PlayerRegistrationScreenState extends State<PlayerRegistrationScreen> {
  int _step = 0;
  String? _createdId;
  bool _confirmEmail = false;

  // الخطوة 1: حساب ولي الأمر
  final _parentName = TextEditingController();
  String? _relation; // صلة القرابة: Lists.relations
  String? _country;
  String _accountLang = 'ar';
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _terms = false;
  bool _obscure = true;

  // الخطوة 2: ملف اللاعب
  final _firstName = TextEditingController();
  int? _age;
  String? _position;
  String _foot = 'foot_right';
  String? _playerCountry;
  final _club = TextEditingController();
  final _city = TextEditingController();

  // الخطوة 3: الإقرار
  bool _c1 = false, _c2 = false, _c3 = false;

  @override
  void initState() {
    super.initState();
    for (final c in [_parentName, _email, _password, _firstName]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in [_parentName, _phone, _email, _password, _firstName, _club, _city]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _step1Valid =>
      _parentName.text.trim().length >= 3 &&
      _relation != null &&
      _country != null &&
      _phone.text.replaceAll(RegExp(r'\D'), '').length >= 8 &&
      isValidEmail(_email.text) &&
      _password.text.length >= 6 &&
      _terms;

  bool get _step2Valid => _firstName.text.trim().length >= 2 && _age != null && _position != null && _playerCountry != null;

  bool get _step3Valid => _c1 && _c2 && _c3;

  bool get _canNext => switch (_step) { 0 => _step1Valid, 1 => _step2Valid, _ => _step3Valid };

  bool _saving = false;

  Future<void> _next() async {
    if (_step < 2) {
      setState(() => _step++);
      return;
    }
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final String? id;
    try {
      id = await context.app.registerChild(
      password: _password.text,
      parent: _parentName.text,
      relation: _relation!,
      parentCountryKey: _country!,
      accountLang: _accountLang,
      phone: _phone.text.trim(),
      email: _email.text.trim(),
      firstName: _firstName.text.trim().split(' ').first,
      age: _age!,
      positionKey: _position!,
      countryKey: _playerCountry!,
      footKey: _foot,
      city: _city.text.trim(),
      club: _club.text.trim(),
      );
    } catch (e) {
      debugPrint('Register failed: $e');
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(backgroundColor: AppColors.danger, content: Text(errorText(context, e))));
      return;
    }
    if (!mounted) return;
    setState(() {
      _saving = false;
      _createdId = id;
      _confirmEmail = id == null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              color: AppColors.greenDeep,
              child: SafeArea(
                bottom: false,
                child: ResponsiveCenter(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DarkHeader(
                          title: context.t('platform_name'),
                          subtitle: context.t('preg_header_sub'),
                          logo: const LogoBox(size: 42, child: Text('⚽', style: TextStyle(fontSize: 22))),
                        ),
                        const SizedBox(height: 18),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            Pill(context.t('preg_free'), bg: AppColors.white10, fg: AppColors.white),
                            Pill(context.t('preg_parent_only'), bg: AppColors.white10, fg: AppColors.white),
                            Pill('11–16', bg: AppColors.white10, fg: AppColors.white),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(context.t('preg_title'), style: AppTheme.display(27, color: AppColors.white, weight: FontWeight.w900)),
                        const SizedBox(height: 8),
                        Text(context.t('preg_body'), style: const TextStyle(color: AppColors.white70, height: 1.7)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            ResponsiveCenter(
              child: _confirmEmail ? _confirm() : (_createdId != null ? _success() : _formCard()),
            ),
            const SizedBox(height: 16),
            ResponsiveCenter(
              child: Column(
                children: [
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 18,
                    runSpacing: 6,
                    children: [
                      Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.phone_outlined, size: 16, color: AppColors.muted),
                        const SizedBox(width: 6),
                        Text(context.t('parent_support'), style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w700)),
                      ]),
                      const Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.mail_outline_rounded, size: 16, color: AppColors.muted),
                        SizedBox(width: 6),
                        Text('support@example.com', style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w700)),
                      ]),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.lock_outline_rounded, size: 16, color: AppColors.muted),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(context.t('preg_privacy'), style: const TextStyle(color: AppColors.muted, fontSize: 12.5, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (app.cloud == null)
                    Text(context.t('saved_requests', {'n': app.savedRegistrations}),
                        style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _confirm() => SuccessPanel(
        icon: Icons.mark_email_unread_outlined,
        title: context.t('confirm_t'),
        body: context.t('confirm_parent_b', {'email': _email.text.trim()}),
        actions: [
          AppButton(
            label: context.t('login'),
            icon: Icons.login_rounded,
            onPressed: () => Navigator.of(context).pushReplacementNamed(Routes.login),
          ),
        ],
      );

  Widget _success() {
    return SuccessPanel(
      title: context.t('preg_done_t'),
      body: context.t('gv_reg_done_b'),
      actions: [
        AppButton(
          label: context.t('gv_cta'),
          icon: Icons.verified_user_outlined,
          onPressed: () => Navigator.of(context).pushReplacementNamed(Routes.verifyGuardian, arguments: _createdId),
        ),
        AppButton(
          label: context.t('view_profile'),
          style: BtnStyle.outline,
          icon: Icons.account_circle_outlined,
          onPressed: () => Navigator.of(context).pushReplacementNamed(Routes.profile, arguments: _createdId),
        ),
        AppButton(
          label: context.t('go_dashboard'),
          style: BtnStyle.outline,
          icon: Icons.dashboard_outlined,
          onPressed: () => Navigator.of(context).pushReplacementNamed(Routes.dashboard),
        ),
        AppButton(
          label: context.t('upload_first_video'),
          style: BtnStyle.gold,
          icon: Icons.video_call_outlined,
          onPressed: () => Navigator.of(context).pushReplacementNamed(Routes.upload, arguments: _createdId),
        ),
      ],
    );
  }

  Widget _formCard() {
    final tabs = [
      (Icons.person_outline_rounded, 'preg_s1'),
      (Icons.checkroom_rounded, 'preg_s2'),
      (Icons.task_outlined, 'preg_s3'),
    ];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < tabs.length; i++)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: i == _step ? AppColors.green : (i < _step ? AppColors.successSoft : const Color(0xFFF0EFE9)),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(i < _step ? Icons.check_rounded : tabs[i].$1,
                          size: 17, color: i == _step ? AppColors.white : (i < _step ? AppColors.success : AppColors.muted)),
                      const SizedBox(width: 6),
                      Text('${i + 1}. ${context.t(tabs[i].$2)}',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                            color: i == _step ? AppColors.white : (i < _step ? AppColors.success : AppColors.muted),
                          )),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text('${_step + 1} / 3', style: AppTheme.numbers(18)),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: (_step + 1) / 3),
              duration: const Duration(milliseconds: 300),
              builder: (_, v, __) => LinearProgressIndicator(
                value: v,
                minHeight: 7,
                backgroundColor: const Color(0xFFECEAE0),
                color: AppColors.gold,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(context.t(tabs[_step].$2), style: AppTheme.display(19)),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: KeyedSubtree(
              key: ValueKey(_step),
              child: switch (_step) { 0 => _stepParent(), 1 => _stepPlayer(), _ => _stepConsent() },
            ),
          ),
          const SizedBox(height: 18),
          const Divider(),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: context.t('back'),
                  style: BtnStyle.light,
                  icon: context.isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded,
                  onPressed: _step == 0 ? null : () => setState(() => _step--),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppButton(
                  label: _step == 2 ? context.t('submit') : context.t('next'),
                  icon: _step == 2 ? Icons.send_rounded : (context.isRtl ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded),
                  iconAfter: true,
                  onPressed: _canNext && !_saving ? _next : null,
                ),
              ),
            ],
          ),
          if (!_canNext)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(context.t('complete_required'),
                  textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
            ),
        ],
      ),
    );
  }

  Widget _stepParent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldLabel(context.t('parent_full_name'), required: true),
        TextField(controller: _parentName, textInputAction: TextInputAction.next),
        FieldLabel(context.t('at_relation_q'), required: true),
        RelationPicker(value: _relation, onChanged: (r) => setState(() => _relation = r)),
        if (_relation != null && !Lists.isParentRelation(_relation!))
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: DemoNotice(context.t('at_proof_note'), icon: Icons.verified_user_outlined),
          ),
        FieldLabel(context.t('residence_country'), required: true),
        KeyDropdown(value: _country, keys: Lists.countries, hint: context.t('choose'), onChanged: (v) => setState(() => _country = v)),
        FieldLabel(context.t('account_lang')),
        DropdownButtonFormField<String>(
          value: _accountLang,
          isExpanded: true,
          borderRadius: BorderRadius.circular(14),
          items: const [
            DropdownMenuItem(value: 'ar', child: Text('العربية')),
            DropdownMenuItem(value: 'en', child: Text('English')),
            DropdownMenuItem(value: 'fr', child: Text('Français')),
          ],
          onChanged: (v) => setState(() => _accountLang = v ?? 'ar'),
        ),
        FieldLabel(context.t('phone'), required: true),
        PhoneVerifyField(controller: _phone, hint: '+966', onChanged: () => setState(() {})),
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
        const SizedBox(height: 16),
        CheckTile(value: _terms, onChanged: (v) => setState(() => _terms = v), label: context.t('agree_terms')),
      ],
    );
  }

  Widget _stepPlayer() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 10),
        DemoNotice(context.t('first_name_only_note'), icon: Icons.visibility_off_outlined),
        FieldLabel(context.t('player_first_name'), required: true),
        TextField(controller: _firstName, decoration: InputDecoration(hintText: context.t('first_name_hint'))),
        FieldLabel(context.t('age'), required: true),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final a in Lists.ages)
              ChoiceChip(
                label: Text('$a', style: const TextStyle(fontWeight: FontWeight.w800)),
                selected: _age == a,
                showCheckmark: false,
                selectedColor: AppColors.gold,
                backgroundColor: AppColors.white,
                shape: StadiumBorder(side: BorderSide(color: _age == a ? AppColors.gold : AppColors.border)),
                onSelected: (_) => setState(() => _age = a),
              ),
          ],
        ),
        FieldLabel(context.t('position'), required: true),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final pos in Lists.positions)
              ChoiceChip(
                avatar: Icon(
                  _positionIcon(pos),
                  size: 18,
                  color: _position == pos ? AppColors.white : AppColors.green,
                ),
                label: Text(context.t(pos), style: const TextStyle(fontWeight: FontWeight.w800)),
                selected: _position == pos,
                showCheckmark: false,
                selectedColor: AppColors.green,
                labelStyle: TextStyle(color: _position == pos ? AppColors.white : AppColors.text),
                backgroundColor: AppColors.white,
                shape: StadiumBorder(side: BorderSide(color: _position == pos ? AppColors.green : AppColors.border)),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                onSelected: (_) => setState(() => _position = pos),
              ),
          ],
        ),
        FieldLabel(context.t('preferred_foot')),
        Wrap(
          spacing: 8,
          children: [
            for (final f in Lists.feet)
              ChoiceChip(
                label: Text(context.t(f), style: const TextStyle(fontWeight: FontWeight.w800)),
                selected: _foot == f,
                showCheckmark: false,
                selectedColor: AppColors.goldSoft,
                backgroundColor: AppColors.white,
                shape: StadiumBorder(side: BorderSide(color: _foot == f ? AppColors.gold : AppColors.border)),
                onSelected: (_) => setState(() => _foot = f),
              ),
          ],
        ),
        FieldLabel(context.t('country'), required: true),
        KeyDropdown(value: _playerCountry, keys: Lists.countries, hint: context.t('choose'), onChanged: (v) => setState(() => _playerCountry = v)),
        FieldLabel(context.t('city_optional')),
        TextField(controller: _city, decoration: InputDecoration(hintText: context.t('city_hint'))),
        FieldLabel(context.t('current_club_optional')),
        TextField(controller: _club, decoration: InputDecoration(hintText: context.t('club_hint'))),
      ],
    );
  }

  static IconData _positionIcon(String pos) => switch (pos) {
        'pos_gk' => Icons.sports_handball_outlined,
        'pos_def' => Icons.shield_outlined,
        'pos_mid' => Icons.sync_alt_rounded,
        'pos_rw' => Icons.east_rounded,
        'pos_lw' => Icons.west_rounded,
        _ => Icons.sports_soccer_outlined,
      };

  Widget _stepConsent() {
    final rows = [
      (context.t('parent_full_name'), _parentName.text),
      (context.t('player_first_name'), _firstName.text),
      (context.t('age'), _age == null ? '-' : context.years(_age!)),
      (context.t('position'), _position == null ? '-' : context.t(_position!)),
      (context.t('country'), _playerCountry == null ? '-' : context.t(_playerCountry!)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: AppColors.creamCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
          child: Column(
            children: [
              for (final r in rows)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      Text(r.$1, style: const TextStyle(color: AppColors.muted)),
                      const Spacer(),
                      Text(r.$2, style: const TextStyle(fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        CheckTile(value: _c1, onChanged: (v) => setState(() => _c1 = v), label: context.t('consent_guardian')),
        CheckTile(value: _c2, onChanged: (v) => setState(() => _c2 = v), label: context.t('consent_review')),
        CheckTile(value: _c3, onChanged: (v) => setState(() => _c3 = v), label: context.t('consent_contact')),
      ],
    );
  }
}
