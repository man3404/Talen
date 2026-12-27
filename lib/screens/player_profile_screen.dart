import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../widgets/common.dart';
import '../widgets/photo_box.dart';
import '../widgets/player_card.dart';
import '../widgets/safety_widgets.dart';
import '../widgets/video_box.dart';

/// الملف الشخصي للاعب كما يراه الكشّاف (Meta AI2 / AI6)
class PlayerProfileScreen extends StatelessWidget {
  const PlayerProfileScreen({super.key, required this.playerId});

  final String playerId;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final p = app.playerById(playerId);
    if (p == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(context.t('player_not_found'))),
      );
    }
    final wide = MediaQuery.sizeOf(context).width >= 980;

    final main = [
      _HeroCard(player: p),
      const SizedBox(height: 16),
      _FootballData(player: p),
      const SizedBox(height: 16),
      _Videos(player: p),
      if (p.approvedPhotos.isNotEmpty) ...[
        const SizedBox(height: 16),
        _Photos(player: p),
      ],
    ];
    final side = [
      if (app.cloud == null || app.account?.scoutApproved == true) ...[
        _ScoutActions(player: p),
        const SizedBox(height: 16),
      ],
      const _SafetyCard(),
      const SizedBox(height: 16),
      _Similar(player: p),
    ];

    return Scaffold(
      backgroundColor: AppColors.greenDeep,
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveCenter(
            maxWidth: wide ? 1180 : 720,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                DarkHeader(title: context.t('player_profile'), subtitle: context.t('platform_demo'), letter: 'S'),
                const SizedBox(height: 16),
                if (app.cloud == null) ...[
                  DemoNotice(context.t('profile_demo_note'), onDark: true),
                  const SizedBox(height: 16),
                ],
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: main)),
                      const SizedBox(width: 18),
                      Expanded(flex: 2, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: side)),
                    ],
                  )
                else ...[
                  ...main,
                  const SizedBox(height: 16),
                  ...side,
                ],
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.player});

  final Player player;

  @override
  Widget build(BuildContext context) {
    final p = player;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [AppColors.greenMid, AppColors.green]),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 92,
                          height: 92,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.green,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: AppColors.gold, width: 4),
                          ),
                          child: PlayerAvatar(
                            player: p,
                            size: 84,
                            radius: 18,
                            fallback:
                                Text(p.initial, style: AppTheme.display(46, color: AppColors.white, weight: FontWeight.w900)),
                          ),
                        ),
                        PositionedDirectional(
                          start: -6,
                          bottom: -8,
                          child: Pill('#${p.jersey}', bg: AppColors.gold, fg: AppColors.green, fontSize: 12),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.firstName, style: AppTheme.display(34, color: AppColors.white, weight: FontWeight.w900)),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              Pill(context.years(p.age), icon: Icons.calendar_today_outlined, bg: AppColors.white, fg: AppColors.text),
                              Pill(p.code, bg: AppColors.white10, fg: AppColors.white),
                              Pill(context.playerCity(p), icon: Icons.location_on_outlined, bg: AppColors.gold, fg: AppColors.green),
                              Pill(context.t(p.positionKey), bg: Colors.transparent, fg: AppColors.white, border: AppColors.white70),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Pill(context.t('verified_parent'), icon: Icons.verified_outlined, bg: AppColors.white10, fg: AppColors.white, border: AppColors.white20),
                    Pill(context.t('safety_notice'), icon: Icons.shield_outlined, bg: AppColors.white10, fg: AppColors.white, border: AppColors.white20),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Text('${context.t('jersey')}:', style: const TextStyle(fontWeight: FontWeight.w800)),
                    Pill('${p.jersey}', bg: AppColors.greenSoft, fg: AppColors.text),
                    const Text('•', style: TextStyle(color: AppColors.muted)),
                    Text('${context.t('current_club')}:', style: const TextStyle(fontWeight: FontWeight.w800)),
                    Text(context.t(p.clubKey), style: const TextStyle(color: AppColors.muted)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle)),
                    const SizedBox(width: 6),
                    Text(context.t('player_profile'), style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.w700, fontSize: 12.5)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FootballData extends StatelessWidget {
  const _FootballData({required this.player});

  final Player player;

  @override
  Widget build(BuildContext context) {
    final p = player;
    final items = [
      ('secondary_position', context.t(p.secondaryPositionKey)),
      ('preferred_foot', context.t(p.footKey)),
      ('height', '${p.heightCm} ${context.t('cm')}'),
      ('weight', '${p.weightKg} ${context.t('kg')}'),
      ('current_club', context.t(p.clubKey)),
      ('years_playing', context.t('n_years', {'n': p.yearsPlaying})),
    ];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(context.t('football_data'), style: AppTheme.display(21)),
          const SizedBox(height: 14),
          LayoutBuilder(builder: (context, c) {
            final w = (c.maxWidth - 12) / 2;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final it in items)
                  Container(
                    width: w,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.creamCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.t(it.$1), style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                        const SizedBox(height: 4),
                        Text(it.$2, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      ],
                    ),
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }
}

class _Videos extends StatelessWidget {
  const _Videos({required this.player});

  final Player player;

  void _play(BuildContext context, PlayerVideo v) {
    if (v.source != null) {
      showVideoDialog(context, v);
      return;
    }
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.greenDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Container(
                  decoration: BoxDecoration(color: AppColors.green, borderRadius: BorderRadius.circular(16)),
                  child: const Icon(Icons.play_circle_outline_rounded, color: AppColors.gold, size: 64),
                ),
              ),
              const SizedBox(height: 14),
              Text(context.videoTitle(v), style: AppTheme.display(18, color: AppColors.white)),
              Text(context.t('video_preview_demo'), textAlign: TextAlign.center, style: const TextStyle(color: AppColors.white70)),
              const SizedBox(height: 14),
              AppButton(label: context.t('close'), style: BtnStyle.gold, onPressed: () => Navigator.pop(ctx)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final videos = player.approvedVideos;
    final highlight = videos.where((v) => v.highlight).firstOrNull ?? videos.firstOrNull;
    final others = videos.where((v) => v != highlight).toList();

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.videocam_outlined, color: AppColors.text),
              const SizedBox(width: 8),
              Text(context.t('approved_videos'), style: AppTheme.display(21)),
            ],
          ),
          const SizedBox(height: 6),
          Pill(context.t('only_approved'), bg: AppColors.greenSoft, fg: AppColors.success),
          const SizedBox(height: 14),
          if (highlight == null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(child: Text(context.t('no_videos'), style: const TextStyle(color: AppColors.muted))),
            )
          else ...[
            GestureDetector(
              onTap: () => _play(context, highlight),
              child: Container(
                height: 210,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: const RadialGradient(
                    center: Alignment(-0.6, -0.6),
                    radius: 1.2,
                    colors: [AppColors.greenMid, AppColors.greenDark],
                  ),
                ),
                child: Stack(
                  children: [
                    Align(
                      alignment: AlignmentDirectional.topStart,
                      child: Pill(context.t('approved'), bg: AppColors.gold, fg: AppColors.green, fontSize: 11),
                    ),
                    Align(
                      alignment: AlignmentDirectional.topEnd,
                      child: Pill(highlight.duration, icon: Icons.schedule_rounded, bg: const Color(0x66000000), fg: AppColors.white),
                    ),
                    Center(
                      child: Container(
                        width: 62,
                        height: 62,
                        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.gold, width: 3)),
                        child: const Icon(Icons.play_arrow_rounded, color: AppColors.white, size: 38),
                      ),
                    ),
                    Align(
                      alignment: AlignmentDirectional.bottomStart,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(context.videoTitle(highlight), style: AppTheme.display(21, color: AppColors.white)),
                          Text('${highlight.duration} • ${context.t('approved')}',
                              style: const TextStyle(color: AppColors.white70, fontSize: 12.5)),
                        ],
                      ),
                    ),
                    Align(
                      alignment: AlignmentDirectional.bottomEnd,
                      child: Pill(context.t('watch'), bg: AppColors.white, fg: AppColors.text, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            LayoutBuilder(builder: (context, c) {
              final w = (c.maxWidth - 12) / 2;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final v in others)
                    GestureDetector(
                      onTap: () => _play(context, v),
                      child: Container(
                        width: w,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          color: AppColors.creamCard,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 100,
                              color: AppColors.greenMid,
                              padding: const EdgeInsets.all(8),
                              child: Stack(
                                children: [
                                  Align(
                                    alignment: AlignmentDirectional.topStart,
                                    child: Pill(context.t('approved'), bg: AppColors.gold, fg: AppColors.green, fontSize: 10),
                                  ),
                                  Align(
                                    alignment: AlignmentDirectional.topEnd,
                                    child: Pill(v.duration, bg: const Color(0x66000000), fg: AppColors.white, fontSize: 10),
                                  ),
                                  const Center(child: Icon(Icons.play_circle_fill_rounded, color: AppColors.white, size: 40)),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(context.videoTitle(v), style: const TextStyle(fontWeight: FontWeight.w800)),
                                  Text('${context.t('duration')}: ${v.duration}',
                                      style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            }),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.visibility_outlined, size: 16, color: AppColors.muted),
              const SizedBox(width: 6),
              Expanded(
                child: Text('${context.t('only_approved')} • ${context.t('demo_example')}',
                    style: const TextStyle(color: AppColors.muted, fontSize: 12)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Photos extends StatelessWidget {
  const _Photos({required this.player});

  final Player player;

  @override
  Widget build(BuildContext context) => AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.t('ph_approved'), style: AppTheme.display(21)),
            const SizedBox(height: 14),
            PhotoGrid(
              children: [
                for (final v in player.approvedPhotos)
                  GestureDetector(
                    onTap: () => showPhotoDialog(context, v),
                    child: ClipRRect(borderRadius: BorderRadius.circular(16), child: PhotoBox(photo: v)),
                  ),
              ],
            ),
          ],
        ),
      );
}

class _ScoutActions extends StatelessWidget {
  const _ScoutActions({required this.player});

  final Player player;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final p = player;
    final requested = app.contactRequested.contains(p.id);
    final saved = app.savedPlayers.contains(p.id);

    return AppCard(
      color: AppColors.gold,
      borderColor: AppColors.gold,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(context.t('scout_actions'), style: AppTheme.display(23, color: const Color(0xFF3A2D05))),
          Text('${p.firstName} • ${context.years(p.age)} • ${context.t(p.positionKey)}',
              style: const TextStyle(color: Color(0xFF3A2D05), fontWeight: FontWeight.w700)),
          if (isCrossBorder(context, p))
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Pill(context.t('sx_cross'), icon: Icons.gavel_rounded, bg: AppColors.white, fg: AppColors.danger),
            ),
          const SizedBox(height: 14),
          AppButton(
            label: requested ? context.t('contact_requested') : context.t('request_contact'),
            icon: requested ? Icons.check_circle_rounded : Icons.favorite_border_rounded,
            onPressed: requested
                ? null
                : () => startContact(context, p),
          ),
          const SizedBox(height: 10),
          AppButton(
            label: saved ? context.t('player_saved') : context.t('save_player'),
            style: BtnStyle.light,
            icon: saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            onPressed: () => app.toggleSaved(p.id),
          ),
          if (app.safetyReady && (p.approvedVideos.isNotEmpty || p.approvedPhotos.isNotEmpty)) ...[
            const SizedBox(height: 10),
            AppButton(
              label: context.t('rv_title'),
              style: BtnStyle.light,
              icon: Icons.flag_outlined,
              onPressed: () => showVideoReport(context, p),
            ),
          ],
          const SizedBox(height: 10),
          Text(context.t('parent_will_review'),
              textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF3A2D05), fontSize: 12, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _SafetyCard extends StatelessWidget {
  const _SafetyCard();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.greenCard,
      borderColor: AppColors.white20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.shield_outlined, color: AppColors.goldLight),
              const SizedBox(width: 8),
              Text(context.t('safety_notice'), style: AppTheme.display(20, color: AppColors.goldLight)),
            ],
          ),
          const SizedBox(height: 8),
          Text(context.t('safety_notice_body'), style: const TextStyle(color: AppColors.white, height: 1.7)),
        ],
      ),
    );
  }
}

class _Similar extends StatelessWidget {
  const _Similar({required this.player});

  final Player player;

  @override
  Widget build(BuildContext context) {
    final list = context.app.similarTo(player);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(context.t('similar_players'), style: AppTheme.display(21)),
          const SizedBox(height: 12),
          for (final p in list) PlayerRow(player: p, replace: true),
        ],
      ),
    );
  }
}
