import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../widgets/account_widgets.dart';
import '../widgets/common.dart';

/// اسم الكشّاف ونوعه وبلده: من الحساب، أو القيم التجريبية في الوضع المحلي
String _scoutName(BuildContext c) => c.app.cloud == null ? 'Karim' : (c.app.account?.shortName ?? '');
String _scoutType(BuildContext c) => c.t(c.app.account?.application?.scoutType ?? 'scout_independent');
String _scoutCountry(BuildContext c) => c.t(c.app.account?.application?.countryKey ?? 'c_ma');

/// لوحة الكشّاف (SCOUTLAB) — تحويل لصفحة Meta AI1
enum ScoutTab { overview, search, saved, requests, inbox, outbox, notifications, settings }

class ScoutDashboardScreen extends StatefulWidget {
  const ScoutDashboardScreen({super.key, this.initialTab = ScoutTab.overview});

  final ScoutTab initialTab;

  @override
  State<ScoutDashboardScreen> createState() => _ScoutDashboardScreenState();
}

class _ScoutDashboardScreenState extends State<ScoutDashboardScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  late ScoutTab _tab = widget.initialTab;
  String _query = '';

  void _select(ScoutTab t, {bool closeDrawer = false}) {
    if (closeDrawer) Navigator.of(context).pop();
    setState(() => _tab = t);
  }

  String _tabTitle(ScoutTab t) => context.t(switch (t) {
        ScoutTab.overview => 'sd_overview',
        ScoutTab.search => 'sd_search_players',
        ScoutTab.saved => 'sd_saved_players',
        ScoutTab.requests => 'sd_contact_requests',
        ScoutTab.inbox => 'sd_inbox',
        ScoutTab.outbox => 'sd_outbox',
        ScoutTab.notifications => 'sd_notifications',
        ScoutTab.settings => 'sd_settings',
      });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 1000;

    final sidebar = _Sidebar(
      current: _tab,
      query: _query,
      onQuery: (q) => setState(() {
        _query = q;
        _tab = ScoutTab.search;
      }),
      onSelect: (t) => _select(t, closeDrawer: !wide),
    );

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(
          title: _tabTitle(_tab),
          subtitle: context.t('sd_welcome', {'name': _scoutName(context)}),
          showMenu: !wide,
          onMenu: () => _scaffoldKey.currentState?.openDrawer(),
          onBell: () => setState(() => _tab = ScoutTab.notifications),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: wide ? 28 : 14, vertical: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                switch (_tab) {
                  ScoutTab.overview => _Overview(onTab: (t) => setState(() => _tab = t)),
                  ScoutTab.search => _SearchView(query: _query, onQuery: (q) => setState(() => _query = q)),
                  ScoutTab.saved => const _SavedView(),
                  ScoutTab.requests => const _RequestsView(),
                  ScoutTab.inbox => const _MailView(outbox: false),
                  ScoutTab.outbox => const _MailView(outbox: true),
                  ScoutTab.notifications => const _NotificationsView(),
                  ScoutTab.settings => const _SettingsView(),
                },
                const SizedBox(height: 26),
                const _Footer(),
              ],
            ),
          ),
        ),
      ],
    );

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.cream,
      drawer: wide ? null : Drawer(width: 290, backgroundColor: AppColors.greenDark, child: sidebar),
      body: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(width: 280, child: sidebar),
                Expanded(child: SafeArea(child: body)),
              ],
            )
          : SafeArea(child: body),
    );
  }
}

// =====================================================================
// القائمة الجانبية
// =====================================================================
class _Sidebar extends StatefulWidget {
  const _Sidebar({required this.current, required this.onSelect, required this.query, required this.onQuery});

  final ScoutTab current;
  final ValueChanged<ScoutTab> onSelect;
  final String query;
  final ValueChanged<String> onQuery;

