import 'dart:async';

import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../widgets/common.dart';
import '../widgets/verify_widgets.dart';

/// الإدارة: قائمة طلبات تحقق أولياء الأمور + سجل التدقيق
class AdminVerificationScreen extends StatefulWidget {
  const AdminVerificationScreen({super.key});

  @override
  State<AdminVerificationScreen> createState() => _AdminVerificationScreenState();
}

class _AdminVerificationScreenState extends State<AdminVerificationScreen> {
  bool _audit = false;
  AppStatus? _filter;
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _reset() async {
    final app = context.app;
    final messenger = ScaffoldMessenger.of(context);
    final done = context.t('reset_done');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.t('reset_demo')),
        content: Text(ctx.t('reset_confirm')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(ctx.t('cancel'))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(ctx.t('reset')),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await app.resetDemo();
    messenger.showSnackBar(SnackBar(content: Text(done)));
  }

  void _open(String id) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _RequestDetailPage(requestId: id)));

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1024;
    final content = Padding(
      padding: EdgeInsets.all(wide ? 24 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoNotice(context.t('av_demo_warn'), icon: Icons.warning_amber_rounded),
          const SizedBox(height: 16),
          Text(context.t(_audit ? 'av_audit' : 'av_h1'), style: AppTheme.display(26, weight: FontWeight.w900)),
          const SizedBox(height: 14),
          if (_audit) const _AuditList() else ..._queue(),
          const SizedBox(height: 24),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 264,
                  color: AppColors.greenDeep,
                  child: SafeArea(
                    child: LayoutBuilder(
                      builder: (context, box) => SingleChildScrollView(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minHeight: box.maxHeight),
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    _brand(),
                                    const SizedBox(height: 20),
                                    _navItem(false),
                                    const SizedBox(height: 8),
                                    _navItem(true),
                                    const SizedBox(height: 24),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    const FittedBox(fit: BoxFit.scaleDown, child: LangSwitcher(showIcon: false)),
                                    const SizedBox(height: 12),
                                    _reviewer(),
                                    const SizedBox(height: 12),
                                    _resetButton(),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(child: SafeArea(child: SingleChildScrollView(child: content))),
              ],
            )
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    color: AppColors.greenDeep,
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _brand(),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(child: _navItem(false)),
                                const SizedBox(width: 8),
                                Expanded(child: _navItem(true)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            const Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: FittedBox(fit: BoxFit.scaleDown, child: LangSwitcher(showIcon: false)),
                            ),
                            const SizedBox(height: 12),
                            _resetButton(),
                          ],
                        ),
                      ),
                    ),
                  ),
                  content,
                ],
              ),
            ),
    );
  }

  // ---------------- الشريط الجانبي ----------------
  Widget _brand() => Row(
        children: [
          if (Navigator.of(context).canPop())
            IconButton(
              tooltip: context.t('back'),
              onPressed: () => Navigator.of(context).maybePop(),
              icon: Icon(context.isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded, color: AppColors.white),
            ),
          const LogoBox(size: 40, child: Icon(Icons.verified_user_outlined, color: AppColors.green)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.t('av_title'),
                    style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w800, fontSize: 13.5, height: 1.4)),
                const Text('ADMIN · 11–16',
                    textDirection: TextDirection.ltr, style: TextStyle(color: AppColors.goldLight, fontSize: 11)),
              ],
            ),
          ),
        ],
      );

  Widget _navItem(bool audit) {
    final app = context.app;
    final selected = _audit == audit;
    final fg = selected ? AppColors.green : AppColors.white;
    return Material(
      color: selected ? AppColors.white : AppColors.white10,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => setState(() => _audit = audit),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(
            children: [
              Icon(audit ? Icons.history_rounded : Icons.fact_check_outlined, size: 19, color: fg),
              const SizedBox(width: 8),
              Expanded(
                child: Text(context.t(audit ? 'av_audit' : 'av_queue'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: fg, fontWeight: FontWeight.w800, fontSize: 13.5)),
              ),
              Pill('${audit ? app.verifyAudits.length : app.pendingVerifications.length}', fontSize: 11),
            ],
          ),
        ),
      ),
    );
  }

  Widget _reviewer() => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: AppColors.white10, borderRadius: BorderRadius.circular(14)),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.greenMid,
              child: Icon(Icons.person_outline_rounded, color: AppColors.white, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.t('av_reviewer'), style: const TextStyle(color: AppColors.white70, fontSize: 11.5)),
                  Text(context.app.account?.shortName ?? context.t('av_reviewer_name'),
                      style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w800, fontSize: 13.5)),
                  Text(context.t('av_on_duty'), style: const TextStyle(color: AppColors.goldLight, fontSize: 11.5)),
                ],
              ),
            ),
          ],
        ),
      );

  /// للوضع المحلي التجريبي فقط
  Widget _resetButton() => context.app.cloud != null
      ? const SizedBox.shrink()
      : AppButton(
        label: context.t('reset_demo'),
        style: BtnStyle.outlineLight,
        icon: Icons.restart_alt_rounded,
        height: 42,
        onPressed: _reset,
      );

  // ---------------- قائمة الطلبات ----------------
  List<Widget> _queue() {
    final all = context.app.verifications;
    final query = _search.text.trim().toLowerCase();
    final shown = all.where((v) {
      if (_filter != null && v.status != _filter) return false;
      if (query.isEmpty) return true;
      return [v.id, v.guardianName, v.childName, v.cityKey, v.countryKey]
          .any((k) => context.t(k).toLowerCase().contains(query));
    }).toList();

    int count(AppStatus s) => all.where((v) => v.status == s).length;
    const filters = <(AppStatus?, String)>[
      (null, 'av_all'),
      (AppStatus.pending, 'av_pending'),
      (AppStatus.approved, 'av_approved'),
      (AppStatus.rejected, 'av_rejected'),
    ];

    final chips = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final f in filters)
          ChoiceChip(
            label: Text('${context.t(f.$2)}  ${f.$1 == null ? all.length : count(f.$1!)}',
                style: TextStyle(fontWeight: FontWeight.w800, color: _filter == f.$1 ? AppColors.white : AppColors.text)),
            selected: _filter == f.$1,
            showCheckmark: false,
            selectedColor: AppColors.green,
            backgroundColor: AppColors.white,
            shape: StadiumBorder(side: BorderSide(color: _filter == f.$1 ? AppColors.green : AppColors.border)),
            onSelected: (_) => setState(() => _filter = f.$1),
          ),
      ],
    );

    final search = TextField(
      controller: _search,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(hintText: context.t('av_search'), prefixIcon: const Icon(Icons.search_rounded)),
    );

    return [
      const _Stats(),
      const SizedBox(height: 16),
      LayoutBuilder(
        builder: (context, box) => box.maxWidth >= 760
            ? Row(children: [Expanded(child: chips), const SizedBox(width: 16), SizedBox(width: 290, child: search)])
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [chips, const SizedBox(height: 12), search],
              ),
      ),
      const SizedBox(height: 14),
      LayoutBuilder(
        builder: (context, box) {
          final table = box.maxWidth >= 760;
          return AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (table) const _TableHead(),
                if (shown.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(28),
                    child: Text(context.t('av_empty'),
                        textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted)),
                  ),
                for (var i = 0; i < shown.length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  _RequestRow(request: shown[i], table: table, onTap: () => _open(shown[i].id)),
                ],
              ],
            ),
          );
        },
      ),
    ];
  }
}

