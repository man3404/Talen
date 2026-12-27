import 'package:flutter/material.dart';

import '../app.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/fifa_content.dart';
import '../data/models.dart';
import '../data/safety_models.dart';
import 'common.dart';
import 'verify_widgets.dart' show stampText;

/// يعزل رمزاً أو تاريخاً أو اسماً لاتينياً حتى لا ينقلب ترتيبه داخل النص العربي
String iso(String text) => '\u2068$text\u2069';

/// تاريخ ووقت بتوقيت الجهاز
String whenText(String at) => '\u2066${stampText(DateTime.tryParse(at)?.toLocal().toIso8601String() ?? '')}\u2069';

/// "منذ 5 د" ثم التاريخ بعد أسبوع
String agoText(BuildContext context, String at) {
  final d = DateTime.tryParse(at);
  if (d == null) return '';
  final diff = DateTime.now().difference(d);
  if (diff.inMinutes < 1) return context.t('ago_now');
  if (diff.inHours < 1) return context.t('ago_m', {'n': diff.inMinutes});
  if (diff.inDays < 1) return context.t('ago_h', {'n': diff.inHours});
  if (diff.inDays < 7) return context.t('ago_d', {'n': diff.inDays});
  return dayText(at);
}

/// ISO 8601 → 2026-12-27
String dayText(String at) {
  final d = DateTime.tryParse(at)?.toLocal();
  if (d == null) return '—';
  return '\u2066${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}\u2069';
}

void showSnack(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

/// نافذة تأكيد. تعيد true عند الموافقة فقط
Future<bool> confirmDialog(BuildContext context,
    {required String title, required String body, required String action, bool danger = true}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(body, style: const TextStyle(height: 1.6)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(ctx.t('cancel'))),
        FilledButton(
          style: danger ? FilledButton.styleFrom(backgroundColor: AppColors.danger) : null,
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(action),
        ),
      ],
    ),
  );
  return ok == true;
}

/// شرائح اختيار واحدة أو متعددة
class PickChips<T> extends StatelessWidget {
  const PickChips({super.key, required this.items, required this.isSelected, required this.onTap, this.color = AppColors.green});

  final List<(T, String)> items;
  final bool Function(T value) isSelected;
  final ValueChanged<T> onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final it in items)
            ChoiceChip(
              label: Text(it.$2,
                  style: TextStyle(fontWeight: FontWeight.w800, color: isSelected(it.$1) ? AppColors.white : AppColors.text)),
              selected: isSelected(it.$1),
              showCheckmark: false,
              selectedColor: color,
              backgroundColor: AppColors.white,
              shape: StadiumBorder(side: BorderSide(color: isSelected(it.$1) ? color : AppColors.border)),
              onSelected: (_) => onTap(it.$1),
            ),
        ],
      );
}

/// تنبيه أحمر للحالات العاجلة
class DangerBanner extends StatelessWidget {
  const DangerBanner(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.dangerSoft,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF3B8B3)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.emergency_outlined, color: AppColors.danger, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(text,
                  style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w800, fontSize: 13.5, height: 1.6)),
            ),
          ],
        ),
      );
}

/// نص في منتصف بطاقة عند عدم وجود سجلات
class EmptyCard extends StatelessWidget {
  const EmptyCard(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => AppCard(
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 18),
        child: Text(text, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted, height: 1.6)),
      );
}