  @override
  State<_Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<_Sidebar> {
  late final _search = TextEditingController(text: widget.query);
  bool _requestsOpen = true;
  bool _mailOpen = true;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final mailCount = _demoMail(false).length;

    Widget item(ScoutTab tab, IconData icon, String key, {Widget? trailing, bool child = false}) {
      final active = widget.current == tab;
      return Padding(
        padding: EdgeInsetsDirectional.only(bottom: 4, start: child ? 26 : 0),
        child: Material(
          color: active ? AppColors.gold : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => widget.onSelect(tab),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: child ? 9 : 11),
              child: Row(
                children: [
                  Icon(icon, size: child ? 17 : 20, color: active ? AppColors.green : AppColors.white70),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      context.t(key),
                      style: TextStyle(
                        color: active ? AppColors.green : AppColors.white,
                        fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                        fontSize: child ? 13.5 : 14.5,
                      ),
                    ),
                  ),
                  if (trailing != null) trailing,
                ],
              ),
            ),
          ),
        ),
      );
    }

    Widget group(IconData icon, String key, bool open, VoidCallback toggle, {Widget? badge}) => InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: toggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(
              children: [
                Icon(icon, size: 20, color: AppColors.white70),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(context.t(key),
                      style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w600, fontSize: 14.5)),
                ),
                if (badge != null) ...[badge, const SizedBox(width: 6)],
                AnimatedRotation(
                  turns: open ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.white70, size: 20),
                ),
              ],
            ),
          ),
        );

    Widget label(String key) => Padding(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 8),
          child: Text(context.t(key).toUpperCase(),
              style: const TextStyle(color: AppColors.gold, fontSize: 11.5, fontWeight: FontWeight.w800, letterSpacing: .6)),
        );

    return Container(
      color: AppColors.greenDark,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  const LogoBox(letter: 'S', size: 40),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text.rich(
                          TextSpan(children: [
                            const TextSpan(text: 'SCOUT', style: TextStyle(color: AppColors.white)),
                            const TextSpan(text: 'LAB', style: TextStyle(color: AppColors.gold)),
                          ]),
                          textDirection: TextDirection.ltr,
                          style: AppTheme.display(18, weight: FontWeight.w900),
                        ),
                        Text(context.t(app.cloud == null ? 'sd_demo_only' : 'role_scout'), style: const TextStyle(color: AppColors.white70, fontSize: 11.5)),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: context.t('back_home'),
                    onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(Routes.home, (_) => false),
                    icon: const Icon(Icons.home_outlined, color: AppColors.white70),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: TextField(
                controller: _search,
                onSubmitted: widget.onQuery,
                onChanged: (v) {
                  if (v.isEmpty) widget.onQuery(v);
                },
                style: const TextStyle(color: AppColors.white, fontSize: 13.5),
                decoration: InputDecoration(
                  hintText: context.t('sd_search_hint'),
                  hintStyle: const TextStyle(color: AppColors.white70, fontSize: 12.5),
                  prefixIcon: const Icon(Icons.search_rounded, color: AppColors.white70, size: 20),
                  fillColor: AppColors.white10,
                  isDense: true,
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.white20)),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.gold)),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                children: [
                  label('sd_main_menu'),
                  item(ScoutTab.overview, Icons.dashboard_outlined, 'sd_overview'),
                  item(ScoutTab.search, Icons.person_search_outlined, 'sd_search_players'),
                  item(ScoutTab.saved, Icons.bookmark_border_rounded, 'sd_saved_players',
                      trailing: _CountBadge(app.savedPlayers.length)),
                  group(Icons.forum_outlined, 'sd_contact_requests', _requestsOpen,
                      () => setState(() => _requestsOpen = !_requestsOpen)),
                  if (_requestsOpen)
                    item(ScoutTab.requests, Icons.send_outlined, 'sd_sent_requests',
                        child: true, trailing: _CountBadge(app.contactRequested.length)),
                  label('sd_communication'),
                  // البريد الداخلي رسائل تجريبية فقط حتى الآن
                  if (app.cloud == null)
                    group(Icons.mail_outline_rounded, 'sd_mail', _mailOpen, () => setState(() => _mailOpen = !_mailOpen),
                        badge: _CountBadge(mailCount, gold: true)),
                  if (app.cloud == null && _mailOpen) ...[
                    item(ScoutTab.inbox, Icons.inbox_outlined, 'sd_inbox', child: true),
                    item(ScoutTab.outbox, Icons.send_outlined, 'sd_outbox', child: true),
                  ],
                  item(ScoutTab.notifications, Icons.notifications_none_rounded, 'sd_notifications'),
                  item(ScoutTab.settings, Icons.settings_outlined, 'sd_settings'),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.white10,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.white20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.shield_outlined, color: AppColors.gold, size: 18),
                            const SizedBox(width: 8),
                            Text(context.t('sd_privacy'),
                                style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w800)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(context.t('sd_privacy_note'),
                            style: const TextStyle(color: AppColors.white70, fontSize: 12.5, height: 1.5)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.white10))),
              child: Row(
                children: [
                  InitialAvatar(letter: _initial(context), size: 40, bg: AppColors.gold, fg: AppColors.green),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${_scoutName(context)} — ${_scoutType(context)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w800, fontSize: 13)),
                        Text(app.cloud == null
                                ? 'Karim • ${context.t('c_ma')} • ${context.t('sd_north_africa')}'
                                : _scoutCountry(context),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: AppColors.white70, fontSize: 11.5)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge(this.count, {this.gold = false});

  final int count;
  final bool gold;

  @override
  Widget build(BuildContext context) {
    if (count == 0) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: gold ? AppColors.gold : AppColors.white20,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text('$count',
          style: TextStyle(color: gold ? AppColors.green : AppColors.white, fontWeight: FontWeight.w800, fontSize: 11.5)),
    );
  }
}

