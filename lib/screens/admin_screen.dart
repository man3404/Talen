import 'package:flutter/material.dart';

import '../app.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/db/app_database.dart';
import '../widgets/account_widgets.dart';
import '../widgets/common.dart';
import '../widgets/safety_widgets.dart';

/// لوحة الإدارة التجريبية: مراجعة الفيديوهات وطلبات الكشافين + حالة قاعدة البيانات
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  int _refresh = 0;

  Future<void> _reset() async {
    final app = context.app;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.t('reset_demo')),
        content: Text(context.t('reset_confirm')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.t('cancel'))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.t('reset')),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await app.resetDemo();
    if (!mounted) return;
    setState(() => _refresh++);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.t('reset_done'))));
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final wide = MediaQuery.sizeOf(context).width >= 980;

    final verify = _Block(
      icon: Icons.verified_user_outlined,
      title: context.t('av_h1'),
      count: app.pendingVerifications.length,
      children: [
        AppButton(
          label: context.t('av_queue'),
          style: BtnStyle.gold,
          icon: Icons.fact_check_outlined,
          height: 46,
          onPressed: () => Navigator.of(context).pushNamed(Routes.adminVerify),
        ),
      ],
    );

    // القوائم الثلاث تُراجع في شاشة السلامة، بسبب واضح وسجل لكل قرار
    Widget queue(IconData icon, String key, int count, int tab) => _Block(
          icon: icon,
          title: context.t(key),
          count: count,
          children: [
            AppButton(
              label: context.t('as_open'),
              style: BtnStyle.gold,
              icon: Icons.fact_check_outlined,
              height: 46,
              onPressed: () => Navigator.of(context).pushNamed(Routes.adminSafety, arguments: tab),
            ),
          ],
        );
    final reports = queue(Icons.flag_outlined, 'as_reports', app.openReports.length, 2);
    final videos = queue(Icons.video_library_outlined, 'as_videos', app.pendingVideos.length, 1);
    final apps = queue(Icons.badge_outlined, 'as_scouts', app.pendingApplications.length, 0);
    final sections = <Widget>[
      if (!app.safetyReady)
        Padding(padding: const EdgeInsets.only(bottom: 16), child: DangerBanner(context.t('sf_not_ready')))
      else if (!app.photosReady)
        Padding(padding: const EdgeInsets.only(bottom: 16), child: DangerBanner(context.t('ph_not_ready'))),
      reports,
      verify,
      videos,
      apps,
    ];

    final clubs = _Block(
      icon: Icons.sports_soccer_rounded,
      title: context.t('cl_admin_title'),
      count: app.clubInterests.length,
      children: [
        if (app.clubInterests.isEmpty) _empty(context.t('cl_admin_empty')),
        for (final c in app.clubInterests)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.creamCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(c.clubName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15))),
                    Text(c.createdAt, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                  ],
                ),
                Text('${c.country} • ${c.contactName}', style: const TextStyle(color: AppColors.muted)),
                Text(c.email, textDirection: TextDirection.ltr, style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
                if (c.message.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(c.message, style: const TextStyle(height: 1.5)),
                  ),
              ],
            ),
          ),
      ],
    );

    final db = _Block(
      icon: Icons.storage_rounded,
      title: context.t('database'),
      children: [
        Row(
          children: [
            const Icon(Icons.insert_drive_file_outlined, color: AppColors.muted, size: 18),
            const SizedBox(width: 6),
            Text(
                switch (app.storageName) {
                  'Supabase' => 'talent_scout',
                  'SQLite' => AppDatabase.fileName,
                  _ => 'localStorage',
                },
                style: const TextStyle(fontWeight: FontWeight.w800)),
            const Spacer(),
            app.hasDatabase
                ? Pill('${app.storageName == 'Browser storage' ? context.t('browser_storage') : app.storageName} ✓',
                    bg: AppColors.greenSoft, fg: AppColors.success)
                : Pill(context.t('memory_mode'), bg: AppColors.dangerSoft, fg: AppColors.danger),
          ],
        ),
        if (app.storageName == 'Browser storage')
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(context.t('browser_storage_note'), style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
          ),
        if (!app.hasDatabase)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              '${context.t('db_failed')}\n${app.dbOpenError ?? ''}',
              style: const TextStyle(color: AppColors.danger, fontSize: 12.5),
            ),
          ),
        const SizedBox(height: 12),
        FutureBuilder<Map<String, int>>(
          key: ValueKey('$_refresh-${app.players.length}-${app.notices.length}-${app.applications.length}-${app.clubInterests.length}-${app.verifications.length}-${app.verifyAudits.length}'),
          future: app.tableCounts(),
          builder: (context, snap) {
            if (!snap.hasData) {
              return const Padding(padding: EdgeInsets.all(12), child: Center(child: CircularProgressIndicator()));
            }
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in snap.data!.entries)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.creamCard,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(e.key, textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 12.5, color: AppColors.muted)),
                        const SizedBox(width: 8),
                        Text('${e.value}', style: AppTheme.numbers(18)),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
        if (app.cloud == null) ...[
          const SizedBox(height: 14),
          Text(context.t('reset_hint'), style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
          const SizedBox(height: 10),
          AppButton(label: context.t('reset_demo'), style: BtnStyle.danger, icon: Icons.restart_alt_rounded, onPressed: _reset),
        ],
      ],
    );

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
                  maxWidth: wide ? 1180 : 720,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DarkHeader(
                          title: context.t('admin_panel'),
                          subtitle: context.t('platform_demo'),
                          logo: const LogoBox(size: 42, child: Icon(Icons.admin_panel_settings_outlined, color: AppColors.green)),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (app.cloud != null)
                                IconButton(
                                  tooltip: context.t('refresh'),
                                  onPressed: app.refresh,
                                  icon: const Icon(Icons.refresh_rounded, color: AppColors.white),
                                ),
                              const AccountButton(),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(context.t('admin_sub'), style: const TextStyle(color: AppColors.white70, height: 1.6)),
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
                        Expanded(child: Column(children: [...sections, clubs])),
                        const SizedBox(width: 18),
                        Expanded(child: db),
                      ],
                    )
                  : Column(children: [...sections, clubs, db]),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _empty(String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Text(text, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted)),
      );
}

class _Block extends StatelessWidget {
  const _Block({required this.icon, required this.title, required this.children, this.count});

  final IconData icon;
  final String title;
  final List<Widget> children;
  final int? count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(radius: 18, backgroundColor: AppColors.green, child: Icon(icon, color: AppColors.white, size: 19)),
                const SizedBox(width: 10),
                Expanded(child: Text(title, style: AppTheme.display(18))),
                if (count != null) Pill('$count', bg: count == 0 ? AppColors.greenSoft : AppColors.goldSoft, fg: AppColors.text),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}
