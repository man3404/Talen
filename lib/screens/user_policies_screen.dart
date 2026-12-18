import 'package:flutter/material.dart';

import '../app.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/policy_content.dart';
import '../widgets/common.dart';
import '../widgets/policy_widgets.dart';

/// سياسات المستخدمين: ولي الأمر، الكشّاف، مدونة سلوك اللاعب
/// (تحويل لصفحة Meta AI4)
class UserPoliciesScreen extends StatefulWidget {
  const UserPoliciesScreen({super.key, this.initialTab = 0});

  /// 0 = ولي الأمر، 1 = الكشّاف، 2 = اللاعب
  final int initialTab;

  @override
  State<UserPoliciesScreen> createState() => _UserPoliciesScreenState();
}

/// ألوان كل سياسة: (اللون، الخلفية، الحد)
const _accents = [
  (Color(0xFF1D4ED8), Color(0xFFEEF4FF), Color(0xFFBFDBFE)),
  (Color(0xFF0E7A4B), Color(0xFFEAF8F0), Color(0xFFB9E2CB)),
  (Color(0xFFB45309), Color(0xFFFFF7E6), Color(0xFFF6D8A8)),
];

class _UserPoliciesScreenState extends State<UserPoliciesScreen> {
  late int _tab = widget.initialTab.clamp(0, 2);
  final _policiesKey = GlobalKey();
  List<GlobalKey> _keys = [];

  void _go(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 420), curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final policies = userPolicies(context.app.lang);
    final doc = policies[_tab];
    final accent = _accents[_tab];
    if (_keys.length != doc.sections.length) {
      _keys = [for (final _ in doc.sections) GlobalKey()];
    }
    final wide = MediaQuery.sizeOf(context).width >= 980;

