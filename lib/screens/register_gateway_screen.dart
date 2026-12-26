import 'package:flutter/material.dart';

import '../app.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../widgets/account_widgets.dart';
import '../widgets/common.dart';

/// بوابة التسجيل الموحّدة: اختيار نوع الحساب (ولي أمر / كشّاف) — Meta AI45
class RegisterGatewayScreen extends StatelessWidget {
  const RegisterGatewayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 820;

    final parentCard = _AccountCard(
      icon: Icons.groups_2_outlined,
      iconBg: AppColors.goldSoft,
      iconFg: AppColors.gold,
      badge: context.t('free'),
      badgeBg: AppColors.greenSoft,
      badgeFg: AppColors.success,
      title: context.t('gw_parent_t'),
      subtitle: context.t('gw_parent_sub'),
      features: [context.t('gw_parent_f1'), context.t('gw_parent_f2'), context.t('gw_parent_f3')],
      checkBg: AppColors.green,
      buttonLabel: context.t('gw_parent_cta'),
      buttonStyle: BtnStyle.gold,
      borderColor: AppColors.border,
      fill: wide,
      onTap: () => Navigator.of(context).pushReplacementNamed(Routes.registerPlayer),
    );

    final scoutCard = _AccountCard(
      icon: Icons.travel_explore_rounded,
      iconBg: AppColors.green,
      iconFg: AppColors.white,
      badge: context.t('gw_admin_review'),
      badgeBg: AppColors.goldSoft,
      badgeFg: AppColors.goldText,
      title: context.t('gw_scout_t'),
      subtitle: context.t('gw_scout_sub'),
      features: [context.t('gw_scout_f1'), context.t('gw_scout_f2'), context.t('gw_scout_f3')],
      checkBg: AppColors.gold,
      buttonLabel: context.t('gw_scout_cta'),
      buttonStyle: BtnStyle.outline,
      borderColor: AppColors.green,
      fill: wide,
      onTap: () => Navigator.of(context).pushReplacementNamed(Routes.registerScout),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F0),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ---------- الترويسة البيضاء ----------
              Container(
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  border: Border(bottom: BorderSide(color: AppColors.border)),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: ResponsiveCenter(
                  maxWidth: 1120,
                  child: Row(
                    children: [
                      if (Navigator.of(context).canPop())
                        IconButton(
                          tooltip: context.t('back'),
                          onPressed: () => Navigator.of(context).maybePop(),
                          icon: Icon(context.isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded),
                        ),
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(color: AppColors.green, borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.emoji_events_outlined, color: AppColors.gold),
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(context.t('gw_brand'), style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.green)),
                            Text(context.t('gw_brand_sub'),
                                style: const TextStyle(color: AppColors.muted, fontSize: 12, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Spacer(),
                      const Flexible(
                        flex: 3,
                        child: Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: FittedBox(fit: BoxFit.scaleDown, child: LangSwitcher(onDark: false, showIcon: false)),
                        ),
                      ),
                      const AccountButton(onDark: false),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // ---------- البطاقة الداكنة ----------
              ResponsiveCenter(
                maxWidth: 1120,
                child: Container(
                  padding: EdgeInsets.all(wide ? 34 : 22),
                  decoration: BoxDecoration(
                    color: const Color(0xFF07291F),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 24, offset: Offset(0, 12))],
                  ),
                  child: wide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Expanded(child: _HeroText()),
                            const SizedBox(width: 24),
                            Expanded(child: _HeroFeatures(compact: false)),
                          ],
                        )
                      : const Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [_HeroText(), SizedBox(height: 22), _HeroFeatures(compact: true)],
                        ),
                ),
              ),
              const SizedBox(height: 24),

              // ---------- بطاقتا الاختيار ----------
              ResponsiveCenter(
                maxWidth: 1120,
                child: wide
                    ? IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(child: parentCard),
                            const SizedBox(width: 18),
                            Expanded(child: scoutCard),
                          ],
                        ),
                      )
                    : Column(children: [parentCard, const SizedBox(height: 16), scoutCard]),
              ),
              const SizedBox(height: 22),
              Text(
                context.t('gw_choose_one'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 18),
              ResponsiveCenter(maxWidth: 1120, child: const Divider()),
              const SizedBox(height: 14),
              ResponsiveCenter(
                maxWidth: 1120,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.verified_user_outlined, size: 17, color: AppColors.gold),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        context.t('gw_policy'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.muted, fontSize: 12.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroText extends StatelessWidget {
  const _HeroText();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Pill(context.t('gw_demo'), icon: Icons.auto_awesome_outlined, bg: AppColors.white10, fg: AppColors.goldLight),
        const SizedBox(height: 14),
        Text(context.t('gw_title'), style: AppTheme.display(40, color: AppColors.white, weight: FontWeight.w900)),
        const SizedBox(height: 6),
        Text(context.t('gw_sub'), style: const TextStyle(color: AppColors.white70, fontSize: 17)),
        const SizedBox(height: 18),
        Container(
          height: 3,
          width: 260,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
            gradient: const LinearGradient(colors: [AppColors.gold, Color(0x00D4AA2E)]),
          ),
        ),
      ],
    );
  }
}

