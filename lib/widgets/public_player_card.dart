import 'package:flutter/material.dart';

import '../app.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/models.dart';
import 'common.dart';

/// بطاقة موهبة للعامة: الاسم الأول والعمر والمركز والقدم والدولة فقط.
/// القاعدة نفسها لا ترسل غير ذلك (public_players في 4_public_profiles.sql).
class PublicPlayerCard extends StatelessWidget {
  const PublicPlayerCard({super.key, required this.player});

  final Player player;

  @override
  Widget build(BuildContext context) {
    final p = player;
    Widget info(String label, String value) => Pill('${context.t(label)}: $value',
        bg: AppColors.cream, fg: AppColors.text, fontSize: 11);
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
            height: 120,
            width: double.infinity,
            color: AppColors.green,
            alignment: Alignment.center,
            child: InitialAvatar(
                letter: p.initial, size: 76, bg: AppColors.white, fg: AppColors.green, ring: AppColors.goldLight),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Text(p.firstName, style: AppTheme.display(19)),
                Text(context.t(p.countryKey), style: const TextStyle(color: AppColors.muted)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: [
                    info('age_label', '${p.age}'),
                    info('position', context.t(p.positionKey)),
                    info('preferred_foot', context.t(p.footKey)),
                  ],
                ),
                const SizedBox(height: 12),
                AppButton(
                  label: context.t('pub_contact'),
                  icon: Icons.forum_outlined,
                  height: 44,
                  onPressed: () => _showContactInfo(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// التواصل للكشافين المعتمدين فقط، وعبر ولي الأمر
void _showContactInfo(BuildContext context) {
  final nav = Navigator.of(context);
  final guest = context.app.account == null;
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: const Icon(Icons.shield_outlined, color: AppColors.gold, size: 34),
      title: Text(ctx.t('pub_contact_t')),
      content: Text(ctx.t(guest ? 'pub_contact_b' : 'pub_contact_parent_b')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(ctx.t('close'))),
        if (guest) ...[
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              nav.pushNamed(Routes.login);
            },
            child: Text(ctx.t('login')),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              nav.pushNamed(Routes.registerScout);
            },
            child: Text(ctx.t('hero_cta_scout')),
          ),
        ],
      ],
    ),
  );
}
