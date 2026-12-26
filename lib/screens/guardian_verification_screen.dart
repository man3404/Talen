import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../widgets/common.dart';
import '../widgets/verify_widgets.dart';

enum _Rec { idle, countdown, recording, done }

/// تحقق ولي الأمر — 3 خطوات: التسجيل الأولي، البيانات والوثيقة، فيديو الإقرار.
/// تفتح لطفل محدد (childId) من لوحة ولي الأمر، أو بدونه لتسجيل طفل جديد وتوثيقه.
class GuardianVerificationScreen extends StatefulWidget {
  const GuardianVerificationScreen({super.key, this.childId});

  final String? childId;

  @override
  State<GuardianVerificationScreen> createState() => _GuardianVerificationScreenState();
}

class _GuardianVerificationScreenState extends State<GuardianVerificationScreen> {
  static const _minSeconds = 10;
  static const _maxSeconds = 60;

  int _step = 0;
  bool _ready = false;
  bool _saving = false;
  GuardianVerification? _sent;

  // الخطوة 1
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _hasAccount = false;
  bool _terms = false;
  bool _otpSent = false;
  final _otp = List.generate(4, (_) => TextEditingController());
  final _otpFocus = List.generate(4, (_) => FocusNode());

  // الخطوة 2
  String? _childId;
  final _guardian = TextEditingController();
  final _nameOnDoc = TextEditingController();
  String? _relation;
  String _docType = Lists.idDocs.first;
  bool _docAttached = false;
  bool _proofAttached = false;
  final _childName = TextEditingController();
  int? _age;
  String? _position;
  String? _country;
  final _city = TextEditingController();

  // الخطوة 3
  _Rec _rec = _Rec.idle;
  Timer? _timer;
  int _count = 3;
  int _seconds = 0;
  bool _consent = false;
  final _prompter = ScrollController();

  void _refresh() => setState(() {});

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    final app = context.app;
    _hasAccount = app.parentEmail != null;
    _email.text = app.parentEmail ?? '';
    _phone.text = app.parentPhone ?? '';
    _guardian.text = app.parentFullName ?? '';
    if (app.childrenToVerify.any((p) => p.id == widget.childId)) _childId = widget.childId;
    // بعد التعبئة المبدئية حتى لا يُستدعى setState أثناء البناء
    for (final c in [_email, _password, _guardian, _nameOnDoc, _childName]) {
      c.addListener(_refresh);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _prompter.dispose();
    for (final c in [_email, _phone, _password, _guardian, _nameOnDoc, _childName, _city, ..._otp]) {
      c.dispose();
    }
    for (final f in _otpFocus) {
      f.dispose();
    }
    super.dispose();
  }

  // ---------------- التحقق من الحقول ----------------
  bool get _phoneValid => _phone.text.replaceAll(RegExp(r'\D'), '').length >= 8;

  bool get _step1Valid =>
      isValidEmail(_email.text) &&
      _phoneValid &&
      (_hasAccount || (_password.text.length >= 6 && _terms)) &&
      _otpSent &&
      _otp.every((c) => c.text.isNotEmpty);

  Player? get _child => _childId == null ? null : context.app.playerById(_childId!);

  /// صلة القرابة: من ملف الطفل إن كان مسجّلاً، وإلا من الاختيار
  String? get _relationKey => _child?.relationKey ?? _relation;

  bool get _needsProof => _relationKey != null && !Lists.isParentRelation(_relationKey!);

  bool get _step2Valid =>
      _guardian.text.trim().length >= 3 &&
      _nameOnDoc.text.trim().length >= 3 &&
      _relationKey != null &&
      _docAttached &&
      (!_needsProof || _proofAttached) &&
      (_child != null ||
          (_childName.text.trim().length >= 2 && _age != null && _position != null && _country != null));

  bool get _step3Valid => _rec == _Rec.done && _consent;

  bool get _canNext => switch (_step) { 0 => _step1Valid, 1 => _step2Valid, _ => _step3Valid };

