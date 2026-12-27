import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/db/cloud_database.dart' show AccountRole;
import '../data/fifa_content.dart';
import '../widgets/common.dart';
import '../widgets/policy_widgets.dart';
import '../widgets/safety_widgets.dart';

/// ملخص قواعد FIFA لحماية القاصرين + الإقرار
class FifaScreen extends StatefulWidget {
  const FifaScreen({super.key});

  @override
  State<FifaScreen> createState() => _FifaScreenState();
}

class _FifaScreenState extends State<FifaScreen> {
  /// القسم المفتوح (الأول مفتوح عند الدخول)
  int? _open = 0;
  bool _agree = false;
  bool _busy = false;

  Future<void> _acknowledge() async {
    setState(() => _busy = true);
    await context.app.acknowledge(fifaPolicy, fifaVersion);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final sections = fifaSections(context.app.lang);
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Column(
        children: [
          PolicyTopBar(title: context.t('ff_nav'), subtitle: 'RSTP · FFAR'),
          Expanded(
            child: SingleChildScrollView(
              child: ResponsiveCenter(
                maxWidth: 860,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 24),
                    Text(context.t('ff_title'), style: AppTheme.display(28, weight: FontWeight.w900)),
                    const SizedBox(height: 14),
                    DraftBanner(context.t('ff_warn_b'), bold: context.t('ff_warn_t')),
                    const SizedBox(height: 16),
                    for (var i = 0; i < sections.length; i++) _section(i, sections[i].title, sections[i].intro, sections[i].bullets),
                    const SizedBox(height: 4),
                    _sources(),
                    const SizedBox(height: 16),
                    _ack(),
                    const SizedBox(height: 34),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(int i, String title, String intro, List<String> bullets) {
    final open = _open == i;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: () => setState(() => _open = open ? null : i),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Expanded(child: Text(title, style: AppTheme.display(17))),
                    Icon(open ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded, color: AppColors.muted),
                  ],
                ),
              ),
            ),
            if (open)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(intro, style: const TextStyle(height: 1.8, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    for (final b in bullets)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              margin: const EdgeInsets.only(top: 9),
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(color: AppColors.gold, shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 10),
                            Expanded(child: Text(b, style: const TextStyle(height: 1.8))),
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

  Widget _sources() => AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.t('ff_sources'), style: AppTheme.display(17)),
            const SizedBox(height: 6),
            for (final l in fifaLinks)
              TextButton.icon(
                onPressed: () => launchUrl(Uri.parse(l.$2), mode: LaunchMode.externalApplication),
                icon: const Icon(Icons.open_in_new_rounded, size: 17),
                label: Text(context.t(l.$1)),
              ),
          ],
        ),
      );

  Widget _ack() {
    final app = context.app;
    final role = app.account?.role;
    if (app.cloud != null && role == null) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.t('ff_ack_guest'), style: const TextStyle(color: AppColors.muted)),
            const SizedBox(height: 12),
            AppButton(
              label: context.t('login'),
              style: BtnStyle.outline,
              icon: Icons.login_rounded,
              onPressed: () => Navigator.of(context).pushNamed(Routes.login),
            ),
          ],
        ),
      );
    }
    if (role == AccountRole.admin || !app.safetyReady) return const SizedBox.shrink();
    final done = app.ackDate(fifaPolicy, fifaVersion);
    if (done != null) {
      return AppCard(
        color: AppColors.successSoft,
        borderColor: const Color(0xFFB9E2CB),
        child: Row(
          children: [
            const Icon(Icons.verified_rounded, color: AppColors.success),
            const SizedBox(width: 10),
            Expanded(
              child: Text(context.t('ff_ack_done', {'date': dayText(done)}),
                  style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      );
    }
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(context.t('ff_ack_t'), style: AppTheme.display(18)),
          const SizedBox(height: 12),
          CheckTile(
            value: _agree,
            onChanged: (v) => setState(() => _agree = v),
            label: context.t(role == AccountRole.parent ? 'ff_ack_parent' : 'ff_ack_scout'),
          ),
          AppButton(
            label: context.t('ff_ack_btn'),
            icon: Icons.check_rounded,
            onPressed: _agree && !_busy ? _acknowledge : null,
          ),
        ],
      ),
    );
  }
}
