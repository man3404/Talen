import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../data/safety_models.dart';
import '../widgets/common.dart';
import '../widgets/photo_box.dart';
import '../widgets/safety_widgets.dart';
import '../widgets/video_box.dart';

/// الإدارة: توثيق الكشافين، مراجعة الفيديو، البلاغات، وسجل القرارات
class AdminSafetyScreen extends StatefulWidget {
  const AdminSafetyScreen({super.key, this.initialTab = 0});

  /// 0 الكشافون، 1 الفيديو، 2 البلاغات، 3 السجل
  final int initialTab;

  @override
  State<AdminSafetyScreen> createState() => _AdminSafetyScreenState();
}

/// (المفتاح، العدد، اللون)
typedef _Stat = (String, int, Color);

class _AdminSafetyScreenState extends State<AdminSafetyScreen> {
  late int _tab = widget.initialTab;

  /// التصفية المختارة في كل تبويب (مفتاح ترجمة، أو null للكل)
  String? _filter;

  void _push(Widget page) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return TabbedPage(
      title: context.t('as_title'),
      subtitle: context.t('as_private'),
      icon: Icons.admin_panel_settings_outlined,
      maxWidth: 1000,
      current: _tab,
      onTab: (i) => setState(() {
        _tab = i;
        _filter = null;
      }),
      tabs: [
        (context.t('as_scouts'), app.pendingApplications.length),
        (context.t('as_videos'), app.pendingVideos.length),
        (context.t('as_reports'), app.openReports.length),
        (context.t('as_log'), 0),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!app.safetyReady) ...[
            DangerBanner(context.t('sf_not_ready')),
            const SizedBox(height: 14),
          ] else if (!app.photosReady) ...[
            DangerBanner(context.t('ph_not_ready')),
            const SizedBox(height: 14),
          ],
          ...switch (_tab) {
            0 => _scouts(),
            1 => _videos(),
            2 => _reports(),
            _ => _log(),
          },
        ],
      ),
    );
  }

  /// أرقام قابلة للضغط تعمل كتصفية
  Widget _stats(List<_Stat> items) => LayoutBuilder(
        builder: (context, box) {
          const gap = 10.0;
          final cols = box.maxWidth >= 640 ? items.length : 2;
          final w = ((box.maxWidth - gap * (cols - 1)) / cols).floorToDouble();
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final it in items)
                SizedBox(
                  width: w,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => setState(() => _filter = _filter == it.$1 ? null : it.$1),
                    child: AppCard(
                      radius: 18,
                      padding: const EdgeInsets.all(14),
                      borderColor: _filter == it.$1 ? AppColors.green : AppColors.border,
                      color: _filter == it.$1 ? AppColors.greenSoft : AppColors.white,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${it.$2}', style: AppTheme.numbers(28, color: it.$3)),
                          const SizedBox(height: 6),
                          Text(context.t(it.$1),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: AppColors.muted, fontSize: 12.5, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      );

  Widget _row({required String title, required String sub, required List<Widget> pills, String? extra, required VoidCallback onTap}) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: AppCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
                      Text(sub, style: const TextStyle(color: AppColors.muted, fontSize: 13, height: 1.5)),
                      if (extra != null) Text(extra, style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
                      const SizedBox(height: 8),
                      Wrap(spacing: 6, runSpacing: 6, children: pills),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(context.isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded, color: AppColors.muted),
              ],
            ),
          ),
        ),
      );

  // ---------------- الكشافون ----------------
  List<Widget> _scouts() {
    final app = context.app;
    final all = app.applications;
    bool test(ScoutApplication a, String? f) => switch (f) {
          'as_pending' => a.status == AppStatus.pending,
          'as_approved' => a.status == AppStatus.approved && !a.expired,
          'as_rejected' => a.status == AppStatus.rejected,
          'as_expiring' => a.expiringSoon || a.expired,
          _ => true,
        };
    int count(String f) => all.where((a) => test(a, f)).length;
    final shown = [
      for (final a in all)
        if (test(a, _filter)) (a, scoutRisk(a, all: all, reports: app.safety.reports)),
    ];
    // المعلّق أولاً، ثم الأعلى خطورة
    shown.sort((x, y) {
      final p = (x.$1.status == AppStatus.pending ? 0 : 1) - (y.$1.status == AppStatus.pending ? 0 : 1);
      return p != 0 ? p : y.$2.level.index - x.$2.level.index;
    });
    return [
      _stats([
        ('as_pending', count('as_pending'), AppColors.goldText),
        ('as_approved', count('as_approved'), AppColors.success),
        ('as_rejected', count('as_rejected'), AppColors.danger),
        ('as_expiring', count('as_expiring'), AppColors.text),
      ]),
      const SizedBox(height: 16),
      if (shown.isEmpty) EmptyCard(context.t('as_empty')),
      for (final (a, risk) in shown)
        _row(
          title: a.fullName,
          sub: '${iso(a.code)} · ${context.t(a.scoutType)}${a.orgName.isEmpty ? '' : ' · ${iso(a.orgName)}'}',
          extra: '${a.city.isEmpty ? '' : '${iso(a.city)}، '}${context.t(a.countryKey)} · ${dayText(a.createdAt)}',
          pills: [_scoutPill(context, a), if (a.status == AppStatus.pending) _RiskPill(risk.level)],
          onTap: () => _push(_ScoutDetail(id: a.id)),
        ),
    ];
  }

  // ---------------- الفيديو ----------------
  List<Widget> _videos() {
    final app = context.app;
    final all = [
      for (final p in app.players)
        for (final v in p.videos) (p, v),
    ];
    bool test((Player, PlayerVideo) x, String? f) => switch (f) {
          'as_pending' => x.$2.status == VideoStatus.pending,
          'as_approved' => x.$2.status == VideoStatus.approved,
          'as_rejected' => x.$2.status == VideoStatus.rejected,
          'as_reported' => app.isReported(x.$2),
          _ => true,
        };
    int count(String f) => all.where((x) => test(x, f)).length;
    int order(PlayerVideo v) => app.isReported(v) ? 0 : (v.status == VideoStatus.pending ? 1 : 2);
    final shown = all.where((x) => test(x, _filter)).toList()
      ..sort((x, y) {
        final o = order(x.$2) - order(y.$2);
        return o != 0 ? o : (y.$2.id ?? 0) - (x.$2.id ?? 0);
      });
    return [
      _stats([
        ('as_pending', count('as_pending'), AppColors.goldText),
        ('as_approved', count('as_approved'), AppColors.success),
        ('as_rejected', count('as_rejected'), AppColors.danger),
        ('as_reported', count('as_reported'), AppColors.danger),
      ]),
      const SizedBox(height: 16),
      if (shown.isEmpty) EmptyCard(context.t('as_empty')),
      for (final (p, v) in shown)
        _row(
          title: '${context.videoTitle(v)} · ${iso(v.isPhoto ? v.code : v.duration)}',
          sub: '${iso(p.firstName)} · ${context.years(p.age)} · ${context.t(p.positionKey)} · ${context.playerCity(p)}',
          pills: [
            mediaStatusPill(context, v),
            if (app.isReported(v))
              Pill(context.t('as_reported'), icon: Icons.flag_outlined, bg: AppColors.dangerSoft, fg: AppColors.danger, fontSize: 11.5),
            if (!p.visible) _consentPill(context, p),
          ],
          onTap: () => _push(_VideoDetail(videoId: v.id)),
        ),
    ];
  }

  // ---------------- البلاغات ----------------
  List<Widget> _reports() {
    final all = context.app.safety.reports;
    bool test(SafetyReport r, String? f) => f == null ? r.isOpen : f == 'rs_${r.status.name}';
    final shown = all.where((r) => test(r, _filter)).toList()
      ..sort((a, b) {
        final u = b.urgency.index - a.urgency.index;
        return u != 0 ? u : b.id - a.id;
      });
    const colors = [AppColors.danger, AppColors.goldText, AppColors.success, AppColors.muted];
    return [
      _stats([
        for (final s in ReportStatus.values) ('rs_${s.name}', all.where((r) => r.status == s).length, colors[s.index]),
      ]),
      const SizedBox(height: 16),
      if (shown.isEmpty) EmptyCard(context.t(_filter == null ? 'as_no_reports' : 'as_empty')),
      for (final r in shown)
        _row(
          title: '${iso(r.code)} · ${context.t(r.reasonKey)}',
          sub: _reportTarget(context, r),
          extra: whenText(r.createdAt),
          pills: [ReportStatusPill(r.status), _UrgencyPill(r.urgency)],
          onTap: () => _push(_ReportDetail(id: r.id)),
        ),
    ];
  }

  // ---------------- السجل ----------------
  List<Widget> _log() {
    final log = context.app.safety.log;
    if (log.isEmpty) return [EmptyCard(context.t('as_empty'))];
    return [
      AppCard(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < log.length; i++) ...[
              if (i > 0) const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(context.t('lg_${log[i].action}'), style: const TextStyle(fontWeight: FontWeight.w800))),
                        Text(whenText(log[i].at),
                            textDirection: TextDirection.ltr, style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
                      ],
                    ),
                    Text(log[i].target,
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
                    if (log[i].reasonKey.isNotEmpty)
                      Text('${context.t('as_reason')}: ${context.t(log[i].reasonKey)}', style: const TextStyle(fontSize: 13)),
                    if (log[i].note.isNotEmpty)
                      Text(log[i].note, style: const TextStyle(color: AppColors.goldText, fontSize: 13, height: 1.5)),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    ];
  }
}