// =====================================================================
// الترويسة
// =====================================================================
class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.subtitle,
    required this.showMenu,
    required this.onMenu,
    required this.onBell,
  });

  final String title;
  final String subtitle;
  final bool showMenu;
  final VoidCallback onMenu;
  final VoidCallback onBell;

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 640;
    final titleCol = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: AppTheme.display(narrow ? 21 : 24)),
        Text(subtitle, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
      ],
    );
    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const LangSwitcher(onDark: false, showIcon: false),
        const SizedBox(width: 6),
        Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(onPressed: onBell, icon: const Icon(Icons.notifications_none_rounded)),
            PositionedDirectional(
              top: 10,
              end: 10,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(color: AppColors.danger, shape: BoxShape.circle),
              ),
            ),
          ],
        ),
        if (!narrow) ...[
          const SizedBox(width: 4),
          InitialAvatar(letter: _initial(context), size: 36, bg: AppColors.green),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_scoutName(context), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
              Text(_scoutType(context), style: const TextStyle(color: AppColors.muted, fontSize: 11.5)),
            ],
          ),
        ],
        const AccountButton(onDark: false),
      ],
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 16, 10),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: narrow
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    if (showMenu) IconButton(onPressed: onMenu, icon: const Icon(Icons.menu_rounded)),
                    Expanded(child: titleCol),
                  ],
                ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FittedBox(fit: BoxFit.scaleDown, child: actions),
                ),
              ],
            )
          : Row(
              children: [
                if (showMenu) IconButton(onPressed: onMenu, icon: const Icon(Icons.menu_rounded)),
                Expanded(child: titleCol),
                actions,
              ],
            ),
    );
  }
}

// =====================================================================
// نظرة عامة
// =====================================================================
class _Overview extends StatelessWidget {
  const _Overview({required this.onTab});

  final ValueChanged<ScoutTab> onTab;

