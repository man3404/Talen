import 'package:flutter/material.dart';

import '../app.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/policy_content.dart';
import '../widgets/common.dart';
import '../widgets/policy_widgets.dart';

/// السياسات القانونية: سياسة الخصوصية، شروط الاستخدام، الأحكام والشروط
/// (تحويل لصفحة Meta AI3)
class LegalScreen extends StatefulWidget {
  const LegalScreen({super.key, this.initialDoc});

  /// 0 = الخصوصية، 1 = الشروط، 2 = الأحكام — null = صفحة الاختيار
  final int? initialDoc;

  @override
  State<LegalScreen> createState() => _LegalScreenState();
}

class _LegalScreenState extends State<LegalScreen> {
  late int? _doc = widget.initialDoc;
  final _scroll = ScrollController();

  void _open(int? i) {
    setState(() => _doc = i);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final docs = legalDocs(context.app.lang);
    final doc = _doc;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Column(
        children: [
          PolicyTopBar(
            title: context.t('lg_brand'),
            subtitle: context.t('lg_brand_sub'),
            onBrand: () => _open(null),
            links: [
              (context.t('lg_nav_home'), doc == null, () => _open(null)),
              for (var i = 0; i < docs.length; i++) (docs[i].title, doc == i, () => _open(i)),
            ],
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: _scroll,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 26),
                  ResponsiveCenter(
                    maxWidth: doc == null ? 1180 : 860,
                    child: doc == null
                        ? _Hub(docs: docs, onOpen: _open)
                        : _DocView(docs: docs, index: doc, onOpen: _open),
                  ),
                  const SizedBox(height: 34),
                  PolicyFooter(left: context.t('lg_footer'), right: context.t('lg_draft')),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
class _Hub extends StatelessWidget {
  const _Hub({required this.docs, required this.onOpen});

  final List<PolicyDoc> docs;
  final ValueChanged<int?> onOpen;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;

    final hero = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(width: 22, height: 3, color: AppColors.gold),
            const SizedBox(width: 8),
            Flexible(
              child: Text(context.t('lg_kicker'),
                  style: const TextStyle(color: AppColors.goldText, fontWeight: FontWeight.w800, fontSize: 13)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(context.t('lg_title'), style: AppTheme.display(34, weight: FontWeight.w900)),
        const SizedBox(height: 12),
        Text(context.t('lg_body'), style: const TextStyle(color: AppColors.muted, fontSize: 15.5, height: 1.8)),
        const SizedBox(height: 18),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            AppButton(
              label: '${context.t('lg_read')} — ${docs[0].title}',
              expand: false,
              icon: Icons.menu_book_outlined,
              onPressed: () => onOpen(0),
            ),
            AppButton(
              label: docs[2].title,
              style: BtnStyle.outline,
              expand: false,
              onPressed: () => onOpen(2),
            ),
          ],
        ),
      ],
    );

    final aside = AppCard(
      color: AppColors.greenDark,
      borderColor: AppColors.greenDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.family_restroom_rounded, color: AppColors.gold),
              const SizedBox(width: 8),
              Expanded(
                child: Text(context.t('lg_for_parents'),
                    style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w800, fontSize: 16)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(context.t('lg_aside_body'), style: const TextStyle(color: AppColors.white70, height: 1.7)),
          const SizedBox(height: 14),
          Pill(context.t('lg_draft'), icon: Icons.edit_note_rounded, bg: AppColors.white10, fg: AppColors.goldLight),
        ],
      ),
    );

    final cards = [
      for (var i = 0; i < docs.length; i++)
        _DocCard(
          number: (i + 1).toString().padLeft(2, '0'),
          icon: const [Icons.lock_outline_rounded, Icons.gavel_rounded, Icons.balance_rounded][i],
          doc: docs[i],
          onRead: () => onOpen(i),
        ),
    ];

    const guarantees = [
      (Icons.badge_outlined, 'lg_g1'),
      (Icons.block_rounded, 'lg_g2'),
      (Icons.campaign_outlined, 'lg_g3'),
      (Icons.delete_outline_rounded, 'lg_g4'),
    ];

    final guaranteesCard = AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.t('lg_guarantees'), style: AppTheme.display(20)),
          const SizedBox(height: 12),
          for (final g in guarantees)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(color: AppColors.greenSoft, borderRadius: BorderRadius.circular(11)),
                    child: Icon(g.$1, color: AppColors.green, size: 19),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(context.t(g.$2), style: const TextStyle(fontWeight: FontWeight.w700))),
                ],
              ),
            ),
        ],
      ),
    );

    final contactCard = AppCard(
      color: AppColors.creamCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.t('lg_contact_t'), style: AppTheme.display(20)),
          const SizedBox(height: 10),
          Text(context.t('lg_contact_b'), style: const TextStyle(color: AppColors.muted, height: 1.7)),
          const SizedBox(height: 12),
          Text(context.t('lg_updated'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5)),
          const SizedBox(height: 14),
          AppButton(
            label: context.t('nav_user_policies'),
            style: BtnStyle.outline,
            icon: Icons.groups_outlined,
            expand: false,
            onPressed: () => Navigator.of(context).pushNamed(Routes.userPolicies),
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 3, child: hero),
              const SizedBox(width: 28),
              Expanded(flex: 2, child: aside),
            ],
          )
        else ...[
          hero,
          const SizedBox(height: 18),
          aside,
        ],
        const SizedBox(height: 22),
        DraftBanner(context.t('lg_disclaimer')),
        const SizedBox(height: 30),
        Row(
          children: [
            Expanded(child: Text(context.t('lg_choose'), style: AppTheme.display(22))),
            Pill(context.t('lg_legal_doc'), bg: AppColors.greenSoft, fg: AppColors.green),
          ],
        ),
        const SizedBox(height: 16),
        LayoutBuilder(builder: (context, c) {
          final cols = c.maxWidth >= 900 ? 3 : (c.maxWidth >= 600 ? 2 : 1);
          const gap = 14.0;
          final w = (c.maxWidth - gap * (cols - 1)) / cols;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [for (final card in cards) SizedBox(width: w, child: card)],
          );
        }),
        const SizedBox(height: 26),
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: guaranteesCard),
              const SizedBox(width: 14),
              Expanded(child: contactCard),
            ],
          )
        else ...[
          guaranteesCard,
          const SizedBox(height: 14),
          contactCard,
        ],
      ],
    );
  }
}

