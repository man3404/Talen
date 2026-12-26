import 'package:flutter/material.dart';

import '../app.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../widgets/common.dart';

/// صفحة الأندية — قريباً (تحويل لصفحة Meta AI2)
/// ليست تسجيلاً ولا حساباً: نموذج اهتمام فقط.
class ClubsScreen extends StatefulWidget {
  const ClubsScreen({super.key});

  @override
  State<ClubsScreen> createState() => _ClubsScreenState();
}

class _ClubsScreenState extends State<ClubsScreen> {
  final _parentsKey = GlobalKey();
  final _clubsKey = GlobalKey();
  final _formKey = GlobalKey();
  final _contactKey = GlobalKey();

  void _scrollTo(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    const maxW = 1180.0;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ---------- الترويسة + الهيرو ----------
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.greenDeep, AppColors.green],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: ResponsiveCenter(
                  maxWidth: maxW,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 10),
                      _TopNav(
                        wide: wide,
                        onParents: () => _scrollTo(_parentsKey),
                        onClubs: () => _scrollTo(_clubsKey),
                        onContact: () => _scrollTo(_contactKey),
                      ),
                      const SizedBox(height: 34),
                      _Hero(onNotify: () => _scrollTo(_formKey)),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              color: AppColors.gold,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 28,
                runSpacing: 4,
                children: [
                  Text(context.t('cl_band_1'),
                      style: const TextStyle(
                          color: AppColors.green,
                          fontWeight: FontWeight.w900,
                          fontSize: 12.5,
                          letterSpacing: .5)),
                  Text(context.t('cl_band_2'),
                      style: const TextStyle(
                          color: AppColors.green,
                          fontWeight: FontWeight.w900,
                          fontSize: 12.5,
                          letterSpacing: .5)),
                ],
              ),
            ),

            // ---------- رسالة لأولياء الأمور + رسالة للأندية ----------
            const SizedBox(height: 36),
            ResponsiveCenter(
              maxWidth: maxW,
              child: wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _ParentsMessage(key: _parentsKey)),
                        const SizedBox(width: 18),
                        Expanded(child: _ClubsMessage(key: _clubsKey)),
                      ],
                    )
                  : Column(
                      children: [
                        _ParentsMessage(key: _parentsKey),
                        const SizedBox(height: 16),
                        _ClubsMessage(key: _clubsKey),
                      ],
                    ),
            ),

            // ---------- كيف سيعمل لاحقاً ----------
            const SizedBox(height: 40),
            ResponsiveCenter(maxWidth: maxW, child: _HowLater(wide: wide)),

            // ---------- نموذج الاهتمام ----------
            const SizedBox(height: 40),
            ResponsiveCenter(
                maxWidth: maxW,
                child: _InterestSection(key: _formKey, wide: wide)),

            // ---------- التذييل ----------
            const SizedBox(height: 40),
            _Footer(
              key: _contactKey,
              onParents: () => _scrollTo(_parentsKey),
              onClubs: () => _scrollTo(_clubsKey),
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
class _TopNav extends StatelessWidget {
  const _TopNav(
      {required this.wide,
      required this.onParents,
      required this.onClubs,
      required this.onContact});

  final bool wide;
  final VoidCallback onParents;
  final VoidCallback onClubs;
  final VoidCallback onContact;

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    final brand = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (canPop)
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: Icon(
                context.isRtl
                    ? Icons.arrow_forward_rounded
                    : Icons.arrow_back_rounded,
                color: AppColors.white),
            tooltip: context.t('back'),
          ),
        const LogoBox(
            size: 40,
            child: Icon(Icons.sports_soccer_rounded, color: AppColors.green)),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.t('cl_brand'),
                style: AppTheme.display(16, color: AppColors.white)),
            Text(context.t('cl_coming_soon'),
                style: const TextStyle(
                    color: AppColors.gold,
                    fontSize: 12,
                    fontWeight: FontWeight.w800)),
          ],
        ),
      ],
    );

    Widget link(String k, VoidCallback onTap) => TextButton(
          onPressed: onTap,
          child: Text(context.t(k),
              style: const TextStyle(
                  color: AppColors.white, fontWeight: FontWeight.w700)),
        );

    final links = [
      link(
          'cl_nav_home',
          () => Navigator.of(context)
              .pushNamedAndRemoveUntil(Routes.home, (_) => false)),
      link('cl_for_parents', onParents),
      link('cl_for_scouts',
          () => Navigator.of(context).pushNamed(Routes.scoutDashboard)),
      link('cl_for_clubs', onClubs),
      link('contact', onContact),
    ];

    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          brand,
          const SizedBox(height: 8),
          SingleChildScrollView(
              scrollDirection: Axis.horizontal, child: Row(children: links)),
          const SizedBox(height: 6),
          const Align(
              alignment: AlignmentDirectional.centerStart,
              child: LangSwitcher(showIcon: false)),
        ],
      );
    }
    return Row(
      children: [
        brand,
        const SizedBox(width: 18),
        Expanded(
          child: SingleChildScrollView(
              scrollDirection: Axis.horizontal, child: Row(children: links)),
        ),
        const SizedBox(width: 8),
        const LangSwitcher(showIcon: false),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.onNotify});

  final VoidCallback onNotify;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Pill(context.t('cl_coming_soon'),
                icon: Icons.schedule_rounded,
                bg: AppColors.gold,
                fg: AppColors.green),
            Pill(context.t('cl_not_account'),
                icon: Icons.no_accounts_outlined,
                bg: AppColors.white10,
                fg: AppColors.white,
                border: AppColors.white20),
          ],
        ),
        const SizedBox(height: 16),
        Text(context.t('cl_hero_title'),
            style: AppTheme.display(34,
                color: AppColors.white, weight: FontWeight.w900)),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Text(context.t('cl_hero_body'),
              style: const TextStyle(
                  color: AppColors.white70, fontSize: 15.5, height: 1.7)),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final k in [
              'cl_chip_verified',
              'cl_chip_ages',
              'cl_chip_parent'
            ])
              Pill(context.t(k),
                  icon: Icons.check_circle_outline_rounded,
                  bg: AppColors.white10,
                  fg: AppColors.white,
                  border: AppColors.white20),
          ],
        ),
        const SizedBox(height: 22),
        AppButton(
          label: context.t('cl_notify_cta'),
          style: BtnStyle.gold,
          expand: false,
          icon: Icons.notifications_active_outlined,
          iconAfter: true,
          onPressed: onNotify,
        ),
      ],
    );
  }
}