class _Stats extends StatelessWidget {
  const _Stats();

  @override
  Widget build(BuildContext context) {
    final all = context.app.verifications;
    final now = DateTime.now();
    bool today(GuardianVerification v) {
      final d = DateTime.tryParse(v.reviewedAt);
      return d != null && d.year == now.year && d.month == now.month && d.day == now.day;
    }

    int todayWith(AppStatus s) => all.where((v) => v.status == s && today(v)).length;
    final reviewed = all.where((v) => v.status != AppStatus.pending && v.reviewSeconds > 0).toList();
    final avg = reviewed.isEmpty ? null : reviewed.fold<int>(0, (sum, v) => sum + v.reviewSeconds) ~/ reviewed.length;

    final items = [
      (Icons.schedule_rounded, AppColors.gold, 'av_waiting', '${context.app.pendingVerifications.length}'),
      (Icons.check_circle_outline_rounded, AppColors.success, 'av_ok_today', '${todayWith(AppStatus.approved)}'),
      (Icons.cancel_outlined, AppColors.danger, 'av_bad_today', '${todayWith(AppStatus.rejected)}'),
      (
        Icons.videocam_outlined,
        AppColors.green,
        'av_avg',
        avg == null ? '—' : context.t('av_min_sec', {'m': avg ~/ 60, 's': avg % 60}),
      ),
    ];

    return LayoutBuilder(
      builder: (context, box) {
        const gap = 12.0;
        final columns = box.maxWidth >= 760 ? 4 : 2;
        // تقريب للأسفل حتى لا يلتف آخر عمود بسبب كسور البكسل
        final width = ((box.maxWidth - gap * (columns - 1)) / columns).floorToDouble();
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final it in items)
              SizedBox(
                width: width,
                child: AppCard(
                  radius: 18,
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(it.$1, size: 17, color: it.$2),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(context.t(it.$3),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: AppColors.muted, fontSize: 12, fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      FittedBox(fit: BoxFit.scaleDown, child: Text(it.$4, style: AppTheme.display(24, weight: FontWeight.w900))),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// أعمدة الجدول: يستخدمها رأس الجدول وصفوفه حتى تبقى متحاذية
class _Columns extends StatelessWidget {
  const _Columns(this.cells);

  final List<Widget> cells;
  static const _flex = [15, 13, 12, 11, 11];

  @override
  Widget build(BuildContext context) => Row(
        children: [
          for (var i = 0; i < cells.length; i++)
            Expanded(
              flex: _flex[i],
              child: Padding(padding: const EdgeInsetsDirectional.only(end: 10), child: cells[i]),
            ),
        ],
      );
}

class _TableHead extends StatelessWidget {
  const _TableHead();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        decoration: const BoxDecoration(
          color: AppColors.greenSoft,
          borderRadius: BorderRadius.vertical(top: Radius.circular(21)),
        ),
        child: _Columns([
          for (final k in const ['av_col_guardian', 'av_col_child', 'av_col_place', 'av_col_sent', 'status'])
            Text(context.t(k), style: const TextStyle(color: AppColors.muted, fontSize: 12, fontWeight: FontWeight.w800)),
        ]),
      );
}

class _RequestRow extends StatelessWidget {
  const _RequestRow({required this.request, required this.table, required this.onTap});

  final GuardianVerification request;
  final bool table;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final v = request;
    const muted = TextStyle(color: AppColors.muted, fontSize: 13);

    final guardian = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.t(v.guardianName), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        Text('${context.t(v.relationKey)} · ${v.id}', style: muted),
        if (v.mismatch)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Pill(context.t('av_mismatch'),
                icon: Icons.warning_amber_rounded, bg: AppColors.dangerSoft, fg: AppColors.danger, fontSize: 11),
          ),
      ],
    );
    final child = Text.rich(
      TextSpan(
        text: context.t(v.childName),
        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
        children: [
          TextSpan(
            text: ' · ${context.years(v.childAge)} · ${context.t(v.positionKey)}',
            style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
    final place = Text('${context.t(v.cityKey)}, ${context.t(v.countryKey)}', style: muted);
    final date = Text(stampText(v.createdAt), textDirection: TextDirection.ltr, style: muted);
    final status = Align(alignment: AlignmentDirectional.centerStart, child: VerifyStatusPill(v.status));

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: table
            ? _Columns([
                guardian,
                child,
                place,
                Align(alignment: AlignmentDirectional.centerStart, child: date),
                status,
              ])
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  guardian,
                  const SizedBox(height: 8),
                  child,
                  const SizedBox(height: 4),
                  place,
                  const SizedBox(height: 4),
                  date,
                  const SizedBox(height: 8),
                  status,
                ],
              ),
      ),
    );
  }
}

class _AuditList extends StatelessWidget {
  const _AuditList();

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (app.verifyAudits.isEmpty)
            Padding(
              padding: const EdgeInsets.all(28),
              child: Text(context.t('av_audit_empty'),
                  textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted)),
            ),
          for (var i = 0; i < app.verifyAudits.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            _entry(context, app.verifyAudits[i]),
          ],
        ],
      ),
    );
  }

  Widget _entry(BuildContext context, VerifyAudit a) {
    final request = context.app.verificationById(a.requestId);
    final name = context.t(request?.guardianName ?? 'av_deleted_request');
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(a.approved ? Icons.check_circle_outline_rounded : Icons.cancel_outlined,
              color: a.approved ? AppColors.success : AppColors.danger),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${context.t(a.approved ? 'av_approved' : 'av_rejected')} · ${a.requestId}',
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                Text(name, style: const TextStyle(color: AppColors.muted)),
                if (a.reasonKey.isNotEmpty)
                  Text('${context.t('av_reason_q')}: ${context.t(a.reasonKey)}',
                      style: const TextStyle(color: AppColors.danger, fontSize: 13)),
                Text('${context.t('av_reviewer_name')} · \u2066${stampText(a.at)}\u2069',
                    style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================================
/// تفاصيل الطلب والقرار
class _RequestDetailPage extends StatefulWidget {
  const _RequestDetailPage({required this.requestId});

  final String requestId;

  @override
  State<_RequestDetailPage> createState() => _RequestDetailPageState();
}

class _RequestDetailPageState extends State<_RequestDetailPage> {
  static const _checkKeys = ['av_ck_name', 'av_ck_face', 'av_ck_read', 'av_ck_alone'];

  final _opened = Stopwatch()..start();
  final _checks = <String>{};
  final _note = TextEditingController();
  String? _reason;
  bool _rejecting = false;
  bool _reveal = false;

  Timer? _timer;
  int _position = 0;

  @override
  void dispose() {
    _timer?.cancel();
    _note.dispose();
    super.dispose();
  }

  void _togglePlay(int total) {
    if (_timer != null) {
      _timer!.cancel();
      setState(() => _timer = null);
      return;
    }
    setState(() {
      if (_position >= total) _position = 0;
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        setState(() {
          _position++;
          if (_position >= total) {
            t.cancel();
            _timer = null;
          }
        });
      });
    });
  }

  Future<void> _decide(GuardianVerification v, {required bool approve}) async {
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    final message = context.t(approve ? 'av_done_ok' : 'av_done_bad', {'id': v.id});
    final seconds = _opened.elapsed.inSeconds;
    await context.app.reviewVerification(
      v,
      approve: approve,
      reasonKey: _reason ?? '',
      note: _note.text,
      seconds: seconds < 1 ? 1 : seconds,
    );
    messenger.showSnackBar(SnackBar(content: Text(message)));
    if (mounted) nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final v = context.app.verificationById(widget.requestId);
    if (v == null) {
      return Scaffold(appBar: AppBar(), body: Center(child: Text(context.t('av_deleted_request'))));
    }
    final wide = MediaQuery.sizeOf(context).width >= 1024;
    final left = [_video(v), const SizedBox(height: 16), _document(v)];
    final right = [
      _compare(v),
      const SizedBox(height: 16),
      if (v.status == AppStatus.pending) _decision(v) else _result(v),
    ];

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(title: Text('${context.t('av_request')} ${v.id}')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveCenter(
            maxWidth: wide ? 1180 : 720,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 18),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(context.t(v.guardianName), style: AppTheme.display(24, weight: FontWeight.w900)),
                    VerifyStatusPill(v.status),
                    if (v.mismatch)
                      Pill(context.t('av_mismatch'),
                          icon: Icons.warning_amber_rounded, bg: AppColors.dangerSoft, fg: AppColors.danger),
                  ],
                ),
                const SizedBox(height: 16),
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                          flex: 27, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: left)),
                      const SizedBox(width: 18),
                      Expanded(
                          flex: 20, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: right)),
                    ],
                  )
                else ...[
                  ...left,
                  const SizedBox(height: 16),
                  ...right,
                ],
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _title(IconData icon, String key) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            Icon(icon, color: AppColors.green, size: 21),
            const SizedBox(width: 8),
            Expanded(child: Text(context.t(key), style: AppTheme.display(18))),
          ],
        ),
      );

  Widget _video(GuardianVerification v) {
    final total = v.videoSeconds < 1 ? 1 : v.videoSeconds;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _title(Icons.videocam_outlined, 'av_video'),
          GuardianVideoFrame(
            overlay: [
              Center(
                child: IconButton.filled(
                  style: IconButton.styleFrom(backgroundColor: AppColors.gold, foregroundColor: AppColors.green),
                  iconSize: 36,
                  onPressed: () => _togglePlay(total),
                  icon: Icon(_timer == null ? Icons.play_arrow_rounded : Icons.pause_rounded),
                ),
              ),
              PositionedDirectional(
                start: 12,
                bottom: 12,
                child: Pill('\u2066${clockText(_position)} / ${clockText(total)}\u2069',
                    bg: AppColors.white, fg: AppColors.text),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: (_position / total).clamp(0.0, 1.0),
              minHeight: 6,
              color: AppColors.gold,
              backgroundColor: AppColors.border,
            ),
          ),
          const SizedBox(height: 6),
          Text(context.t('av_video_sim'), style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
          const SizedBox(height: 14),
          Text(context.t('av_statement'), style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.creamCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              guardianStatement(context,
                  guardian: v.guardianName, relationKey: v.relationKey, child: v.childName, age: v.childAge),
              style: const TextStyle(height: 1.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _document(GuardianVerification v) => AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _title(Icons.badge_outlined, 'av_doc'),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.greenSoft,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 64,
                    height: 80,
                    decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(10)),
                    child: Icon(_reveal ? Icons.person_rounded : Icons.visibility_off_outlined, color: AppColors.muted, size: 32),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.t(v.docType), style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
                        Text(_reveal ? context.t(v.nameOnDoc) : '••••••••',
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            AppButton(
              label: context.t(_reveal ? 'av_doc_hide' : 'av_doc_reveal'),
              style: BtnStyle.light,
              icon: _reveal ? Icons.visibility_off_outlined : Icons.visibility_outlined,
              height: 44,
              onPressed: () => setState(() => _reveal = !_reveal),
            ),
          ],
        ),
      );

  Widget _compare(GuardianVerification v) {
    final needsProof = !Lists.isParentRelation(v.relationKey);
    final nameColor = v.mismatch ? AppColors.danger : AppColors.success;
    final rows = <(String, String, Color?)>[
      ('av_form_name', context.t(v.guardianName), nameColor),
      ('av_doc_name', context.t(v.nameOnDoc), nameColor),
      ('relation', context.t(v.relationKey), null),
      (
        'av_proof',
        context.t(needsProof ? (v.hasProof ? 'av_proof_yes' : 'av_proof_no') : 'av_proof_na'),
        needsProof ? (v.hasProof ? AppColors.success : AppColors.danger) : null,
      ),
      ('av_col_child', '${context.t(v.childName)} · ${context.years(v.childAge)}', null),
      ('position', context.t(v.positionKey), null),
      ('av_col_place', '${context.t(v.cityKey)}, ${context.t(v.countryKey)}', null),
      ('email', v.email.isEmpty ? '—' : '\u2066${v.email}\u2069', null),
      ('phone', v.phone.isEmpty ? '—' : '\u2066${v.phone}\u2069', null),
      ('av_col_sent', '\u2066${stampText(v.createdAt)}\u2069', null),
    ];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _title(Icons.compare_arrows_rounded, 'av_compare'),
          for (final r in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 2, child: Text(context.t(r.$1), style: const TextStyle(color: AppColors.muted, fontSize: 13))),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 3,
                    child: Text(r.$2, style: TextStyle(fontWeight: FontWeight.w800, color: r.$3 ?? AppColors.text)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _decision(GuardianVerification v) {
    final ready = _checks.length == _checkKeys.length;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!_rejecting) ...[
            _title(Icons.fact_check_outlined, 'av_check_t'),
            for (final k in _checkKeys)
              CheckTile(
                value: _checks.contains(k),
                label: context.t(k),
                onChanged: (on) => setState(() => on ? _checks.add(k) : _checks.remove(k)),
              ),
          ] else ...[
            _title(Icons.report_outlined, 'av_reason_q'),
            Text(context.t('av_reason_sub'), style: const TextStyle(color: AppColors.muted, fontSize: 13)),
            const SizedBox(height: 10),
            for (final r in Lists.rejectReasons)
              ChoiceTile(title: context.t(r), selected: _reason == r, onTap: () => setState(() => _reason = r)),
          ],
          FieldLabel(context.t('av_note')),
          TextField(controller: _note, minLines: 2, maxLines: 4),
          const SizedBox(height: 14),
          if (!_rejecting) ...[
            AppButton(
              label: context.t('av_approve'),
              icon: Icons.check_rounded,
              onPressed: ready ? () => _decide(v, approve: true) : null,
            ),
            if (!ready)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(context.t('av_need_checks'),
                    textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
              ),
            const SizedBox(height: 10),
            AppButton(
              label: context.t('av_reject'),
              style: BtnStyle.light,
              icon: Icons.close_rounded,
              onPressed: () => setState(() => _rejecting = true),
            ),
          ] else ...[
            AppButton(
              label: context.t('av_reject'),
              style: BtnStyle.danger,
              icon: Icons.close_rounded,
              onPressed: _reason == null ? null : () => _decide(v, approve: false),
            ),
            const SizedBox(height: 10),
            AppButton(
              label: context.t('cancel'),
              style: BtnStyle.light,
              onPressed: () => setState(() {
                _rejecting = false;
                _reason = null;
              }),
            ),
          ],
        ],
      ),
    );
  }

  Widget _result(GuardianVerification v) => AppCard(
        color: v.status == AppStatus.approved ? AppColors.successSoft : AppColors.dangerSoft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            VerifyStatusPill(v.status),
            const SizedBox(height: 10),
            Text('${context.t('av_reviewed_at')}: \u2066${stampText(v.reviewedAt)}\u2069'),
            if (v.reasonKey.isNotEmpty)
              Text('${context.t('av_reason_q')}: ${context.t(v.reasonKey)}', style: const TextStyle(fontWeight: FontWeight.w800)),
            if (v.note.isNotEmpty) Text(v.note),
          ],
        ),
      );
}
