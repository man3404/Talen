import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../data/safety_models.dart';
import '../widgets/common.dart';
import '../widgets/safety_widgets.dart';

/// ولي الأمر: الإبلاغ عن كشّاف، حظره، سحب الموافقة، ومتابعة البلاغات
class FamilySafetyScreen extends StatefulWidget {
  const FamilySafetyScreen({super.key, this.initialTab = 0, this.scoutId});

  /// 0 إبلاغ، 1 حظر، 2 سحب الموافقة، 3 بلاغاتي
  final int initialTab;

  /// كشّاف محدد مسبقاً (عند الفتح من بطاقة الطلب)
  final String? scoutId;

  @override
  State<FamilySafetyScreen> createState() => _FamilySafetyScreenState();
}

class _FamilySafetyScreenState extends State<FamilySafetyScreen> {
  late int _tab = widget.initialTab;
  late String? _scout = widget.scoutId;
  String? _reason;
  Urgency _urgency = Urgency.medium;
  bool _alsoBlock = true;
  bool _busy = false;
  final _details = TextEditingController();
  final _evidence = TextEditingController();

  @override
  void dispose() {
    _details.dispose();
    _evidence.dispose();
    super.dispose();
  }

  Future<void> _run(Future<bool> Function() op) async {
    setState(() => _busy = true);
    await op();
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _submit(ScoutRequest scout) => _run(() async {
        final app = context.app;
        final messenger = ScaffoldMessenger.of(context);
        final sent = context.t('fs_sent');
        final ok = await app.submitReport(SafetyReport(
          kind: ReportKind.scout,
          scoutId: scout.scoutId,
          scoutName: scout.name,
          reasonKey: _reason!,
          details: _details.text.trim(),
          evidence: _evidence.text.trim(),
          urgency: _urgency,
          createdAt: DateTime.now().toIso8601String(),
        ));
        if (!ok) return false;
        if (_alsoBlock && !app.isBlocked(scout.scoutId)) await app.blockScout(scout);
        messenger.showSnackBar(SnackBar(content: Text(sent)));
        if (mounted) {
          setState(() {
            _tab = 3;
            _reason = null;
            _details.clear();
            _evidence.clear();
          });
        }
        return true;
      });

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return TabbedPage(
      title: context.t('fs_title'),
      subtitle: context.t('sf_center'),
      icon: Icons.shield_outlined,
      current: _tab,
      onTab: (i) => setState(() => _tab = i),
      tabs: [
        (context.t('fs_report'), 0),
        (context.t('fs_block'), app.safety.blocks.length),
        (context.t('fs_withdraw'), 0),
        (context.t('fs_mine'), app.openReports.length),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DangerBanner(context.t('sf_danger')),
          const SizedBox(height: 16),
          if (!app.safetyReady)
            EmptyCard(context.t('sf_not_ready'))
          else
            ...switch (_tab) {
              0 => _reportTab(),
              1 => _blockTab(),
              2 => _withdrawTab(),
              _ => _mineTab(),
            },
        ],
      ),
    );
  }

  String _scoutLine(ScoutRequest r) =>
      [context.t(r.typeKey), if (r.orgName.isNotEmpty) r.orgName, context.t(r.countryKey)].join(' • ');

  // ---------------- الإبلاغ ----------------
  List<Widget> _reportTab() {
    final app = context.app;
    final scouts = app.knownScouts;
    if (scouts.isEmpty) return [EmptyCard(context.t('fs_no_scouts'))];
    final scout = scouts.where((r) => r.scoutId == _scout).firstOrNull;
    return [
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.t('fs_pick'), style: AppTheme.display(18)),
            const SizedBox(height: 12),
            for (final r in scouts)
              ChoiceTile(
                title: r.name,
                subtitle: [_scoutLine(r), if (app.isBlocked(r.scoutId)) context.t('fs_blocked')].join(' • '),
                selected: _scout == r.scoutId,
                onTap: () => setState(() => _scout = r.scoutId),
              ),
            FieldLabel(context.t('fs_reason'), required: true),
            PickChips<String>(
              items: [for (final k in SafetyLists.scoutReportReasons) (k, context.t(k))],
              isSelected: (k) => _reason == k,
              onTap: (k) => setState(() => _reason = k),
            ),
            FieldLabel(context.t('fs_details')),
            TextField(
              controller: _details,
              maxLines: 4,
              maxLength: 2000,
              decoration: InputDecoration(hintText: context.t('fs_details_hint'), hintMaxLines: 3),
            ),
            FieldLabel(context.t('fs_evidence')),
            TextField(
              controller: _evidence,
              maxLines: 2,
              maxLength: 1000,
              decoration: InputDecoration(hintText: context.t('fs_evidence_hint'), hintMaxLines: 3),
            ),
            FieldLabel(context.t('fs_urgency')),
            PickChips<Urgency>(
              items: [for (final u in Urgency.values) (u, context.t('ug_${u.name}'))],
              isSelected: (u) => _urgency == u,
              onTap: (u) => setState(() => _urgency = u),
              color: _urgency.index >= Urgency.high.index ? AppColors.danger : AppColors.green,
            ),
            const SizedBox(height: 16),
            if (scout == null || !app.isBlocked(scout.scoutId))
              CheckTile(value: _alsoBlock, onChanged: (v) => setState(() => _alsoBlock = v), label: context.t('fs_also_block')),
            AppButton(
              label: context.t('fs_submit'),
              icon: Icons.flag_outlined,
              style: BtnStyle.danger,
              onPressed: scout == null || _reason == null || _busy ? null : () => _submit(scout),
            ),
          ],
        ),
      ),
    ];
  }

  // ---------------- الحظر ----------------
  List<Widget> _blockTab() {
    final app = context.app;
    final open = app.knownScouts.where((r) => !app.isBlocked(r.scoutId)).toList();

    Widget row(String name, String sub, Widget action) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AppCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                InitialAvatar(letter: name.isEmpty ? '?' : name.characters.first.toUpperCase(), size: 42),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                      Text(sub, style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                action,
              ],
            ),
          ),
        );

    return [
      DemoNotice(context.t('fs_block_note'), icon: Icons.info_outline_rounded),
      const SizedBox(height: 14),
      if (open.isEmpty && app.safety.blocks.isEmpty) EmptyCard(context.t('fs_no_scouts')),
      for (final r in open)
        row(
          r.name,
          _scoutLine(r),
          AppButton(
            label: context.t('fs_do_block'),
            style: BtnStyle.danger,
            expand: false,
            height: 42,
            onPressed: _busy
                ? null
                : () async {
                    final ok = await confirmDialog(context,
                        title: context.t('fs_block_q', {'name': r.name}),
                        body: context.t('fs_block_note'),
                        action: context.t('fs_do_block'));
                    if (ok) await _run(() => app.blockScout(r));
                  },
          ),
        ),
      for (final b in app.safety.blocks)
        row(
          b.name,
          '${context.t('fs_blocked')} • ${dayText(b.at)}',
          AppButton(
            label: context.t('fs_unblock'),
            style: BtnStyle.outline,
            expand: false,
            height: 42,
            onPressed: _busy ? null : () => _run(() => app.unblockScout(b.scoutId)),
          ),
        ),
    ];
  }

  // ---------------- سحب الموافقة ----------------
  List<Widget> _withdrawTab() {
    final app = context.app;
    return [
      DemoNotice(context.t('fs_wd_note'), icon: Icons.info_outline_rounded),
      const SizedBox(height: 14),
      if (app.children.isEmpty) EmptyCard(context.t('no_children')),
      for (final p in app.children)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    InitialAvatar(letter: p.initial, size: 46),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.firstName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                          Text(context.years(p.age), style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                        ],
                      ),
                    ),
                    p.withdrawn
                        ? Pill(context.t('fs_wd_off'), icon: Icons.visibility_off_outlined, bg: AppColors.dangerSoft, fg: AppColors.danger, fontSize: 11.5)
                        : Pill(context.t('fs_wd_on'), icon: Icons.check_rounded, bg: AppColors.successSoft, fg: AppColors.success, fontSize: 11.5),
                  ],
                ),
                const SizedBox(height: 14),
                AppButton(
                  label: context.t(p.withdrawn ? 'fs_restore' : 'fs_withdraw'),
                  style: p.withdrawn ? BtnStyle.outline : BtnStyle.danger,
                  height: 46,
                  onPressed: _busy
                      ? null
                      : () async {
                          if (!p.withdrawn) {
                            final ok = await confirmDialog(context,
                                title: context.t('fs_wd_q', {'name': p.firstName}),
                                body: context.t('fs_wd_note'),
                                action: context.t('fs_withdraw'));
                            if (!ok) return;
                          }
                          await _run(() => app.setWithdrawn(p, !p.withdrawn));
                        },
                ),
              ],
            ),
          ),
        ),
    ];
  }

  // ---------------- بلاغاتي ----------------
  List<Widget> _mineTab() {
    final reports = context.app.safety.reports;
    return [
      if (reports.isEmpty) EmptyCard(context.t('fs_no_reports')),
      for (final r in reports)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AppCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text('${iso(r.code)} · ${iso(r.scoutName)}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                    ),
                    ReportStatusPill(r.status),
                  ],
                ),
                const SizedBox(height: 4),
                Text('${context.t(r.reasonKey)} • ${dayText(r.createdAt)}', style: const TextStyle(color: AppColors.muted)),
                if (r.details.isNotEmpty)
                  Padding(padding: const EdgeInsets.only(top: 6), child: Text(r.details, style: const TextStyle(height: 1.6))),
              ],
            ),
          ),
        ),
    ];
  }
}