class _DocCard extends StatelessWidget {
  const _DocCard({required this.number, required this.icon, required this.doc, required this.onRead});

  final String number;
  final IconData icon;
  final PolicyDoc doc;
  final VoidCallback onRead;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(color: AppColors.greenSoft, borderRadius: BorderRadius.circular(14)),
                child: Icon(icon, color: AppColors.green),
              ),
              const Spacer(),
              Text(number, style: AppTheme.numbers(36, color: AppColors.goldSoft)),
            ],
          ),
          const SizedBox(height: 12),
          Text(context.t('lg_doc_n', {'n': number}),
              style: const TextStyle(color: AppColors.goldText, fontWeight: FontWeight.w800, fontSize: 12)),
          Text(doc.title, style: AppTheme.display(19)),
          const SizedBox(height: 8),
          Text(doc.summary,
              maxLines: 5, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.muted, height: 1.7, fontSize: 13.5)),
          const SizedBox(height: 10),
          Text(
            '${context.t('lg_updated')} · ${context.t('lg_n_sections', {'n': doc.sections.length})}',
            style: const TextStyle(color: AppColors.muted, fontSize: 12, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          AppButton(label: context.t('lg_read'), height: 44, onPressed: onRead),
        ],
      ),
    );
  }
}

// =====================================================================
class _DocView extends StatefulWidget {
  const _DocView({required this.docs, required this.index, required this.onOpen});

  final List<PolicyDoc> docs;
  final int index;
  final ValueChanged<int?> onOpen;

  @override
  State<_DocView> createState() => _DocViewState();
}

class _DocViewState extends State<_DocView> {
  List<GlobalKey> _keys = [];

  @override
  Widget build(BuildContext context) {
    final doc = widget.docs[widget.index];
    if (_keys.length != doc.sections.length) {
      _keys = [for (final _ in doc.sections) GlobalKey()];
    }
    final next = (widget.index + 1) % widget.docs.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () => widget.onOpen(null),
            icon: Icon(context.isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded),
            label: Text(context.t('lg_all_docs')),
          ),
        ),
        const SizedBox(height: 6),
        Text(context.t('lg_doc_n', {'n': (widget.index + 1).toString().padLeft(2, '0')}),
            style: const TextStyle(color: AppColors.goldText, fontWeight: FontWeight.w800)),
        Text(doc.title, style: AppTheme.display(30, weight: FontWeight.w900)),
        const SizedBox(height: 10),
        Text(doc.summary, style: const TextStyle(color: AppColors.muted, fontSize: 15, height: 1.8)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Pill(context.t('lg_updated'), icon: Icons.event_outlined, bg: AppColors.white, fg: AppColors.text, border: AppColors.border),
            Pill(context.t('lg_n_sections', {'n': doc.sections.length}),
                icon: Icons.format_list_numbered_rounded, bg: AppColors.white, fg: AppColors.text, border: AppColors.border),
            Pill(context.t('lg_draft'), icon: Icons.edit_note_rounded),
          ],
        ),
        const SizedBox(height: 16),
        DraftBanner(context.t('lg_disclaimer')),
        const SizedBox(height: 16),
        // فهرس المحتويات
        AppCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.t('upol_contents'), style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (var i = 0; i < doc.sections.length; i++)
                    ActionChip(
                      label: Text(doc.sections[i].title, style: const TextStyle(fontSize: 12.5)),
                      backgroundColor: AppColors.creamCard,
                      side: const BorderSide(color: AppColors.border),
                      onPressed: () {
                        final ctx = _keys[i].currentContext;
                        if (ctx != null) {
                          Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 400), curve: Curves.easeOutCubic);
                        }
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < doc.sections.length; i++)
          PolicySectionView(key: _keys[i], section: doc.sections[i], accent: AppColors.green),
        const SizedBox(height: 10),
        AppCard(
          color: AppColors.greenDark,
          borderColor: AppColors.greenDark,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.t('lg_next_doc'), style: const TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w700)),
                    Text(widget.docs[next].title, style: AppTheme.display(18, color: AppColors.white)),
                  ],
                ),
              ),
              AppButton(
                label: context.t('lg_read'),
                style: BtnStyle.gold,
                expand: false,
                height: 44,
                onPressed: () => widget.onOpen(next),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