  @override
  Widget build(BuildContext context) {
    // بطاقة "هذا الأسبوع" أرقامها تجريبية
    final demo = context.app.cloud == null;
    return LayoutBuilder(builder: (context, c) {
      final wide = c.maxWidth >= 860;
      final activity = _ActivityCard(onTab: onTab);
      const status = _RequestStatusCard();
      const week = _WeekCard();
      final suggested = _SuggestedCard(onTab: onTab);
      final alerts = _LatestAlertsCard(onTab: onTab);

      if (!wide) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final w in <Widget>[activity, status, if (demo) week, suggested, alerts])
              Padding(padding: const EdgeInsets.only(bottom: 14), child: w),
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 5, child: activity),
              const SizedBox(width: 14),
              const Expanded(flex: 3, child: status),
              if (demo) ...const [
                SizedBox(width: 14),
                Expanded(flex: 3, child: week),
              ],
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 6, child: suggested),
              const SizedBox(width: 14),
              Expanded(flex: 5, child: alerts),
            ],
          ),
        ],
      );
    });
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.onTab});

  final ValueChanged<ScoutTab> onTab;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final stats = [
      ('${app.savedPlayers.length}', 'sd_stat_saved'),
      ('${app.contactRequested.length}', 'sd_stat_sent'),
      ('${app.requestsWithStatus(RequestStatus.accepted)}', 'sd_stat_accepted'),
      if (app.cloud == null) ('47', 'sd_stat_views'),
    ];
    return AppCard(
      color: AppColors.greenDark,
      borderColor: AppColors.greenDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.t('sd_my_activity'),
                        style: const TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w700, fontSize: 12.5)),
                    Text(context.t('sd_activity_glance'), style: AppTheme.display(20, color: AppColors.white)),
                  ],
                ),
              ),
              const Pill('● LIVE', bg: Color(0x3322C55E), fg: Color(0xFF86EFAC), fontSize: 11),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(builder: (context, c) {
            final cols = c.maxWidth >= 420 ? 4 : 2;
            const gap = 8.0;
            final w = (c.maxWidth - gap * (cols - 1)) / cols;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final s in stats)
                  SizedBox(
                    width: w,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: AppColors.white10, borderRadius: BorderRadius.circular(14)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.$1, style: AppTheme.numbers(28, color: AppColors.white)),
                          const SizedBox(height: 4),
                          Text(context.t(s.$2),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: AppColors.white70, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          }),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AppButton(
                label: '${context.t('sd_saved_players')} ${context.isRtl ? '←' : '→'}',
                style: BtnStyle.gold,
                expand: false,
                height: 42,
                onPressed: () => onTab(ScoutTab.saved),
              ),
              AppButton(
                label: context.t('sd_search_players'),
                style: BtnStyle.outlineLight,
                expand: false,
                height: 42,
                onPressed: () => onTab(ScoutTab.search),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RequestStatusCard extends StatelessWidget {
  const _RequestStatusCard();

  static const _green = Color(0xFF0E7A4B);
  static const _amber = Color(0xFFE9A426);
  static const _red = Color(0xFFE05252);

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final accepted = app.requestsWithStatus(RequestStatus.accepted);
    final pending = app.requestsWithStatus(RequestStatus.fresh);
    final rejected = app.requestsWithStatus(RequestStatus.rejected);
    final total = accepted + pending + rejected;
    final rate = total == 0 ? 0 : (accepted * 100 / total).round();

    Widget legend(int v, Color c, String k) => Expanded(
          child: Column(
            children: [
              Text('$v', style: AppTheme.numbers(22, color: c)),
              const SizedBox(height: 2),
              Text(context.t(k), textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted, fontSize: 11.5)),
            ],
          ),
        );

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(context.t('sd_req_status'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
          Text.rich(
            TextSpan(children: [
              TextSpan(text: '${context.t('sd_accept_rate')}: '),
              TextSpan(text: '$rate%', style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.text)),
            ]),
            style: const TextStyle(color: AppColors.muted, fontSize: 12.5),
          ),
          const SizedBox(height: 14),
          Center(
            child: SizedBox(
              width: 120,
              height: 120,
              child: CustomPaint(
                painter: _DonutPainter([
                  (accepted.toDouble(), _green),
                  (pending.toDouble(), _amber),
                  (rejected.toDouble(), _red),
                ]),
                child: Center(child: Text('$total', style: AppTheme.numbers(30))),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              legend(accepted, _green, 'sd_accepted'),
              legend(pending, _amber, 'sd_pending'),
              legend(rejected, _red, 'sd_rejected'),
            ],
          ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.parts);

  final List<(double, Color)> parts;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 16.0;
    final rect = Rect.fromLTWH(stroke / 2, stroke / 2, size.width - stroke, size.height - stroke);
    final bg = Paint()
      ..color = const Color(0xFFEDEAE0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawArc(rect, 0, math.pi * 2, false, bg);
    final total = parts.fold<double>(0, (s, p) => s + p.$1);
    if (total <= 0) return;
    var start = -math.pi / 2;
    for (final p in parts) {
      if (p.$1 <= 0) continue;
      final sweep = math.pi * 2 * p.$1 / total;
      final paint = Paint()
        ..color = p.$2
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, start, sweep - 0.04, false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter old) => old.parts.toString() != parts.toString();
}

class _WeekCard extends StatelessWidget {
  const _WeekCard();

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final rows = [
      ('sd_searches', 24, 30),
      ('sd_views', 47, 50),
      ('sd_saves', math.max(app.savedPlayers.length, 6), 13),
    ];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(context.t('sd_this_week'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5))),
              const Icon(Icons.trending_up_rounded, color: AppColors.success),
            ],
          ),
          const SizedBox(height: 14),
          for (final r in rows) ...[
            Row(
              children: [
                Expanded(child: Text(context.t(r.$1), style: const TextStyle(color: AppColors.muted, fontSize: 13))),
                Text('${r.$2}', style: const TextStyle(fontWeight: FontWeight.w900)),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: (r.$2 / r.$3).clamp(0.0, 1.0),
                minHeight: 8,
                backgroundColor: const Color(0xFFEDEAE0),
                color: AppColors.green,
              ),
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: AppColors.successSoft, borderRadius: BorderRadius.circular(12)),
            child: Row(
              children: [
                const Icon(Icons.bolt_rounded, color: AppColors.success, size: 18),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(context.t('sd_more_active', {'n': 18}),
                      style: const TextStyle(color: AppColors.success, fontSize: 12, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SuggestedCard extends StatelessWidget {
  const _SuggestedCard({required this.onTab});

  final ValueChanged<ScoutTab> onTab;

  @override
  Widget build(BuildContext context) {
    final players = context.app.featured.take(3).toList();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardHead(title: context.t('sd_suggested'), action: context.t('sd_view_all'), onAction: () => onTab(ScoutTab.search)),
          const SizedBox(height: 10),
          for (final p in players) _PlayerTile(player: p),
        ],
      ),
    );
  }
}

class _LatestAlertsCard extends StatelessWidget {
  const _LatestAlertsCard({required this.onTab});

  final ValueChanged<ScoutTab> onTab;

  @override
  Widget build(BuildContext context) {
    final alerts = _scoutAlerts(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (context.app.cloud == null) SizedBox(
                width: 64,
                height: 64,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const SizedBox(
                      width: 64,
                      height: 64,
                      child: CircularProgressIndicator(
                        value: .85,
                        strokeWidth: 6,
                        backgroundColor: Color(0xFFEDEAE0),
                        color: AppColors.gold,
                      ),
                    ),
                    Text('85%', style: AppTheme.numbers(17)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.t('sd_latest_alerts'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
                    Text(context.t('sd_alerts_today', {'n': alerts.length}),
                        style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
                    if (context.app.cloud == null) Text(context.t('sd_tasks_done'), style: const TextStyle(color: AppColors.muted, fontSize: 11.5)),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => onTab(ScoutTab.notifications),
                child: Text('${context.t('sd_view_all')} ${context.isRtl ? '←' : '→'}'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final a in alerts.take(3)) _AlertTile(alert: a),
        ],
      ),
    );
  }
}

class _CardHead extends StatelessWidget {
  const _CardHead({required this.title, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5))),
        if (action != null)
          TextButton(onPressed: onAction, child: Text('$action ${context.isRtl ? '←' : '→'}')),
      ],
    );
  }
}

/// صف لاعب مع زر حفظ وعرض الملف
class _PlayerTile extends StatelessWidget {
  const _PlayerTile({required this.player});

  final Player player;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final p = player;
    final saved = app.savedPlayers.contains(p.id);
    final narrow = MediaQuery.sizeOf(context).width < 480;

    final buttons = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        OutlinedButton.icon(
          onPressed: () => app.toggleSaved(p.id),
          icon: Icon(saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, size: 17),
          label: Text(saved ? context.t('sd_saved') : context.t('save')),
          style: OutlinedButton.styleFrom(
            foregroundColor: saved ? AppColors.success : AppColors.text,
            backgroundColor: saved ? AppColors.successSoft : AppColors.white,
            side: BorderSide(color: saved ? const Color(0xFFB9E2CB) : AppColors.border),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            visualDensity: VisualDensity.compact,
          ),
        ),
        const SizedBox(width: 6),
        FilledButton(
          onPressed: () => Navigator.of(context).pushNamed(Routes.profile, arguments: p.id),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.green,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            visualDensity: VisualDensity.compact,
          ),
          child: Text(context.t('view_profile')),
        ),
      ],
    );

    final info = Row(
      children: [
        InitialAvatar(letter: p.initial, size: 44, bg: p.color),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(TextSpan(children: [
                TextSpan(text: p.firstName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                TextSpan(text: '  ${context.years(p.age)}', style: const TextStyle(color: AppColors.muted, fontSize: 12)),
              ])),
              Text('${context.t(p.positionKey)} • ${context.t(p.cityKey)} • ${context.t(p.clubKey)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
            ],
          ),
        ),
      ],
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.creamCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: narrow
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [info, const SizedBox(height: 10), Align(alignment: AlignmentDirectional.centerEnd, child: buttons)],
            )
          : Row(children: [Expanded(child: info), const SizedBox(width: 8), buttons]),
    );
  }
}

