import 'package:flutter/material.dart';

import '../app.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/policy_content.dart';
import 'common.dart';

/// شريط علوي داكن لصفحات السياسات
class PolicyTopBar extends StatelessWidget {
  const PolicyTopBar({super.key, required this.title, required this.subtitle, this.links = const [], this.onBrand});

  final String title;
  final String subtitle;
  final List<(String, bool, VoidCallback)> links;
  final VoidCallback? onBrand;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 980;
    final canPop = Navigator.of(context).canPop();

    final brand = InkWell(
      onTap: onBrand,
      borderRadius: BorderRadius.circular(12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const LogoBox(size: 38, child: Icon(Icons.shield_outlined, color: AppColors.green, size: 21)),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: AppTheme.display(15, color: AppColors.white)),
              Text(subtitle, style: const TextStyle(color: AppColors.gold, fontSize: 11.5, fontWeight: FontWeight.w800)),
            ],
          ),
        ],
      ),
    );

    Widget link((String, bool, VoidCallback) l) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: TextButton(
            onPressed: l.$3,
            style: TextButton.styleFrom(
              backgroundColor: l.$2 ? AppColors.white10 : Colors.transparent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text(l.$1,
                style: TextStyle(
                  color: l.$2 ? AppColors.goldLight : AppColors.white,
                  fontWeight: l.$2 ? FontWeight.w800 : FontWeight.w600,
                )),
          ),
        );

    final back = canPop
        ? IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: Icon(context.isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded, color: AppColors.white),
            tooltip: context.t('back'),
          )
        : IconButton(
            onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(Routes.home, (_) => false),
            icon: const Icon(Icons.home_outlined, color: AppColors.white),
            tooltip: context.t('back_home'),
          );

    return Container(
      color: const Color(0xFF17211D),
      child: SafeArea(
        bottom: false,
        child: ResponsiveCenter(
          maxWidth: 1180,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: wide
                ? Row(
                    children: [
                      back,
                      brand,
                      const SizedBox(width: 18),
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(children: [for (final l in links) link(l)]),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const LangSwitcher(showIcon: true),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          back,
                          Expanded(child: Align(alignment: AlignmentDirectional.centerStart, child: brand)),
                        ],
                      ),
                      if (links.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(children: [for (final l in links) link(l)]),
                        ),
                      ],
                      const SizedBox(height: 6),
                      const Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: FittedBox(fit: BoxFit.scaleDown, child: LangSwitcher(showIcon: true)),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// شريط "مسودة تجريبية — ليست استشارة قانونية"
class DraftBanner extends StatelessWidget {
  const DraftBanner(this.text, {super.key, this.bold});

  final String text;
  final String? bold;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7E6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF6D8A8)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded, color: Color(0xFFB45309), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(children: [
                if (bold != null) TextSpan(text: '$bold ', style: const TextStyle(fontWeight: FontWeight.w900)),
                TextSpan(text: text),
              ]),
              style: const TextStyle(color: Color(0xFF7C3D06), fontSize: 13, height: 1.6, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

/// قسم سياسة: عنوان + مقدمة + نقاط
class PolicySectionView extends StatelessWidget {
  const PolicySectionView({super.key, required this.section, required this.accent});

  final PolicySection section;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(section.title, style: AppTheme.display(18, color: accent)),
          const SizedBox(height: 6),
          Text(section.intro, style: const TextStyle(color: AppColors.muted, height: 1.7, fontSize: 14)),
          const SizedBox(height: 10),
          for (final b in section.bullets)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(b, style: const TextStyle(height: 1.7, fontSize: 14.5))),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// تذييل صفحات السياسات
class PolicyFooter extends StatelessWidget {
  const PolicyFooter({super.key, required this.left, required this.right, this.note});

  final String left;
  final String right;
  final String? note;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF17211D),
      padding: const EdgeInsets.symmetric(vertical: 22),
      child: ResponsiveCenter(
        maxWidth: 1180,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 16,
              runSpacing: 6,
              children: [
                Text(left, style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w700)),
                Text(right, style: const TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w700)),
              ],
            ),
            if (note != null) ...[
              const SizedBox(height: 10),
              Text(note!, style: const TextStyle(color: AppColors.white70, fontSize: 12.5, height: 1.6)),
            ],
          ],
        ),
      ),
    );
  }
}
