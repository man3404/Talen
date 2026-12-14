import 'package:flutter/material.dart';

import '../app.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/models.dart';
import 'common.dart';

/// بطاقة لاعب مميز (الصفحة الرئيسية)
class FeaturedPlayerCard extends StatelessWidget {
  const FeaturedPlayerCard({super.key, required this.player});

  final Player player;

  @override
  Widget build(BuildContext context) {
    final p = player;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            height: 150,
            color: p.color,
            padding: const EdgeInsets.all(12),
            child: Stack(
              children: [
                Align(
                  alignment: AlignmentDirectional.topStart,
                  child: Pill(context.t(p.positionKey), bg: AppColors.white, fg: AppColors.text, fontSize: 11),
                ),
                Align(
                  alignment: AlignmentDirectional.topEnd,
                  child: Pill(context.years(p.age), bg: AppColors.gold, fg: AppColors.green, fontSize: 11),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: InitialAvatar(letter: p.initial, size: 76, bg: AppColors.white, fg: AppColors.green, ring: AppColors.goldLight),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Text(p.firstName, style: AppTheme.display(19)),
                Text(context.t(p.cityKey), style: const TextStyle(color: AppColors.muted)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: [
                    Pill('${context.t('age_label')}: ${p.age}', bg: AppColors.cream, fg: AppColors.text, fontSize: 11),
                    Pill('${context.t('position')}: ${context.t(p.positionKey)}', bg: AppColors.cream, fg: AppColors.text, fontSize: 11),
                  ],
                ),
                const SizedBox(height: 12),
                AppButton(
                  label: context.t('view_profile'),
                  height: 44,
                  onPressed: () => Navigator.of(context).pushNamed(Routes.profile, arguments: p.id),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// صف لاعب مختصر (نتائج البحث / لاعبون مشابهون)
class PlayerRow extends StatelessWidget {
  const PlayerRow({super.key, required this.player, this.replace = false});

  final Player player;
  final bool replace;

  @override
  Widget build(BuildContext context) {
    final p = player;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          final nav = Navigator.of(context);
          replace
              ? nav.pushReplacementNamed(Routes.profile, arguments: p.id)
              : nav.pushNamed(Routes.profile, arguments: p.id);
        },
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.creamCard,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              InitialAvatar(letter: p.initial, size: 48, bg: AppColors.green, square: true),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(TextSpan(children: [
                      TextSpan(text: '${p.age} ', style: AppTheme.numbers(17)),
                      TextSpan(text: p.firstName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      TextSpan(text: '  ${context.t('years_short')}', style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                    ])),
                    Text(
                      '${context.t(p.positionKey)} • ${context.playerCity(p)}',
                      style: const TextStyle(color: AppColors.muted, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              Text(context.t('view_profile'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5)),
              Icon(context.isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
