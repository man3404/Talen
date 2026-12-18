import 'package:flutter/material.dart';

import '../app.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../widgets/common.dart';

/// إضافة موهبة من لوحة ولي الأمر:
/// صلة القرابة بالموهبة (أب، أم، جد، عم، خال…) + بيانات الموهبة + الإقرار
class AddTalentScreen extends StatefulWidget {
  const AddTalentScreen({super.key});

  @override
  State<AddTalentScreen> createState() => _AddTalentScreenState();
}

class _AddTalentScreenState extends State<AddTalentScreen> {
  String? _relation;
  final _otherRelation = TextEditingController();
  final _firstName = TextEditingController();
  int? _age;
  String? _position;
  String _foot = 'foot_right';
  String? _country;
  final _city = TextEditingController();
  final _club = TextEditingController();
  bool _c1 = false, _c2 = false, _c3 = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    for (final c in [_firstName, _otherRelation]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in [_otherRelation, _firstName, _city, _club]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _relationValid =>
      _relation != null && (_relation != 'rel_other' || _otherRelation.text.trim().length >= 2);

  bool get _valid =>
      _relationValid &&
      _firstName.text.trim().length >= 2 &&
      _age != null &&
      _position != null &&
      _country != null &&
      _c1 &&
      _c2 &&
      _c3;

  Future<void> _submit() async {
    if (!_valid || _saving) return;
    setState(() => _saving = true);
    final app = context.app;
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    final name = _firstName.text.trim();
    // "أخرى": نحفظ النص الذي كتبه ولي الأمر (يُعرض كما هو)
    final relation = _relation == 'rel_other' ? _otherRelation.text.trim() : _relation!;
    await app.addTalent(
      relationKey: relation,
      firstName: name,
      age: _age!,
      positionKey: _position!,
      countryKey: _country!,
      footKey: _foot,
      city: _city.text,
      club: _club.text,
    );
    if (!mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(context.t('at_added', {'name': name}))));
    nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;

    Widget card(IconData icon, String title, String? sub, List<Widget> children) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    CircleAvatar(radius: 18, backgroundColor: AppColors.green, child: Icon(icon, color: AppColors.white, size: 19)),
                    const SizedBox(width: 10),
                    Expanded(child: Text(title, style: AppTheme.display(19))),
                  ],
                ),
                if (sub != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(sub, style: const TextStyle(color: AppColors.muted, height: 1.5)),
                  ),
                ...children,
              ],
            ),
          ),
        );

    final relationCard = card(Icons.family_restroom_rounded, context.t('at_relation_q'), context.t('at_relation_sub'), [
      const SizedBox(height: 14),
      RelationPicker(value: _relation, onChanged: (r) => setState(() => _relation = r)),
      if (_relation == 'rel_other') ...[
        FieldLabel(context.t('at_other_relation'), required: true),
        TextField(controller: _otherRelation, decoration: InputDecoration(hintText: context.t('at_other_hint'))),
      ],
      if (_relation != null && !Lists.isParentRelation(_relation!))
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: DemoNotice(context.t('at_proof_note'), icon: Icons.verified_user_outlined),
        ),
    ]);

    final talentCard = card(Icons.sports_soccer_rounded, context.t('at_talent_info'), null, [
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
              label: Text(context.t(pos), style: const TextStyle(fontWeight: FontWeight.w800)),
              selected: _position == pos,
              showCheckmark: false,
              selectedColor: AppColors.green,
              labelStyle: TextStyle(color: _position == pos ? AppColors.white : AppColors.text),
              backgroundColor: AppColors.white,
              shape: StadiumBorder(side: BorderSide(color: _position == pos ? AppColors.green : AppColors.border)),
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
      KeyDropdown(value: _country, keys: Lists.countries, hint: context.t('choose'), onChanged: (v) => setState(() => _country = v)),
      FieldLabel(context.t('city_optional')),
      TextField(controller: _city, decoration: InputDecoration(hintText: context.t('city_hint'))),
      FieldLabel(context.t('current_club_optional')),
      TextField(controller: _club, decoration: InputDecoration(hintText: context.t('club_hint'))),
    ]);

    final consentCard = card(Icons.verified_user_outlined, context.t('preg_s3'), null, [
      const SizedBox(height: 12),
      CheckTile(value: _c1, onChanged: (v) => setState(() => _c1 = v), label: context.t('at_consent_guardian')),
      CheckTile(value: _c2, onChanged: (v) => setState(() => _c2 = v), label: context.t('consent_review')),
      CheckTile(value: _c3, onChanged: (v) => setState(() => _c3 = v), label: context.t('consent_contact')),
    ]);

    final submit = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!_valid)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(context.t('complete_required'),
                textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
          ),
        AppButton(
          label: context.t('at_submit'),
          style: BtnStyle.gold,
          icon: Icons.person_add_alt_1_rounded,
          onPressed: _valid && !_saving ? _submit : null,
        ),
      ],
    );

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              color: AppColors.greenDark,
              child: SafeArea(
                bottom: false,
                child: ResponsiveCenter(
                  maxWidth: wide ? 1180 : 720,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DarkHeader(
                          title: context.t('at_title'),
                          subtitle: context.t('parent_dashboard'),
                          logo: const LogoBox(size: 42, child: Icon(Icons.person_add_alt_1_rounded, color: AppColors.green)),
                        ),
                        const SizedBox(height: 14),
                        Text(context.t('at_sub'), style: const TextStyle(color: AppColors.white70, height: 1.6)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            ResponsiveCenter(
              maxWidth: wide ? 1180 : 720,
              child: wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: Column(children: [relationCard, consentCard, submit])),
                        const SizedBox(width: 18),
                        Expanded(child: talentCard),
                      ],
                    )
                  : Column(children: [relationCard, talentCard, consentCard, submit]),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

/// نص صلة القرابة للعرض: مفتاح ترجمة أو نص حرّ كتبه ولي الأمر
String relationLabel(BuildContext context, String relationKey) =>
    relationKey.startsWith('rel_') ? context.t(relationKey) : relationKey;

/// تأكيد أن الملف لا يُنشر قبل إثبات الوصاية (لغير الأب والأم)
bool needsGuardianProof(String relationKey) => !Lists.isParentRelation(relationKey);

/// مسار الشاشة (للاستخدام من لوحة ولي الأمر)
void openAddTalent(BuildContext context) => Navigator.of(context).pushNamed(Routes.addTalent);