// =====================================================================
// شارات
// =====================================================================
Widget _scoutPill(BuildContext context, ScoutApplication a) {
  if (a.expired) return Pill(context.t('as_expired'), bg: AppColors.dangerSoft, fg: AppColors.danger, fontSize: 11.5);
  if (a.expiringSoon) return Pill(context.t('as_expiring'), bg: AppColors.goldSoft, fg: AppColors.goldText, fontSize: 11.5);
  return switch (a.status) {
    AppStatus.pending => Pill(context.t('as_pending'), bg: AppColors.goldSoft, fg: AppColors.goldText, fontSize: 11.5),
    AppStatus.approved => Pill(context.t('as_approved'), bg: AppColors.successSoft, fg: AppColors.success, fontSize: 11.5),
    AppStatus.rejected => Pill(context.t('as_rejected'), bg: AppColors.dangerSoft, fg: AppColors.danger, fontSize: 11.5),
  };
}

Widget _consentPill(BuildContext context, Player p) {
  final key = p.withdrawn ? 'as_consent_off' : (p.verified ? 'as_consent_ok' : 'as_consent_wait');
  return Pill('${context.t('as_consent')}: ${context.t(key)}',
      bg: p.visible ? AppColors.successSoft : const Color(0xFFF3F0E6),
      fg: p.visible ? AppColors.success : AppColors.muted,
      fontSize: 11.5);
}