// =====================================================================
// التنبيهات (مشتقة من حالة الطلبات + تنبيه ثابت)
// =====================================================================
String _initial(BuildContext context) {
  final name = _scoutName(context);
  return name.isEmpty ? '?' : name.characters.first.toUpperCase();
}

typedef _Alert = ({IconData icon, Color color, String title, String body, String time});

List<_Alert> _scoutAlerts(BuildContext context) {
  final app = context.app;
  final list = <_Alert>[];
  final demo = app.cloud == null;
  for (final r in app.scoutRequests) {
    if (r.status == RequestStatus.accepted) {
      list.add((
        icon: Icons.check_circle_outline_rounded,
        color: const Color(0xFF0E7A4B),
        title: context.t('sd_al_accepted_t'),
        body: context.t('sd_al_accepted_b'),
        time: demo ? context.t('sd_time_2h') : r.date,
      ));
    } else if (r.status == RequestStatus.rejected) {
      list.add((
        icon: Icons.cancel_outlined,
        color: const Color(0xFFE05252),
        title: context.t('sd_al_rejected_t'),
        body: context.t('sd_al_rejected_b'),
        time: demo ? context.t('sd_time_5h') : r.date,
      ));
    }
  }
  // ما يلي تنبيهات تجريبية ثابتة
  if (!demo) return list;
  if (list.every((a) => a.color != const Color(0xFFE05252))) {
    list.add((
      icon: Icons.cancel_outlined,
      color: const Color(0xFFE05252),
      title: context.t('sd_al_rejected_t'),
      body: context.t('sd_al_rejected_b'),
      time: context.t('sd_time_5h'),
    ));
  }
  list.add((
    icon: Icons.person_add_alt_1_outlined,
    color: const Color(0xFF3B82F6),
    title: context.t('sd_al_match_t'),
    body: context.t('sd_al_match_b'),
    time: context.t('sd_time_yesterday'),
  ));
  return list;
}

