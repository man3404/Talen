import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/models.dart';
import 'common.dart';

/// نص الإقرار الذي يقرؤه ولي الأمر (نفسه في شاشة التسجيل وشاشة المراجعة)
String guardianStatement(
  BuildContext context, {
  required String guardian,
  required String relationKey,
  required String child,
  required int age,
}) =>
    context.t('gv_statement', {
      'guardian': context.t(guardian),
      'relation': context.t(relationKey),
      'child': context.t(child),
      'age': age,
    });

/// 75 → 01:15
String clockText(int seconds) =>
    '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';

/// ISO 8601 → 2026-12-22 19:24
String stampText(String iso) {
  final d = DateTime.tryParse(iso);
  if (d == null) return '—';
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${two(d.month)}-${two(d.day)} ${two(d.hour)}:${two(d.minute)}';
}

/// شارة حالة طلب التحقق
class VerifyStatusPill extends StatelessWidget {
  const VerifyStatusPill(this.status, {super.key});

  final AppStatus status;

  @override
  Widget build(BuildContext context) => switch (status) {
        AppStatus.pending =>
          Pill(context.t('av_pending'), icon: Icons.schedule_rounded, bg: AppColors.goldSoft, fg: AppColors.goldText),
        AppStatus.approved => Pill(context.t('av_approved'),
            icon: Icons.check_circle_outline_rounded, bg: AppColors.successSoft, fg: AppColors.success),
        AppStatus.rejected =>
          Pill(context.t('av_rejected'), icon: Icons.cancel_outlined, bg: AppColors.dangerSoft, fg: AppColors.danger),
      };
}

/// إطار الكاميرا/الفيديو المحاكى: خلفية داكنة وإطار بيضوي للوجه.
/// عند ربط كاميرا حقيقية ضع معاينة الكاميرا مكان الأيقونة.
class GuardianVideoFrame extends StatelessWidget {
  const GuardianVideoFrame({super.key, this.overlay = const [], this.dimmed = false});

  /// عناصر Positioned فوق الإطار
  final List<Widget> overlay;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: ColoredBox(
          color: AppColors.greenDeep,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Center(
                child: FractionallySizedBox(
                  heightFactor: 0.72,
                  child: AspectRatio(
                    aspectRatio: 0.76,
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        color: AppColors.white10,
                        shape: OvalBorder(
                          side: BorderSide(color: dimmed ? AppColors.white20 : AppColors.goldLight, width: 2),
                        ),
                      ),
                      child: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Icon(Icons.person_rounded, size: 120, color: AppColors.white20),
                      ),
                    ),
                  ),
                ),
              ),
              ...overlay,
            ],
          ),
        ),
      ),
    );
  }
}