  // ---------------- رمز التحقق ----------------
  void _sendOtp() {
    for (final c in _otp) {
      c.clear();
    }
    setState(() => _otpSent = true);
    // المربعات معطّلة حتى يُعاد البناء، لذا ننقل التركيز بعده
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _otpFocus.first.requestFocus();
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.t('otp_sent'))));
  }

  /// يدعم لصق الرمز كاملاً والأرقام العربية (٠–٩)
  void _onOtp(int index, String value) {
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    final digits = value.split('').map((ch) {
      final i = arabic.indexOf(ch);
      return i >= 0 ? '$i' : ch;
    }).toList();
    if (digits.isEmpty) {
      if (index > 0) _otpFocus[index - 1].requestFocus();
      setState(() {});
      return;
    }
    // كتابة رقم فوق رقم موجود في المربع نفسه: نأخذ الأخير
    final incoming = digits.length == 2 ? [digits.last] : digits;
    var i = index;
    for (final d in incoming) {
      if (i > 3) break;
      _otp[i].value = TextEditingValue(text: d, selection: const TextSelection.collapsed(offset: 1));
      i++;
    }
    i > 3 ? _otpFocus[3].unfocus() : _otpFocus[i].requestFocus();
    setState(() {});
  }

  // ---------------- التسجيل المحاكى ----------------
  void _startRecording() {
    _timer?.cancel();
    if (_prompter.hasClients) _prompter.jumpTo(0);
    setState(() {
      _rec = _Rec.countdown;
      _count = 3;
      _seconds = 0;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_rec == _Rec.countdown) {
        setState(() {
          _count--;
          if (_count == 0) _rec = _Rec.recording;
        });
        if (_rec == _Rec.recording && _prompter.hasClients) {
          _prompter.animateTo(_prompter.position.maxScrollExtent,
              duration: const Duration(seconds: 25), curve: Curves.linear);
        }
        return;
      }
      setState(() => _seconds++);
      if (_seconds >= _maxSeconds) _stopRecording();
    });
  }

  void _stopRecording() {
    _timer?.cancel();
    if (_prompter.hasClients) _prompter.jumpTo(_prompter.offset);
    setState(() => _rec = _Rec.done);
  }

  void _resetRecording() {
    _timer?.cancel();
    if (_prompter.hasClients) _prompter.jumpTo(0);
    setState(() {
      _rec = _Rec.idle;
      _seconds = 0;
    });
  }

  // ---------------- التنقل والإرسال ----------------
  void _goTo(int step) {
    // النص المقروء يعتمد على البيانات، لذا يُعاد التسجيل بعد الرجوع لتعديلها
    if (_rec != _Rec.idle) _resetRecording();
    setState(() => _step = step);
  }

  Future<void> _next() async {
    if (_saving || !_canNext) return;
    if (_step < 2) {
      _goTo(_step + 1);
      return;
    }
    setState(() => _saving = true);
    final app = context.app;
    final guardian = _guardian.text.trim();
    final relation = _relationKey!;
    var child = _child;
    if (child == null) {
      final name = _childName.text.trim().split(' ').first;
      final id = _hasAccount
          ? await app.addTalent(
              relationKey: relation,
              firstName: name,
              age: _age!,
              positionKey: _position!,
              countryKey: _country!,
              footKey: 'foot_right',
              city: _city.text,
            )
          : await app.registerChild(
              parent: guardian,
              relation: relation,
              parentCountryKey: _country!,
              accountLang: app.lang,
              phone: _phone.text.trim(),
              email: _email.text.trim(),
              firstName: name,
              age: _age!,
              positionKey: _position!,
              countryKey: _country!,
              footKey: 'foot_right',
              city: _city.text.trim(),
            );
      child = id == null ? null : app.playerById(id);
      if (child == null) {
        // رسالة الخطأ ظهرت من AppState
        if (mounted) setState(() => _saving = false);
        return;
      }
      _childId = id;
    }
    final request = GuardianVerification(
      id: app.nextVerificationId(),
      playerId: child.id,
      guardianName: guardian,
      nameOnDoc: _nameOnDoc.text.trim(),
      relationKey: relation,
      childName: child.firstName,
      childAge: child.age,
      positionKey: child.positionKey,
      cityKey: child.cityKey,
      countryKey: child.countryKey,
      email: _email.text.trim(),
      phone: _phone.text.trim(),
      docType: _docType,
      hasProof: _needsProof && _proofAttached,
      videoSeconds: _seconds,
      createdAt: DateTime.now().toIso8601String(),
    );
    final saved = await app.submitVerification(request);
    if (!mounted) return;
    if (!saved) {
      setState(() => _saving = false);
      return;
    }
    setState(() {
      _saving = false;
      _sent = request;
    });
  }

  // ======================================================================
  @override
  Widget build(BuildContext context) {
    final sent = _sent;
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
                  maxWidth: 1024,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DarkHeader(
                          title: context.t('gv_header'),
                          subtitle: context.t('platform_demo'),
                          logo: const LogoBox(size: 42, child: Icon(Icons.verified_user_outlined, color: AppColors.green)),
                        ),
                        const SizedBox(height: 14),
                        DemoNotice(context.t('gv_demo_warn'), onDark: true, icon: Icons.error_outline_rounded),
                        const SizedBox(height: 18),
                        Text(context.t('gv_nav'), style: AppTheme.display(27, color: AppColors.white, weight: FontWeight.w900)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            ResponsiveCenter(
              maxWidth: 1024,
              child: sent != null
                  ? _success(sent)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _stepTabs(),
                        const SizedBox(height: 16),
                        AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              KeyedSubtree(
                                key: ValueKey(_step),
                                child: switch (_step) { 0 => _stepAccount(), 1 => _stepDetails(), _ => _stepVideo() },
                              ),
                              const SizedBox(height: 20),
                              _navButtons(),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _success(GuardianVerification v) => SuccessPanel(
        title: context.t('gv_done_t'),
        body: context.t('gv_done_b', {'id': v.id, 'name': v.childName}),
        actions: [
          AppButton(
            label: context.t('go_dashboard'),
            icon: Icons.dashboard_outlined,
            onPressed: () => Navigator.of(context).pushReplacementNamed(Routes.dashboard),
          ),
          if (context.app.cloud == null) AppButton(
            label: context.t('view_in_admin'),
            style: BtnStyle.outline,
            icon: Icons.admin_panel_settings_outlined,
            onPressed: () => Navigator.of(context).pushReplacementNamed(Routes.adminVerify),
          ),
        ],
      );

  Widget _stepTabs() {
    const labels = ['gv_s1', 'gv_s2', 'gv_s3'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < labels.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: InkWell(
                    onTap: i < _step ? () => _goTo(i) : null,
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: i == _step ? AppColors.white : AppColors.creamCard,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: i == _step ? AppColors.green : AppColors.border,
                          width: i == _step ? 1.8 : 1.2,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 15,
                            backgroundColor:
                                i == _step ? AppColors.green : (i < _step ? AppColors.success : AppColors.border),
                            child: i < _step
                                ? const Icon(Icons.check_rounded, size: 17, color: AppColors.white)
                                : Text('${i + 1}',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: i == _step ? AppColors.white : AppColors.muted)),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            context.t(labels[i]),
                            style: TextStyle(
                              fontSize: 12.5,
                              height: 1.35,
                              fontWeight: FontWeight.w800,
                              color: i == _step ? AppColors.text : AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var i = 0; i < labels.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: i <= _step ? AppColors.gold : AppColors.border,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Text(context.t('step_of', {'n': _step + 1, 'total': labels.length}),
            style: const TextStyle(color: AppColors.muted, fontSize: 12.5, fontWeight: FontWeight.w700)),
      ],
    );
  }

  Widget _navButtons() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(),
        const SizedBox(height: 12),
        Row(
          children: [
            if (_step > 0) ...[
              Expanded(
                child: AppButton(
                  label: context.t('back'),
                  style: BtnStyle.light,
                  onPressed: _saving ? null : () => _goTo(_step - 1),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              flex: 2,
              child: AppButton(
                label: context.t(_step == 2 ? 'gv_submit' : 'gv_continue'),
                icon: _step == 2
                    ? Icons.send_rounded
                    : (context.isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded),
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
    );
  }

  /// حقلان جنباً إلى جنب على الشاشات العريضة
  Widget _pair(Widget a, Widget b) => LayoutBuilder(
        builder: (context, box) => box.maxWidth >= 600
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [Expanded(child: a), const SizedBox(width: 16), Expanded(child: b)],
              )
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [a, b]),
      );

  Widget _field(String label, Widget child, {bool required = true}) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [FieldLabel(label, required: required), child],
      );

  // ---------------- الخطوة 1: التسجيل الأولي ----------------
  Widget _stepAccount() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(context.t('gv_s1'), style: AppTheme.display(20)),
        const SizedBox(height: 4),
        Text(context.t('gv_s1_note'), style: const TextStyle(color: AppColors.muted, height: 1.6)),
        _pair(
          _field(
            context.t('email'),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textDirection: TextDirection.ltr,
              decoration: const InputDecoration(
                hintText: 'guardian.demo@example.com',
                prefixIcon: Icon(Icons.mail_outline_rounded),
              ),
            ),
          ),
          _field(
            context.t('phone'),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              textDirection: TextDirection.ltr,
              decoration: const InputDecoration(hintText: '+966 500 000 000', prefixIcon: Icon(Icons.phone_outlined)),
              // تغيير الرقم يلغي الرمز المُرسل للرقم السابق
              onChanged: (_) => setState(() => _otpSent = false),
            ),
          ),
        ),
        if (!_hasAccount)
          _field(
            context.t('password'),
            TextField(
              controller: _password,
              obscureText: _obscure,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                hintText: context.t('password_hint'),
                prefixIcon: const Icon(Icons.key_outlined),
                suffixIcon: IconButton(
                  onPressed: () => setState(() => _obscure = !_obscure),
                  icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                ),
              ),
            ),
          ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.creamCard,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 10,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.t('gv_otp_t'), style: const TextStyle(fontWeight: FontWeight.w800)),
                      Text(context.t('gv_otp_sub'), style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
                    ],
                  ),
                  AppButton(
                    label: context.t(_otpSent ? 'gv_otp_resend' : 'gv_otp_send'),
                    style: BtnStyle.outline,
                    expand: false,
                    height: 44,
                    onPressed: _phoneValid ? _sendOtp : null,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < 4; i++)
                      Flexible(
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 64),
                          margin: const EdgeInsets.symmetric(horizontal: 5),
                          child: TextField(
                            controller: _otp[i],
                            focusNode: _otpFocus[i],
                            enabled: _otpSent,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                            inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[0-9٠-٩]'))],
                            decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(vertical: 14)),
                            onChanged: (v) => _onOtp(i, v),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (!_hasAccount) ...[
          const SizedBox(height: 14),
          CheckTile(value: _terms, onChanged: (v) => setState(() => _terms = v), label: context.t('agree_terms')),
        ],
      ],
    );
  }

  // ---------------- الخطوة 2: بيانات ولي الأمر والطفل ----------------
  Widget _stepDetails() {
    final app = context.app;
    final eligible = app.childrenToVerify;
    final child = _child;
    final differs = _nameOnDoc.text.trim().length >= 3 &&
        _guardian.text.trim().length >= 3 &&
        !GuardianVerification.sameName(_guardian.text, _nameOnDoc.text);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(context.t('gv_child'), style: AppTheme.display(20)),
        if (eligible.isNotEmpty) ...[
          FieldLabel(context.t('gv_child_q'), required: true),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in eligible) _choice(p.firstName, _childId == p.id, () => _selectChild(p.id)),
              _choice(context.t('gv_new_child'), _childId == null, () => _selectChild(null)),
            ],
          ),
        ] else if (app.children.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: DemoNotice(context.t('gv_all_done'), icon: Icons.info_outline_rounded),
          ),
        if (child != null)
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.creamCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  InitialAvatar(letter: child.initial, size: 46),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(child.firstName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                        Text('${context.years(child.age)} • ${context.t(child.positionKey)}',
                            style: const TextStyle(color: AppColors.muted)),
                        Text('${context.t('at_your_relation')}: ${context.t(child.relationKey)}',
                            style: const TextStyle(color: AppColors.muted)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          )
        else ...[
          FieldLabel(context.t('at_relation_q'), required: true),
          RelationPicker(
            value: _relation,
            onChanged: (r) => setState(() {
              _relation = r;
              _proofAttached = false;
            }),
          ),
          FieldLabel(context.t('player_first_name'), required: true),
          TextField(controller: _childName, decoration: InputDecoration(hintText: context.t('first_name_hint'))),
          FieldLabel(context.t('age'), required: true),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final a in Lists.ages) _choice('$a', _age == a, () => setState(() => _age = a))],
          ),
          _pair(
            _field(
              context.t('position'),
              KeyDropdown(
                value: _position,
                keys: Lists.positions,
                hint: context.t('choose'),
                onChanged: (v) => setState(() => _position = v),
              ),
            ),
            _field(
              context.t('residence_country'),
              KeyDropdown(
                value: _country,
                keys: Lists.countries,
                hint: context.t('choose'),
                onChanged: (v) => setState(() => _country = v),
              ),
            ),
          ),
          FieldLabel(context.t('city_optional')),
          TextField(controller: _city, decoration: InputDecoration(hintText: context.t('city_hint'))),
        ],
        const SizedBox(height: 22),
        const Divider(),
        const SizedBox(height: 14),
        Text(context.t('gv_guardian'), style: AppTheme.display(20)),
        _pair(
          _field(context.t('parent_full_name'), TextField(controller: _guardian)),
          _field(
            context.t('gv_doc_type'),
            KeyDropdown(
              value: _docType,
              keys: Lists.idDocs,
              hint: context.t('choose'),
              onChanged: (v) => setState(() => _docType = v ?? _docType),
            ),
          ),
        ),
        FieldLabel(context.t('gv_name_on_doc'), required: true),
        TextField(controller: _nameOnDoc, decoration: InputDecoration(hintText: context.t('full_name_hint'))),
        if (differs)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: DemoNotice(context.t('gv_name_differs'), icon: Icons.warning_amber_rounded),
          ),
        const SizedBox(height: 14),
        _attachTile(
          attached: _docAttached,
          label: context.t('gv_doc_pick'),
          doneLabel: context.t('gv_doc_done'),
          hint: context.t('gv_doc_hint'),
          onChanged: (v) => setState(() => _docAttached = v),
        ),
        if (_needsProof) ...[
          const SizedBox(height: 12),
          _attachTile(
            attached: _proofAttached,
            label: context.t('gv_proof_pick'),
            doneLabel: context.t('gv_proof_done'),
            hint: context.t('at_proof_note'),
            onChanged: (v) => setState(() => _proofAttached = v),
          ),
        ],
      ],
    );
  }

  void _selectChild(String? id) => setState(() {
        _childId = id;
        _proofAttached = false;
      });

  Widget _choice(String label, bool selected, VoidCallback onTap) => ChoiceChip(
        label: Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
        selected: selected,
        showCheckmark: false,
        selectedColor: AppColors.gold,
        backgroundColor: AppColors.white,
        shape: StadiumBorder(side: BorderSide(color: selected ? AppColors.gold : AppColors.border)),
        onSelected: (_) => onTap(),
      );

  Widget _attachTile({
    required bool attached,
    required String label,
    required String doneLabel,
    required String hint,
    required ValueChanged<bool> onChanged,
  }) {
    return InkWell(
      onTap: attached ? null : () => onChanged(true),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: attached ? AppColors.successSoft : AppColors.creamCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: attached ? AppColors.success : AppColors.border, width: 1.4),
        ),
        child: Row(
          children: [
            Icon(attached ? Icons.task_alt_rounded : Icons.upload_file_outlined,
                color: attached ? AppColors.success : AppColors.green, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(attached ? doneLabel : label, style: const TextStyle(fontWeight: FontWeight.w800)),
                  Text(hint, style: const TextStyle(color: AppColors.muted, fontSize: 12.5, height: 1.5)),
                ],
              ),
            ),
            if (attached)
              IconButton(
                tooltip: context.t('remove'),
                onPressed: () => onChanged(false),
                icon: const Icon(Icons.close_rounded),
              ),
          ],
        ),
      ),
    );
  }

  // ---------------- الخطوة 3: فيديو الإقرار ----------------
  Widget _stepVideo() {
    final child = _child;
    final statement = guardianStatement(
      context,
      guardian: _guardian.text.trim(),
      relationKey: _relationKey ?? 'rel_guardian',
      child: child?.firstName ?? _childName.text.trim().split(' ').first,
      age: child?.age ?? _age ?? 0,
    );

    final camera = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GuardianVideoFrame(
          dimmed: _rec == _Rec.idle,
          overlay: [
            PositionedDirectional(
              top: 12,
              start: 12,
              end: 12,
              child: Align(
                alignment: AlignmentDirectional.topStart,
                child: switch (_rec) {
                  _Rec.idle => Pill(context.t('gv_cam_ready'),
                      icon: Icons.videocam_outlined, bg: AppColors.white, fg: AppColors.text),
                  _Rec.countdown => const SizedBox.shrink(),
                  _Rec.recording => Pill('${context.t('gv_rec')} ${clockText(_seconds)}',
                      icon: Icons.fiber_manual_record_rounded, bg: AppColors.danger, fg: AppColors.white),
                  _Rec.done => Pill(context.t('gv_cam_review'),
                      icon: Icons.check_circle_outline_rounded, bg: AppColors.successSoft, fg: AppColors.success),
                },
              ),
            ),
            if (_rec == _Rec.countdown)
              Center(child: Text('$_count', style: AppTheme.numbers(96, color: AppColors.white))),
            if (_rec == _Rec.done)
              Center(child: Text(clockText(_seconds), style: AppTheme.numbers(44, color: AppColors.white))),
          ],
        ),
        const SizedBox(height: 12),
        switch (_rec) {
          _Rec.idle => AppButton(
              label: context.t('gv_rec_start'),
              style: BtnStyle.danger,
              icon: Icons.fiber_manual_record_rounded,
              onPressed: _startRecording,
            ),
          _Rec.countdown => AppButton(label: context.t('gv_rec_start'), onPressed: null),
          _Rec.recording => AppButton(
              label: _seconds < _minSeconds
                  ? context.t('gv_rec_min', {'n': _minSeconds})
                  : context.t('gv_rec_stop'),
              icon: Icons.stop_rounded,
              onPressed: _seconds < _minSeconds ? null : _stopRecording,
            ),
          _Rec.done => AppButton(
              label: context.t('gv_rec_again'),
              style: BtnStyle.outline,
              icon: Icons.replay_rounded,
              onPressed: _resetRecording,
            ),
        },
      ],
    );

    final prompter = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.greenDark, borderRadius: BorderRadius.circular(20)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.t('gv_read_this'), style: const TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              SizedBox(
                height: 210,
                child: SingleChildScrollView(
                  controller: _prompter,
                  child: Text(
                    statement,
                    style: const TextStyle(color: AppColors.white, fontSize: 17, height: 2, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (final tip in const [
          (Icons.light_mode_outlined, 'gv_tip_light'),
          (Icons.face_outlined, 'gv_tip_face'),
          (Icons.person_outline_rounded, 'gv_tip_alone'),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Icon(tip.$1, size: 19, color: AppColors.green),
                const SizedBox(width: 8),
                Expanded(child: Text(context.t(tip.$2), style: const TextStyle(fontWeight: FontWeight.w700))),
              ],
            ),
          ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(context.t('gv_s3'), style: AppTheme.display(20)),
        const SizedBox(height: 4),
        Text(context.t('gv_video_sub'), style: const TextStyle(color: AppColors.muted, height: 1.6)),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, box) => box.maxWidth >= 760
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 23, child: camera),
                    const SizedBox(width: 18),
                    Expanded(flex: 20, child: prompter),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [prompter, const SizedBox(height: 8), camera],
                ),
        ),
        const SizedBox(height: 16),
        CheckTile(value: _consent, onChanged: (v) => setState(() => _consent = v), label: context.t('gv_consent_use')),
      ],
    );
  }
}