class _AlertTile extends StatelessWidget {
  const _AlertTile({required this.alert});

  final _Alert alert;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: alert.color.withAlpha(26), borderRadius: BorderRadius.circular(12)),
            child: Icon(alert.icon, color: alert.color, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(alert.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                Text('${alert.body} • ${alert.time}', style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// التبويبات الأخرى
// =====================================================================
class _SearchView extends StatefulWidget {
  const _SearchView({required this.query, required this.onQuery});

  final String query;
  final ValueChanged<String> onQuery;

  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
  String? _country;
  int? _age;
  String? _position;
  late final _q = TextEditingController(text: widget.query);

  @override
  void didUpdateWidget(covariant _SearchView old) {
    super.didUpdateWidget(old);
    if (old.query != widget.query && _q.text != widget.query) _q.text = widget.query;
  }

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final q = widget.query.trim().toLowerCase();
    final results = app.search(countryKey: _country, age: _age, positionKey: _position).where((p) {
      if (q.isEmpty) return true;
      final hay = [
        p.firstName,
        context.t(p.positionKey),
        context.t(p.cityKey),
        context.t(p.countryKey),
      ].join(' ').toLowerCase();
      return hay.contains(q);
    }).toList();

    Widget dd<T>(String label, T? value, List<(T?, String)> items, ValueChanged<T?> onChanged) => SizedBox(
          width: 210,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FieldLabel(label),
              DropdownButtonFormField<T?>(
                value: value,
                isExpanded: true,
                borderRadius: BorderRadius.circular(14),
                items: [for (final it in items) DropdownMenuItem<T?>(value: it.$1, child: Text(it.$2))],
                onChanged: onChanged,
              ),
            ],
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _q,
                onChanged: widget.onQuery,
                decoration: InputDecoration(
                  hintText: context.t('sd_search_hint'),
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
              ),
              Wrap(
                spacing: 12,
                children: [
                  dd<String>(context.t('country'), _country,
                      [(null, context.t('all_countries')), for (final c in Lists.countries) (c, context.t(c))],
                      (v) => setState(() => _country = v)),
                  dd<int>(context.t('age'), _age,
                      [(null, context.t('all_ages')), for (final a in Lists.ages) (a, context.years(a))],
                      (v) => setState(() => _age = v)),
                  dd<String>(context.t('position'), _position,
                      [(null, context.t('all_positions')), for (final p in Lists.positions) (p, context.t(p))],
                      (v) => setState(() => _position = v)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(context.t('results_count', {'n': results.length}),
            style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.muted)),
        const SizedBox(height: 8),
        if (results.isEmpty) _Empty(icon: Icons.search_off_rounded, text: context.t('no_results')),
        for (final p in results) _PlayerTile(player: p),
      ],
    );
  }
}

class _SavedView extends StatelessWidget {
  const _SavedView();

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final saved = [for (final id in app.savedPlayers) app.playerById(id)].whereType<Player>().where((p) => p.verified).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (saved.isEmpty) _Empty(icon: Icons.bookmark_border_rounded, text: context.t('sd_no_saved')),
        for (final p in saved) _PlayerTile(player: p),
      ],
    );
  }
}