String _reportTarget(BuildContext context, SafetyReport r) {
  if (r.kind == ReportKind.scout) return '${context.t('as_on')} ${context.t('role_scout')}: ${iso(r.scoutName)}';
  final video = context.app.videoById(r.videoId);
  return '${context.t('as_on')} ${iso(r.playerName)}${video == null ? '' : ' · ${context.videoTitle(video.$2)}'}';
}

class _RiskPill extends StatelessWidget {
  const _RiskPill(this.level);

  final Risk level;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = switch (level) {
      Risk.low => (AppColors.greenSoft, AppColors.green),
      Risk.medium => (AppColors.goldSoft, AppColors.goldText),
      Risk.high => (AppColors.dangerSoft, AppColors.danger),
    };
    return Pill('${context.t('as_risk')}: ${context.t('rk_${level.name}')}', icon: Icons.outlined_flag_rounded, bg: bg, fg: fg, fontSize: 11.5);
  }
}

class _UrgencyPill extends StatelessWidget {
  const _UrgencyPill(this.urgency);

  final Urgency urgency;

  @override
  Widget build(BuildContext context) {
    final hot = urgency.index >= Urgency.high.index;
    return Pill('${context.t('fs_urgency')}: ${context.t('ug_${urgency.name}')}',
        bg: hot ? AppColors.dangerSoft : const Color(0xFFF3F0E6), fg: hot ? AppColors.danger : AppColors.muted, fontSize: 11.5);
  }
}

// =====================================================================
// صفحة تفاصيل مشتركة: المحتوى ثم القرار
// =====================================================================
class _DetailPage extends StatelessWidget {
  const _DetailPage({required this.title, required this.main, required this.side});