/// ترويسة داكنة مع تبويبات أفقية
class TabbedPage extends StatelessWidget {
  const TabbedPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.tabs,
    required this.current,
    required this.onTab,
    required this.child,
    this.maxWidth = 760,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  /// (النص، العدد أو 0)
  final List<(String, int)> tabs;
  final int current;
  final ValueChanged<int> onTab;
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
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
                  maxWidth: maxWidth,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 12),
                      DarkHeader(title: title, subtitle: subtitle, logo: LogoBox(size: 42, child: Icon(icon, color: AppColors.green))),
                      const SizedBox(height: 14),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (var i = 0; i < tabs.length; i++) _tab(i),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            ResponsiveCenter(maxWidth: maxWidth, child: child),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _tab(int i) {
    final on = i == current;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: Material(
        color: on ? AppColors.gold : AppColors.white10,
        borderRadius: BorderRadius.circular(99),
        child: InkWell(
          borderRadius: BorderRadius.circular(99),
          onTap: () => onTab(i),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Text(tabs[i].$1,
                    style: TextStyle(color: on ? AppColors.green : AppColors.white, fontWeight: FontWeight.w800, fontSize: 13.5)),
                if (tabs[i].$2 > 0) ...[
                  const SizedBox(width: 8),
                  Pill('${tabs[i].$2}', bg: on ? AppColors.white : AppColors.gold, fg: AppColors.green, fontSize: 11),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =====================================================================
// الإشعارات
// =====================================================================
/// نص التنبيه بعد ترجمة سبب الرفض إن وُجد
String noticeBody(BuildContext context, AppNotice n) {
  final reason = n.args['reason'];
  return context.t(n.bodyKey, {
    for (final e in n.args.entries) e.key: iso(e.value),
    if (reason != null) 'reason': context.t(reason),
  });
}

class NoticeTile extends StatelessWidget {
  const NoticeTile({super.key, required this.notice});

  final AppNotice notice;

  @override
  Widget build(BuildContext context) {
    final n = notice;
    final (IconData icon, Color fg, Color bg) = switch (n.type) {
      NoticeType.searchMatch => (Icons.person_search_outlined, AppColors.goldText, AppColors.goldSoft),
      NoticeType.scoutBlocked => (Icons.block_rounded, AppColors.danger, AppColors.dangerSoft),
      NoticeType.consentWithdrawn => (Icons.visibility_off_outlined, AppColors.danger, AppColors.dangerSoft),
      NoticeType.contactAccepted => (Icons.check_rounded, AppColors.success, AppColors.successSoft),
      _ => switch (n.type.group) {
          NoticeGroup.approvals => (Icons.check_rounded, AppColors.success, AppColors.successSoft),
          NoticeGroup.rejections => (Icons.close_rounded, AppColors.danger, AppColors.dangerSoft),
          NoticeGroup.contact => (Icons.forum_outlined, AppColors.goldText, AppColors.goldSoft),
          NoticeGroup.system => (Icons.shield_outlined, AppColors.green, AppColors.greenSoft),
        },
    };
    final ago = agoText(context, n.at);
    return AppCard(
      padding: const EdgeInsets.all(14),
      borderColor: n.read ? AppColors.border : AppColors.gold,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(radius: 20, backgroundColor: bg, child: Icon(icon, color: fg)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.t(n.titleKey),
                    style: TextStyle(fontWeight: n.read ? FontWeight.w700 : FontWeight.w900, fontSize: 15)),
                Text(noticeBody(context, n), style: const TextStyle(color: AppColors.muted, height: 1.5)),
                if (n.type.isSafety || ago.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (n.type.isSafety)
                          Pill(context.t('nt_safety'), icon: Icons.shield_outlined, bg: AppColors.greenSoft, fg: AppColors.green, fontSize: 11),
                        if (ago.isNotEmpty) Text(ago, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (!n.read)
            Container(
              margin: const EdgeInsets.only(top: 6),
              width: 9,
              height: 9,
              decoration: const BoxDecoration(color: AppColors.gold, shape: BoxShape.circle),
            ),
        ],
      ),
    );
  }
}

/// صندوق الإشعارات: تصفية حسب النوع، وتعليم الكل كمقروء، وقنوات الوصول
class NoticeCenter extends StatefulWidget {
  const NoticeCenter({super.key});

  @override
  State<NoticeCenter> createState() => _NoticeCenterState();
}

class _NoticeCenterState extends State<NoticeCenter> {
  NoticeGroup? _group;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final shown = app.notices.where((n) => _group == null || n.type.group == _group).toList();
    int count(NoticeGroup g) => app.notices.where((n) => n.type.group == g).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (app.safetyReady)
          Row(
            children: [
              Expanded(
                child: Text(context.t('nt_unread', {'n': app.unreadNotices}), style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
              TextButton.icon(
                onPressed: app.unreadNotices == 0 ? null : app.markNoticesRead,
                icon: const Icon(Icons.done_all_rounded, size: 18),
                label: Text(context.t('nt_mark')),
              ),
            ],
          ),
        const SizedBox(height: 8),
        PickChips<NoticeGroup?>(
          items: [
            (null, '${context.t('sf_all')} (${app.notices.length})'),
            for (final g in NoticeGroup.values) (g, '${context.t('nt_${g.name}')} (${count(g)})'),
          ],
          isSelected: (g) => _group == g,
          onTap: (g) => setState(() => _group = g),
        ),
        const SizedBox(height: 14),
        if (shown.isEmpty) EmptyCard(context.t('no_alerts')),
        for (final n in shown) Padding(padding: const EdgeInsets.only(bottom: 10), child: NoticeTile(notice: n)),
        const SizedBox(height: 10),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(context.t('nt_prefs'), style: AppTheme.display(18)),
              const SizedBox(height: 10),
              _channel(Icons.notifications_active_outlined, 'nt_in_app', on: true),
              Text(context.t('nt_in_app_b'), style: const TextStyle(color: AppColors.muted, fontSize: 12.5, height: 1.6)),
              const Divider(height: 24),
              _channel(Icons.mail_outline_rounded, 'nt_email'),
              const Divider(height: 24),
              _channel(Icons.sms_outlined, 'nt_whatsapp'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _channel(IconData icon, String key, {bool on = false}) => Row(
        children: [
          Icon(icon, color: on ? AppColors.green : AppColors.muted, size: 21),
          const SizedBox(width: 10),
          Expanded(child: Text(context.t(key), style: const TextStyle(fontWeight: FontWeight.w800))),
          Pill(context.t(on ? 'nt_on' : 'nt_soon'),
              bg: on ? AppColors.successSoft : const Color(0xFFF3F0E6), fg: on ? AppColors.success : AppColors.muted, fontSize: 11),
        ],
      );
}

/// زر جرس مع عدد غير المقروء
class NoticeBell extends StatelessWidget {
  const NoticeBell({super.key, required this.onPressed, this.color = AppColors.text});

  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final n = app.safetyReady ? app.unreadNotices : 0;
    return IconButton(
      tooltip: context.t('nt_title'),
      onPressed: onPressed,
      icon: Badge(
        isLabelVisible: n > 0,
        backgroundColor: AppColors.danger,
        label: Text('$n'),
        child: Icon(Icons.notifications_none_rounded, color: color),
      ),
    );
  }
}

// =====================================================================
// طلب التواصل: الإقرار بالقواعد مرة، ثم تنبيه المادة 19 للاعب من بلد آخر
// =====================================================================
/// بلد الكشّاف (المغرب في الوضع المحلي)
String scoutCountryKey(BuildContext context) =>
    context.app.cloud == null ? 'c_ma' : (context.app.account?.application?.countryKey ?? 'c_other');

bool isCrossBorder(BuildContext context, Player p) {
  final mine = scoutCountryKey(context);
  return mine == 'c_other' || p.countryKey == 'c_other' || mine != p.countryKey;
}

Future<void> startContact(BuildContext context, Player p) async {
  final app = context.app;
  final nav = Navigator.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final sent = context.t('contact_requested_snack');
  if (app.safetyReady && app.ackDate(fifaPolicy, fifaVersion) == null) {
    final read = await confirmDialog(context,
        title: context.t('sx_ack_t'), body: context.t('sx_ack_b'), action: context.t('sx_read_rules'), danger: false);
    if (read) nav.pushNamed(Routes.fifa);
    return;
  }
  if (isCrossBorder(context, p)) {
    final go = await confirmDialog(context,
        title: context.t('sx_cross_t'), body: context.t('sx_art19'), action: context.t('sx_cross_go'), danger: false);
    if (!go) return;
  }
  if (await app.requestContact(p.id)) messenger.showSnackBar(SnackBar(content: Text(sent)));
}

/// الكشّاف يبلّغ عن فيديو معتمد
Future<void> showVideoReport(BuildContext context, Player player) {
  final app = context.app;
  final videos = [...player.approvedVideos, ...player.approvedPhotos].where((v) => v.id != null).toList();
  PlayerVideo? video = videos.length == 1 ? videos.first : null;
  String? reason;
  var busy = false;
  final details = TextEditingController();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.cream,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheet) => SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.viewInsetsOf(ctx).bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(ctx.t('rv_title'), style: AppTheme.display(20)),
              if (videos.length > 1) ...[
                FieldLabel(ctx.t('rv_pick')),
                PickChips<PlayerVideo>(
                  items: [for (final v in videos) (v, '${ctx.videoTitle(v)} • ${iso(v.isPhoto ? v.code : v.duration)}')],
                  isSelected: (v) => video == v,
                  onTap: (v) => setSheet(() => video = v),
                ),
              ],
              FieldLabel(ctx.t('fs_reason')),
              PickChips<String>(
                items: [for (final k in SafetyLists.videoReasons) (k, ctx.t(k))],
                isSelected: (k) => reason == k,
                onTap: (k) => setSheet(() => reason = k),
              ),
              FieldLabel(ctx.t('fs_details')),
              TextField(controller: details, maxLines: 3, maxLength: 1000),
              const SizedBox(height: 10),
              AppButton(
                label: ctx.t('fs_submit'),
                icon: Icons.flag_outlined,
                onPressed: busy || video == null || reason == null
                    ? null
                    : () async {
                        setSheet(() => busy = true);
                        final nav = Navigator.of(ctx);
                        final messenger = ScaffoldMessenger.of(context);
                        final sent = context.t('rv_sent');
                        final ok = await app.submitReport(SafetyReport(
                          kind: ReportKind.video,
                          videoId: video!.id,
                          playerName: player.firstName,
                          reasonKey: reason!,
                          details: details.text.trim(),
                          createdAt: DateTime.now().toIso8601String(),
                        ));
                        if (ok) {
                          nav.pop();
                          messenger.showSnackBar(SnackBar(content: Text(sent)));
                        } else if (ctx.mounted) {
                          setSheet(() => busy = false);
                        }
                      },
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class ReportStatusPill extends StatelessWidget {
  const ReportStatusPill(this.status, {super.key});

  final ReportStatus status;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = switch (status) {
      ReportStatus.open => (AppColors.dangerSoft, AppColors.danger),
      ReportStatus.reviewing => (AppColors.goldSoft, AppColors.goldText),
      ReportStatus.resolved => (AppColors.successSoft, AppColors.success),
      ReportStatus.dismissed => (const Color(0xFFF3F0E6), AppColors.muted),
    };
    return Pill(context.t('rs_${status.name}'), bg: bg, fg: fg, fontSize: 11.5);
  }
}