class _RequestsView extends StatelessWidget {
  const _RequestsView();

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final sent = [for (final id in app.contactRequested) app.playerById(id)].whereType<Player>().toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DemoNotice(context.t('sd_privacy_note'), icon: Icons.shield_outlined),
        const SizedBox(height: 14),
        if (sent.isEmpty) _Empty(icon: Icons.send_outlined, text: context.t('sd_no_sent')),
        for (final p in sent)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  InitialAvatar(letter: p.initial, size: 44, bg: p.color),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${p.firstName} • ${context.years(p.age)}', style: const TextStyle(fontWeight: FontWeight.w800)),
                        Text('${context.t(p.positionKey)} • ${context.playerCity(p)}',
                            style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
                      ],
                    ),
                  ),
                  if (app.cloud != null && app.contactStatusFor(p.id) == RequestStatus.accepted)
                    IconButton(
                      tooltip: context.t('guardian_contact'),
                      onPressed: () => _showGuardianContact(context, p),
                      icon: const Icon(Icons.contact_phone_outlined, color: AppColors.green),
                    ),
                  _StatusPill(app.contactStatusFor(p.id)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// بيانات ولي الأمر بعد قبوله. تُقرأ من القاعدة عند الطلب ولا تُحفظ في التطبيق
void _showGuardianContact(BuildContext context, Player player) {
  final app = context.app;
  final request = app.scoutRequests.firstWhere((r) => r.playerId == player.id);
  final future = app.cloud!.guardianContact(request.id);
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(ctx.t('guardian_contact')),
      content: FutureBuilder<GuardianContact?>(
        future: future,
        builder: (ctx, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const SizedBox(height: 80, child: Center(child: CircularProgressIndicator()));
          }
          if (snap.hasError) return Text(ctx.t('auth_failed'));
          final c = snap.data;
          if (c == null) return Text(ctx.t('guardian_contact_none'));
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(c.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              const SizedBox(height: 8),
              SelectableText(c.phone, textDirection: TextDirection.ltr),
              const SizedBox(height: 4),
              SelectableText(c.email, textDirection: TextDirection.ltr),
              const SizedBox(height: 12),
              Text(ctx.t('guardian_contact_note'), style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
            ],
          );
        },
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text(ctx.t('close')))],
    ),
  );
}

class _StatusPill extends StatelessWidget {
  const _StatusPill(this.status);