  final String title;
  final List<Widget> main;
  final List<Widget> side;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    Widget column(List<Widget> list) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [for (final w in list) Padding(padding: const EdgeInsets.only(bottom: 14), child: w)],
        );
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveCenter(
            maxWidth: wide ? 1080 : 720,
            padding: const EdgeInsets.all(16),
            child: wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [Expanded(child: column(main)), const SizedBox(width: 16), Expanded(child: column(side))],
                  )
                : column([...main, ...side]),
          ),
        ),
      ),
    );
  }
}

Widget _info(BuildContext context, List<(String, String)> rows) => Column(
      children: [
        for (final r in rows)
          if (r.$2.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 120, child: Text(context.t(r.$1), style: const TextStyle(color: AppColors.muted, fontSize: 13))),
                  Expanded(child: SelectableText(r.$2, style: const TextStyle(fontWeight: FontWeight.w700))),
                ],
              ),
            ),
      ],
    );

/// قائمة فحص + سبب + ملاحظة داخلية + أزرار القرار
class _Decision extends StatefulWidget {
  const _Decision({
    this.checks = const [],
    this.reasons = const [],
    this.approveKey,
    this.onApprove,
    this.rejectKey = 'reject',
    this.onReject,
  });

  /// يجب تأكيدها كلها قبل الاعتماد
  final List<String> checks;
  final List<String> reasons;
  final String? approveKey;
  final Future<bool> Function(String note)? onApprove;
  final String rejectKey;
  final Future<bool> Function(String reason, String note)? onReject;

  @override
  State<_Decision> createState() => _DecisionState();
}

class _DecisionState extends State<_Decision> {
  final _checked = <String>{};
  final _note = TextEditingController();
  String? _reason;
  bool _busy = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _run(Future<bool> Function() op) async {
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final saved = context.t('as_saved');
    setState(() => _busy = true);
    final ok = await op();
    if (ok) messenger.showSnackBar(SnackBar(content: Text(saved)));
    if (!mounted) return;
    if (ok) {
      nav.pop();
    } else {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final approve = widget.onApprove;
    final reject = widget.onReject;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(context.t('as_decision'), style: AppTheme.display(19)),
          const SizedBox(height: 12),
          for (final k in widget.checks)
            CheckTile(
              value: _checked.contains(k),
              onChanged: (v) => setState(() => v ? _checked.add(k) : _checked.remove(k)),
              label: context.t(k),
            ),
          if (approve != null)
            AppButton(
              label: context.t(widget.approveKey!),
              icon: Icons.check_rounded,
              onPressed: _busy || _checked.length < widget.checks.length ? null : () => _run(() => approve(_note.text)),
            ),
          if (reject != null) ...[
            if (approve != null) const Divider(height: 32),
            Text(context.t('as_pick_reason'), style: const TextStyle(color: AppColors.muted, fontSize: 13)),
            const SizedBox(height: 10),
            PickChips<String>(
              items: [for (final k in widget.reasons) (k, context.t(k))],
              isSelected: (k) => _reason == k,
              onTap: (k) => setState(() => _reason = k),
              color: AppColors.danger,
            ),
            const SizedBox(height: 14),
            AppButton(
              label: context.t(widget.rejectKey),
              style: BtnStyle.danger,
              icon: Icons.close_rounded,
              onPressed: _busy || _reason == null ? null : () => _run(() => reject(_reason!, _note.text)),
            ),
          ],
          FieldLabel(context.t('as_note')),
          TextField(controller: _note, maxLines: 2, maxLength: 1000),
        ],
      ),
    );
  }
}

// =====================================================================
class _ScoutDetail extends StatelessWidget {
  const _ScoutDetail({required this.id});