class _MessageBlock extends StatelessWidget {
  const _MessageBlock({
    // ignore: unused_element_parameter
    super.key,
    required this.kicker,
    required this.title,
    required this.items,
    required this.footer,
    this.dark = false,
  });

  final String kicker;
  final String title;
  final List<(IconData, String, String)> items;
  final Widget footer;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final fg = dark ? AppColors.white : AppColors.text;
    final sub = dark ? AppColors.white70 : AppColors.muted;
    return AppCard(
      color: dark ? AppColors.greenDark : AppColors.white,
      borderColor: dark ? AppColors.greenDark : AppColors.border,
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Pill(kicker,
                icon: Icons.campaign_outlined,
                bg: dark ? AppColors.white10 : AppColors.goldSoft,
                fg: dark ? AppColors.goldLight : AppColors.goldText),
          ),
          const SizedBox(height: 12),
          Text(title, style: AppTheme.display(22, color: fg)),
          const SizedBox(height: 14),
          for (final it in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: dark ? AppColors.white10 : AppColors.greenSoft,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(it.$1,
                        color: dark ? AppColors.gold : AppColors.green,
                        size: 21),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.t(it.$2),
                            style: TextStyle(
                                color: fg,
                                fontWeight: FontWeight.w800,
                                fontSize: 15.5)),
                        const SizedBox(height: 3),
                        Text(context.t(it.$3),
                            style: TextStyle(
                                color: sub, height: 1.6, fontSize: 13.5)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          footer,
        ],
      ),
    );
  }
}

class _ParentsMessage extends StatelessWidget {
  const _ParentsMessage({super.key});