class _HeroFeatures extends StatelessWidget {
  const _HeroFeatures({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.verified_user_outlined, 'gw_f1'),
      (Icons.lock_outline_rounded, 'gw_f2'),
      (Icons.visibility_outlined, 'gw_f3'),
    ];
    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(vertical: compact ? 14 : 20, horizontal: 8),
              decoration: BoxDecoration(color: AppColors.white10, borderRadius: BorderRadius.circular(18)),
              child: Column(
                children: [
                  Icon(items[i].$1, color: AppColors.gold, size: 26),
                  const SizedBox(height: 10),
                  Text(
                    context.t(items[i].$2),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.white, fontSize: 12.5, fontWeight: FontWeight.w800, height: 1.4),
                  ),
                ],
              ),
            ),
          ),
          if (i != items.length - 1) const SizedBox(width: 10),
        ],
      ],
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.badge,
    required this.badgeBg,
    required this.badgeFg,
    required this.title,
    required this.subtitle,
    required this.features,
    required this.checkBg,
    required this.buttonLabel,
    required this.buttonStyle,
    required this.borderColor,
    required this.onTap,
    this.fill = false,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconFg;
  final String badge;
  final Color badgeBg;
  final Color badgeFg;
  final String title;
  final String subtitle;
  final List<String> features;
  final Color checkBg;
  final String buttonLabel;
  final BtnStyle buttonStyle;
  final Color borderColor;
  final VoidCallback onTap;

  /// true عند وضع البطاقتين جنباً إلى جنب (لمحاذاة الزرين في الأسفل)
  final bool fill;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor, width: borderColor == AppColors.green ? 1.8 : 1.2),
        boxShadow: const [BoxShadow(color: Color(0x0F000000), blurRadius: 18, offset: Offset(0, 6))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(18)),
                child: Icon(icon, color: iconFg, size: 32),
              ),
              const Spacer(),
              Flexible(flex: 4, child: Pill(badge, bg: badgeBg, fg: badgeFg, fontSize: 11.5)),
            ],
          ),
          const SizedBox(height: 22),
          Text(title, style: AppTheme.display(24)),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(color: AppColors.muted, fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 18),
          for (final f in features)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(color: checkBg, shape: BoxShape.circle),
                    child: const Icon(Icons.check_rounded, size: 15, color: AppColors.white),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(f, style: const TextStyle(fontWeight: FontWeight.w800))),
                ],
              ),
            ),
          if (fill) const Spacer(),
          const SizedBox(height: 12),
          AppButton(
            label: buttonLabel,
            style: buttonStyle,
            icon: context.isRtl ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded,
            iconAfter: true,
            height: 56,
            onPressed: onTap,
          ),
        ],
      ),
    );
  }
}