  final int? id;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final a = app.applications.where((x) => x.id == id).firstOrNull;
    if (a == null) return _DetailPage(title: context.t('as_scouts'), main: [EmptyCard(context.t('as_empty'))], side: const []);
    final risk = scoutRisk(a, all: app.applications, reports: app.safety.reports);
    final approved = a.status == AppStatus.approved;
    return _DetailPage(
      title: '${context.t('as_scouts')} · ${iso(a.code)}',
      main: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(a.fullName, style: AppTheme.display(23)),
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 6, children: [_scoutPill(context, a), _RiskPill(risk.level)]),
              if (a.reasonKey.isNotEmpty && a.status == AppStatus.rejected)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text('${context.t('as_reason')}: ${context.t(a.reasonKey)}',
                      style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w800)),
                ),
              _info(context, [
                ('as_type', context.t(a.scoutType)),
                ('as_org', a.orgName),
                ('as_place', [if (a.city.isNotEmpty) a.city, context.t(a.countryKey), if (a.nationality.isNotEmpty) a.nationality].join(' · ')),
                ('as_contact', '\u2066${a.email}\u2069\n\u2066${a.phone}\u2069'),
                ('as_site', a.website),
                ('experience_years', '${a.experience}'),
                ('as_sent', dayText(a.createdAt)),
                if (approved && a.validUntil.isNotEmpty) ('as_valid', dayText(a.validUntil)),
              ]),
            ],
          ),
        ),
        if (risk.reasons.isNotEmpty)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.t('as_risk'), style: AppTheme.display(18)),
                const SizedBox(height: 8),
                for (final k in risk.reasons)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        const Icon(Icons.outlined_flag_rounded, size: 18, color: AppColors.goldText),
                        const SizedBox(width: 8),
                        Expanded(child: Text(context.t(k), style: const TextStyle(fontWeight: FontWeight.w700))),
                      ],
                    ),
                  ),
                Text(context.t('rk_note'), style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
              ],
            ),
          ),
      ],
      side: [
        _Decision(
          checks: const ['ck_identity', 'ck_org', 'ck_search'],
          approveKey: approved ? 'as_renew' : 'approve',
          onApprove: (note) => app.reviewApplication(a, approve: true, note: note),
          reasons: approved ? SafetyLists.scoutSuspendReasons : SafetyLists.scoutRejectReasons,
          rejectKey: approved ? 'as_suspend' : 'reject',
          onReject: a.status == AppStatus.rejected
              ? null
              : (reason, note) => app.reviewApplication(a, approve: false, reasonKey: reason, note: note),
        ),
      ],
    );
  }
}

// =====================================================================
class _VideoDetail extends StatelessWidget {
  const _VideoDetail({required this.videoId});

  final int? videoId;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final found = app.videoById(videoId);
    if (found == null) return _DetailPage(title: context.t('as_videos'), main: [EmptyCard(context.t('as_empty'))], side: const []);
    final (p, v) = found;
    final source = v.source;
    return _DetailPage(
      title: '${context.t('as_videos')} · ${iso(v.code)}',
      main: [
        if (source != null && v.isPhoto)
          GestureDetector(
            onTap: () => showPhotoDialog(context, v),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(height: 380, child: PhotoBox(photo: v, fit: BoxFit.contain)),
            ),
          )
        else if (source != null)
          VideoBox(
            key: ValueKey(source),
            open: () => app.openVideo(source),
            link: app.cloud == null ? null : () => app.cloud!.videoUrl(source),
          )
        else
          EmptyCard(context.t('as_no_file')),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.videoTitle(v), style: AppTheme.display(21)),
              const SizedBox(height: 4),
              Text('${iso(p.firstName)} · ${context.years(p.age)} · ${context.t(p.positionKey)} · ${context.playerCity(p)}',
                  style: const TextStyle(color: AppColors.muted)),
              const SizedBox(height: 10),
              Wrap(spacing: 6, runSpacing: 6, children: [mediaStatusPill(context, v), _consentPill(context, p)]),
              if (v.reasonKey.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text('${context.t('as_reason')}: ${context.t(v.reasonKey)}',
                      style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w800)),
                ),
              if (v.description != null)
                Padding(padding: const EdgeInsets.only(top: 10), child: Text(v.description!, style: const TextStyle(height: 1.6))),
            ],
          ),
        ),
        for (final r in app.safety.reports)
          if (r.isOpen && r.kind == ReportKind.video && r.videoId == v.id)
            DangerBanner('${iso(r.code)} · ${context.t(r.reasonKey)}${r.details.isEmpty ? '' : '\n${r.details}'}'),
      ],
      side: [
        if (!p.visible) DemoNotice(context.t('as_consent_warn'), icon: Icons.warning_amber_rounded),
        _Decision(
          checks: v.status == VideoStatus.approved ? const [] : const ['ck_alone', 'ck_private', 'ck_football'],
          approveKey: v.status == VideoStatus.rejected ? 'as_restore' : 'approve',
          onApprove: v.status == VideoStatus.approved ? null : (note) => app.reviewVideo(p, v, approve: true, note: note),
          reasons: v.isPhoto ? SafetyLists.videoReasons : SafetyLists.videoRejectReasons,
          rejectKey: v.status != VideoStatus.approved ? 'reject' : (v.isPhoto ? 'as_remove_photo' : 'as_remove'),
          onReject: v.status == VideoStatus.rejected
              ? null
              : (reason, note) => app.reviewVideo(p, v, approve: false, reasonKey: reason, note: note),
        ),
      ],
    );
  }
}