  @override
  Widget build(BuildContext context) {
    return _MessageBlock(
      kicker: context.t('cl_msg_parents'),
      title: context.t('cl_parents_title'),
      items: const [
        (Icons.verified_user_outlined, 'cl_p1_t', 'cl_p1_b'),
        (Icons.groups_2_outlined, 'cl_p2_t', 'cl_p2_b'),
        (Icons.fact_check_outlined, 'cl_p3_t', 'cl_p3_b'),
      ],
      footer: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: AppColors.successSoft,
            borderRadius: BorderRadius.circular(14)),
        child: Row(
          children: [
            const Icon(Icons.shield_outlined, color: AppColors.success),
            const SizedBox(width: 10),
            Expanded(
              child: Text(context.t('cl_parents_note'),
                  style: const TextStyle(
                      color: AppColors.success,
                      fontWeight: FontWeight.w800,
                      height: 1.5)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClubsMessage extends StatelessWidget {
  const _ClubsMessage({super.key});

  @override
  Widget build(BuildContext context) {
    return _MessageBlock(
      dark: true,
      kicker: context.t('cl_msg_clubs'),
      title: context.t('cl_clubs_title'),
      items: const [
        (Icons.groups_rounded, 'cl_c1_t', 'cl_c1_b'),
        (Icons.block_rounded, 'cl_c2_t', 'cl_c2_b'),
        (Icons.mark_email_unread_outlined, 'cl_c3_t', 'cl_c3_b'),
        (Icons.money_off_rounded, 'cl_c4_t', 'cl_c4_b'),
      ],
      footer: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.white10,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.white20),
        ),
        child: Text(context.t('cl_interest_only'),
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: AppColors.goldLight, fontWeight: FontWeight.w800)),
      ),
    );
  }
}

class _HowLater extends StatelessWidget {
  const _HowLater({required this.wide});

  final bool wide;

  @override
  Widget build(BuildContext context) {
    final steps = [
      ('01', Icons.family_restroom_rounded, 'cl_s1_t', 'cl_s1_b'),
      ('02', Icons.public_rounded, 'cl_s2_t', 'cl_s2_b'),
      ('03', Icons.handshake_outlined, 'cl_s3_t', 'cl_s3_b'),
    ];
    final cards = [
      for (var i = 0; i < steps.length; i++)
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(steps[i].$1,
                      style: AppTheme.numbers(40, color: AppColors.gold)),
                  const Spacer(),
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                        color: AppColors.greenSoft,
                        borderRadius: BorderRadius.circular(14)),
                    child: Icon(steps[i].$2, color: AppColors.green),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(context.t(steps[i].$3),
                  style: const TextStyle(
                      fontSize: 16.5, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text(context.t(steps[i].$4),
                  style: const TextStyle(color: AppColors.muted, height: 1.6)),
              if (i != steps.length - 1) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(context.t('cl_next'),
                        style: const TextStyle(
                            color: AppColors.goldText,
                            fontWeight: FontWeight.w900,
                            fontSize: 12,
                            letterSpacing: .8)),
                    const SizedBox(width: 4),
                    Icon(
                        context.isRtl
                            ? Icons.arrow_back_rounded
                            : Icons.arrow_forward_rounded,
                        size: 16,
                        color: AppColors.goldText),
                  ],
                ),
              ],
            ],
          ),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(context.t('cl_how_title'),
            kicker: context.t('cl_how_kicker')),
        const SizedBox(height: 18),
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < cards.length; i++) ...[
                Expanded(child: cards[i]),
                if (i != cards.length - 1) const SizedBox(width: 14),
              ],
            ],
          )
        else
          for (final c in cards)
            Padding(padding: const EdgeInsets.only(bottom: 12), child: c),
      ],
    );
  }
}

// =====================================================================
// نموذج الاهتمام
// =====================================================================
class _InterestSection extends StatefulWidget {
  const _InterestSection({super.key, required this.wide});

  final bool wide;

  @override
  State<_InterestSection> createState() => _InterestSectionState();
}