    final tabs = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var i = 0; i < policies.length; i++)
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => setState(() => _tab = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: i == _tab ? _accents[i].$2 : AppColors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: i == _tab ? _accents[i].$1 : AppColors.border, width: i == _tab ? 1.5 : 1),
                boxShadow: i == _tab ? [BoxShadow(color: _accents[i].$1, offset: const Offset(0, 3))] : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(const [Icons.family_restroom_rounded, Icons.travel_explore_rounded, Icons.sports_soccer_rounded][i],
                      size: 18, color: i == _tab ? _accents[i].$1 : AppColors.muted),
                  const SizedBox(width: 8),
                  Text(policies[i].title,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: i == _tab ? _accents[i].$1 : AppColors.text,
                      )),
                  const SizedBox(width: 8),
                  Text(i == _tab ? '●' : '○', style: TextStyle(color: i == _tab ? _accents[i].$1 : AppColors.muted, fontSize: 11)),
                ],
              ),
            ),
          ),
      ],
    );

    final article = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: accent.$2,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: accent.$3),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 6,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.verified_user_outlined, size: 17, color: accent.$1),
                      const SizedBox(width: 6),
                      Text(doc.title, style: TextStyle(color: accent.$1, fontWeight: FontWeight.w800)),
                    ],
                  ),
                  Text.rich(TextSpan(children: [
                    TextSpan(text: '${context.t('upol_updated_label')}: '),
                    TextSpan(text: context.t('upol_date'), style: const TextStyle(fontWeight: FontWeight.w900)),
                  ]), style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
                ],
              ),
              const SizedBox(height: 10),
              Text(doc.title, style: AppTheme.display(26, weight: FontWeight.w900)),
              const SizedBox(height: 8),
              Text(doc.summary, style: const TextStyle(height: 1.8, fontSize: 15)),
              const SizedBox(height: 10),
              Text.rich(TextSpan(children: [
                TextSpan(text: '${context.t('upol_applies')} ', style: const TextStyle(fontWeight: FontWeight.w900)),
                TextSpan(text: doc.appliesTo),
              ]), style: const TextStyle(color: AppColors.muted, fontSize: 13.5)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (var i = 0; i < doc.sections.length; i++)
          PolicySectionView(key: _keys[i], section: doc.sections[i], accent: accent.$1),
      ],
    );

    final toc = AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.toc_rounded, size: 20),
              const SizedBox(width: 6),
              Expanded(child: Text(context.t('upol_contents'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16))),
              Text(context.t('upol_in_policy'), style: const TextStyle(color: AppColors.muted, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < doc.sections.length; i++)
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => _go(_keys[i]),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: accent.$1, shape: BoxShape.circle),
                      child: Text('${i + 1}', style: const TextStyle(color: AppColors.white, fontSize: 12, fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(doc.sections[i].title.replaceFirst(RegExp(r'^\d+\.\s*'), ''),
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                    ),
                    Icon(context.isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded, size: 18, color: AppColors.muted),
                  ],
                ),
              ),
            ),
        ],
      ),
    );

    final howTo = AppCard(
      color: AppColors.creamCard,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.help_outline_rounded, size: 19),
              const SizedBox(width: 6),
              Expanded(child: Text(context.t('upol_how_t'), style: const TextStyle(fontWeight: FontWeight.w900))),
            ],
          ),
          const SizedBox(height: 8),
          for (final k in ['upol_how_1', 'upol_how_2', 'upol_how_3'])
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text('• ${context.t(k)}', style: const TextStyle(color: AppColors.muted, height: 1.6, fontSize: 13)),
            ),
          const SizedBox(height: 6),
          Pill(context.t('upol_scope'), icon: Icons.public_rounded, bg: AppColors.greenSoft, fg: AppColors.green, fontSize: 11.5),
        ],
      ),
    );

    final draftNote = DraftBanner(context.t('upol_draft_body'), bold: context.t('upol_draft'));

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Column(
        children: [
          PolicyTopBar(
            title: context.t('upol_brand'),
            subtitle: context.t('upol_title'),
            onBrand: () => Navigator.of(context).pushNamedAndRemoveUntil(Routes.home, (_) => false),
            links: [
              (context.t('lg_nav_home'), false, () => Navigator.of(context).pushNamedAndRemoveUntil(Routes.home, (_) => false)),
              (context.t('upol_title'), true, () => _go(_policiesKey)),
              (context.t('nav_legal'), false, () => Navigator.of(context).pushNamed(Routes.legal)),
            ],
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 26),
                  ResponsiveCenter(
                    maxWidth: 1180,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // ---------- الهيرو ----------
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            Pill(context.t('upol_title'), icon: Icons.policy_outlined, bg: AppColors.greenSoft, fg: AppColors.green),
                            Pill(context.t('lg_draft'), bg: const Color(0xFFFFF7E6), fg: const Color(0xFFB45309)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(context.t('upol_title'), style: AppTheme.display(34, weight: FontWeight.w900)),
                        const SizedBox(height: 10),
                        Text(context.t('upol_body'), style: const TextStyle(color: AppColors.muted, fontSize: 15.5, height: 1.8)),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            Pill('${context.t('upol_updated_label')}: ${context.t('upol_date')}',
                                icon: Icons.event_outlined, bg: AppColors.white, fg: AppColors.text, border: AppColors.border),
                            Pill(context.t('upol_ages'), icon: Icons.cake_outlined, bg: AppColors.white, fg: AppColors.text, border: AppColors.border),
                            Pill(context.t('upol_region'), icon: Icons.public_rounded, bg: AppColors.white, fg: AppColors.text, border: AppColors.border),
                          ],
                        ),
                        const SizedBox(height: 16),
                        draftNote,
                        const SizedBox(height: 26),

                        // ---------- السياسات ----------
                        Container(key: _policiesKey, child: tabs),
                        const SizedBox(height: 16),
                        if (wide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: article),
                              const SizedBox(width: 18),
                              SizedBox(
                                width: 320,
                                child: Column(
                                  children: [
                                    toc,
                                    const SizedBox(height: 12),
                                    howTo,
                                    const SizedBox(height: 12),
                                    DraftBanner(context.t('upol_draft_body'), bold: context.t('upol_draft')),
                                  ],
                                ),
                              ),
                            ],
                          )
                        else ...[
                          toc,
                          const SizedBox(height: 14),
                          article,
                          const SizedBox(height: 6),
                          howTo,
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 34),
                  PolicyFooter(
                    left: context.t('upol_footer_l'),
                    right: '${context.t('upol_updated_label')}: ${context.t('upol_date')}',
                    note: context.t('upol_footer_note'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