  final RequestStatus status;

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      RequestStatus.accepted => Pill(context.t('sd_accepted'), bg: AppColors.successSoft, fg: AppColors.success, fontSize: 11),
      RequestStatus.rejected => Pill(context.t('sd_rejected'), bg: AppColors.dangerSoft, fg: AppColors.danger, fontSize: 11),
      RequestStatus.fresh => Pill(context.t('sd_pending'), bg: AppColors.goldSoft, fg: AppColors.goldText, fontSize: 11),
    };
  }
}

typedef _Mail = ({String from, String subjectKey, String bodyKey, String time, bool unread});

List<_Mail> _demoMail(bool outbox) => outbox
    ? const [
        (from: 'sd_to_admin', subjectKey: 'sd_m3_s', bodyKey: 'sd_m3_b', time: '2026-12-09', unread: false),
      ]
    : const [
        (from: 'sd_from_admin', subjectKey: 'sd_m1_s', bodyKey: 'sd_m1_b', time: '2026-12-12', unread: true),
        (from: 'sd_from_platform', subjectKey: 'sd_m2_s', bodyKey: 'sd_m2_b', time: '2026-12-11', unread: true),
      ];

class _MailView extends StatelessWidget {
  const _MailView({required this.outbox});

  final bool outbox;

  @override
  Widget build(BuildContext context) {
    final mail = _demoMail(outbox);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DemoNotice(context.t('sd_mail_note')),
        const SizedBox(height: 14),
        for (final m in mail)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: m.unread ? AppColors.goldSoft : AppColors.greenSoft,
                    child: Icon(outbox ? Icons.send_outlined : Icons.mail_outline_rounded,
                        color: m.unread ? AppColors.goldText : AppColors.green, size: 19),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(context.t(m.from),
                                  style: const TextStyle(color: AppColors.muted, fontSize: 12, fontWeight: FontWeight.w700)),
                            ),
                            Text(m.time, style: const TextStyle(color: AppColors.muted, fontSize: 11.5)),
                          ],
                        ),
                        Text(context.t(m.subjectKey),
                            style: TextStyle(fontWeight: m.unread ? FontWeight.w900 : FontWeight.w700, fontSize: 14.5)),
                        const SizedBox(height: 2),
                        Text(context.t(m.bodyKey), style: const TextStyle(color: AppColors.muted, fontSize: 13, height: 1.5)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _NotificationsView extends StatelessWidget {
  const _NotificationsView();

  @override
  Widget build(BuildContext context) {
    final alerts = _scoutAlerts(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (alerts.isEmpty)
            Text(context.t('no_alerts'), textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted)),
          for (final a in alerts) _AlertTile(alert: a),
        ],
      ),
    );
  }
}

class _SettingsView extends StatefulWidget {
  const _SettingsView();

  @override
  State<_SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<_SettingsView> {
  bool _emailAlerts = true;
  bool _matchAlerts = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.t('account_lang'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
              const SizedBox(height: 10),
              const FittedBox(fit: BoxFit.scaleDown, child: LangSwitcher(onDark: false)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              SwitchListTile(
                value: _emailAlerts,
                activeColor: AppColors.green,
                onChanged: (v) => setState(() => _emailAlerts = v),
                title: Text(context.t('sd_set_email'), style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              const Divider(height: 1),
              SwitchListTile(
                value: _matchAlerts,
                activeColor: AppColors.green,
                onChanged: (v) => setState(() => _matchAlerts = v),
                title: Text(context.t('sd_set_match'), style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppButton(
          label: context.t('nav_user_policies'),
          style: BtnStyle.outline,
          icon: Icons.policy_outlined,
          onPressed: () => Navigator.of(context).pushNamed(Routes.userPolicies, arguments: 1),
        ),
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 18),
      child: Column(
        children: [
          Icon(icon, size: 38, color: AppColors.muted),
          const SizedBox(height: 10),
          Text(text, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted)),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 12,
      runSpacing: 6,
      children: [
        if (context.app.cloud == null) Text(context.t('sd_footer_demo'), style: const TextStyle(color: AppColors.muted, fontSize: 12)),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_outline_rounded, size: 14, color: AppColors.muted),
            const SizedBox(width: 4),
            Text(context.t('sd_first_names'), style: const TextStyle(color: AppColors.muted, fontSize: 12)),
          ],
        ),
      ],
    );
  }
}