// =====================================================================
class _ReportDetail extends StatefulWidget {
  const _ReportDetail({required this.id});

  final int id;

  @override
  State<_ReportDetail> createState() => _ReportDetailState();
}

class _ReportDetailState extends State<_ReportDetail> {
  final _note = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _decide(SafetyReport r, ReportStatus status, {bool enforce = false}) async {
    final app = context.app;
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final saved = context.t('as_saved');
    setState(() => _busy = true);
    final ok = await app.reviewReport(r, status, enforce: enforce, note: _note.text);
    if (ok) messenger.showSnackBar(SnackBar(content: Text(saved)));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok && status != ReportStatus.reviewing) nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final r = app.safety.reports.where((x) => x.id == widget.id).firstOrNull;
    if (r == null) return _DetailPage(title: context.t('as_reports'), main: [EmptyCard(context.t('as_empty'))], side: const []);
    final scout = app.applicationOf(r);
    final video = app.videoById(r.videoId);
    final isScout = r.kind == ReportKind.scout;
    // لا يُعرض الإجراء إلا إذا بقي ما يمكن إيقافه أو إزالته
    final canEnforce = isScout ? scout?.status == AppStatus.approved : video?.$2.status == VideoStatus.approved;
    void open(Widget page) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

    return _DetailPage(
      title: '${context.t('as_reports')} · ${iso(r.code)}',
      main: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.t(r.reasonKey), style: AppTheme.display(21)),
              const SizedBox(height: 4),
              Text(_reportTarget(context, r), style: const TextStyle(color: AppColors.muted)),
              const SizedBox(height: 10),
              Wrap(spacing: 6, runSpacing: 6, children: [ReportStatusPill(r.status), _UrgencyPill(r.urgency)]),
              _info(context, [
                ('as_sent', dayText(r.createdAt)),
                ('fs_details', r.details),
                ('fs_evidence', r.evidence),
              ]),
            ],
          ),
        ),
        if (scout != null)
          AppButton(
            label: '${context.t('as_scouts')}: ${scout.fullName}',
            style: BtnStyle.outline,
            icon: Icons.badge_outlined,
            onPressed: () => open(_ScoutDetail(id: scout.id)),
          )
        else if (video != null)
          AppButton(
            label: '${context.t('as_videos')}: ${context.videoTitle(video.$2)}',
            style: BtnStyle.outline,
            icon: Icons.play_circle_outline_rounded,
            onPressed: () => open(_VideoDetail(videoId: video.$2.id)),
          )
        else
          EmptyCard(context.t('as_target_gone')),
      ],
      side: [
        if (r.isOpen)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(context.t('as_decision'), style: AppTheme.display(19)),
                FieldLabel(context.t('as_note')),
                TextField(controller: _note, maxLines: 3, maxLength: 1000),
                const SizedBox(height: 10),
                if (canEnforce) ...[
                  AppButton(
                    label: context.t(isScout ? 'as_enforce_scout' : 'as_enforce_video'),
                    style: BtnStyle.danger,
                    icon: isScout ? Icons.block_rounded : Icons.delete_outline_rounded,
                    onPressed: _busy ? null : () => _decide(r, ReportStatus.resolved, enforce: true),
                  ),
                  const SizedBox(height: 10),
                ],
                if (r.status == ReportStatus.open) ...[
                  AppButton(
                    label: context.t('as_start'),
                    icon: Icons.search_rounded,
                    onPressed: _busy ? null : () => _decide(r, ReportStatus.reviewing),
                  ),
                  const SizedBox(height: 10),
                ],
                AppButton(
                  label: context.t('as_dismiss'),
                  style: BtnStyle.light,
                  onPressed: _busy ? null : () => _decide(r, ReportStatus.dismissed),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