class _InterestSectionState extends State<_InterestSection> {
  final _club = TextEditingController();
  final _country = TextEditingController();
  final _contact = TextEditingController();
  final _email = TextEditingController();
  final _message = TextEditingController();
  bool _tried = false;
  bool _sent = false;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_club, _country, _contact, _email, _message]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _err(TextEditingController c, {bool email = false}) {
    if (!_tried) return null;
    if (c.text.trim().isEmpty) return context.t('cl_required');
    if (email && !isValidEmail(c.text)) return context.t('cl_bad_email');
    return null;
  }

  bool get _valid =>
      _club.text.trim().isNotEmpty &&
      _country.text.trim().isNotEmpty &&
      _contact.text.trim().isNotEmpty &&
      isValidEmail(_email.text);

  Future<void> _submit() async {
    setState(() => _tried = true);
    if (!_valid) return;
    setState(() => _busy = true);
    final saved = await context.app.submitClubInterest(ClubInterest(
      clubName: _club.text.trim(),
      country: _country.text.trim(),
      contactName: _contact.text.trim(),
      email: _email.text.trim(),
      message: _message.text.trim(),
      createdAt: DateTime.now().toIso8601String().substring(0, 10),
    ));
    if (!mounted) return;
    setState(() {
      _busy = false;
      _sent = saved;
    });
  }

  void _reset() {
    for (final c in [_club, _country, _contact, _email, _message]) {
      c.clear();
    }
    setState(() {
      _tried = false;
      _sent = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Pill(context.t('cl_form_kicker'),
            icon: Icons.edit_note_rounded,
            bg: AppColors.white10,
            fg: AppColors.goldLight),
        const SizedBox(height: 14),
        Text(context.t('cl_form_title'),
            style: AppTheme.display(24, color: AppColors.white)),
        const SizedBox(height: 10),
        Text(context.t('cl_form_body'),
            style: const TextStyle(color: AppColors.white70, height: 1.7)),
        const SizedBox(height: 14),
        for (final k in ['cl_chip_verified', 'cl_c4_t', 'cl_interest_only'])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                const Icon(Icons.check_circle_rounded,
                    color: AppColors.gold, size: 19),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(context.t(k),
                        style: const TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w700))),
              ],
            ),
          ),
      ],
    );

    final form = _sent
        ? SuccessPanel(
            title: context.t('cl_done_t'),
            body: context.t('cl_done_b'),
            actions: [
              AppButton(
                  label: context.t('cl_send_another'),
                  style: BtnStyle.outline,
                  onPressed: _reset),
              AppButton(
                label: context.t('back_home'),
                onPressed: () => Navigator.of(context)
                    .pushNamedAndRemoveUntil(Routes.home, (_) => false),
              ),
            ],
          )
        : AppCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FieldLabel(context.t('cl_f_club'), required: true),
                TextField(
                  controller: _club,
                  autofillHints: const [AutofillHints.organizationName],
                  decoration: InputDecoration(errorText: _err(_club)),
                  onChanged: (_) {
                    if (_tried) setState(() {});
                  },
                ),
                FieldLabel(context.t('country'), required: true),
                TextField(
                  controller: _country,
                  autofillHints: const [AutofillHints.countryName],
                  decoration: InputDecoration(errorText: _err(_country)),
                  onChanged: (_) {
                    if (_tried) setState(() {});
                  },
                ),
                FieldLabel(context.t('cl_f_contact'), required: true),
                TextField(
                  controller: _contact,
                  autofillHints: const [AutofillHints.name],
                  decoration: InputDecoration(errorText: _err(_contact)),
                  onChanged: (_) {
                    if (_tried) setState(() {});
                  },
                ),
                FieldLabel(context.t('cl_f_email'), required: true),
                TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textDirection: TextDirection.ltr,
                  autofillHints: const [AutofillHints.email],
                  decoration:
                      InputDecoration(errorText: _err(_email, email: true)),
                  onChanged: (_) {
                    if (_tried) setState(() {});
                  },
                ),
                FieldLabel(
                  context.t('cl_f_message'),
                  trailing: Text(context.t('cl_optional'),
                      style: const TextStyle(
                          color: AppColors.muted, fontSize: 12)),
                ),
                TextField(
                  controller: _message,
                  maxLines: 4,
                  decoration:
                      InputDecoration(hintText: context.t('cl_f_message_hint')),
                ),
                const SizedBox(height: 18),
                AppButton(
                  label: context.t('cl_notify_cta'),
                  style: BtnStyle.gold,
                  icon: Icons.notifications_active_outlined,
                  iconAfter: true,
                  onPressed: _busy ? null : _submit,
                ),
                const SizedBox(height: 10),
                Text(context.t('cl_interest_only'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: AppColors.muted, fontSize: 12.5)),
              ],
            ),
          );

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
            colors: [AppColors.greenMid, AppColors.greenDark]),
      ),
      child: widget.wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                    child:
                        Padding(padding: const EdgeInsets.all(8), child: info)),
                const SizedBox(width: 22),
                Expanded(child: form),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [info, const SizedBox(height: 18), form],
            ),
    );
  }
}

// =====================================================================
class _Footer extends StatelessWidget {
  const _Footer({super.key, required this.onParents, required this.onClubs});

  final VoidCallback onParents;
  final VoidCallback onClubs;

  @override
  Widget build(BuildContext context) {
    Widget link(String k, VoidCallback onTap) => InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 2),
            child: Text(context.t(k),
                style: const TextStyle(
                    color: AppColors.muted, fontWeight: FontWeight.w600)),
          ),
        );
    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: ResponsiveCenter(
        maxWidth: 1180,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const LogoBox(
                    size: 34,
                    child: Icon(Icons.sports_soccer_rounded,
                        color: AppColors.green, size: 20)),
                const SizedBox(width: 10),
                Text(context.t('cl_brand'), style: AppTheme.display(17)),
              ],
            ),
            const SizedBox(height: 8),
            Text(context.t('cl_footer_about'),
                style: const TextStyle(color: AppColors.muted)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 20,
              runSpacing: 4,
              children: [
                link('cl_for_parents', onParents),
                link(
                    'cl_for_scouts',
                    () =>
                        Navigator.of(context).pushNamed(Routes.scoutDashboard)),
                link('cl_for_clubs_soon', onClubs),
                link('nav_legal',
                    () => Navigator.of(context).pushNamed(Routes.legal)),
                link('nav_user_policies',
                    () => Navigator.of(context).pushNamed(Routes.userPolicies)),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(),
            const SizedBox(height: 6),
            Text(context.t('cl_interest_only'),
                style: const TextStyle(color: AppColors.muted, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
