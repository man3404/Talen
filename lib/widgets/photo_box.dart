import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/models.dart';
import 'common.dart';

/// صورة محفوظة (من المجلد الخاص أو من الجهاز)
class PhotoBox extends StatelessWidget {
  const PhotoBox({super.key, required this.photo, this.fit = BoxFit.cover});

  final PlayerVideo photo;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final source = photo.source;
    const broken = Center(child: Icon(Icons.broken_image_outlined, color: AppColors.muted, size: 30));
    const loading = Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5)));
    return ColoredBox(
      color: AppColors.greenSoft,
      child: source == null
          ? broken
          : FutureBuilder<ImageProvider>(
              future: context.app.openPhoto(source),
              builder: (_, s) {
                if (s.hasError) return broken;
                final image = s.data;
                if (image == null) return loading;
                return Image(
                  image: image,
                  fit: fit,
                  width: double.infinity,
                  height: double.infinity,
                  gaplessPlayback: true,
                  errorBuilder: (_, __, ___) => broken,
                );
              },
            ),
    );
  }
}

/// صورة اللاعب إن وُجدت صورة معتمدة، وإلا الحرف الأول
class PlayerAvatar extends StatelessWidget {
  const PlayerAvatar({super.key, required this.player, required this.size, required this.fallback, this.radius});

  final Player player;
  final double size;
  final Widget fallback;

  /// null = دائرة
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final photo = player.approvedPhotos.firstOrNull;
    if (photo == null) return fallback;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius ?? size),
      child: SizedBox(width: size, height: size, child: PhotoBox(photo: photo)),
    );
  }
}

/// يعرض الصورة كاملة في نافذة
Future<void> showPhotoDialog(BuildContext context, PlayerVideo photo) => showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.greenDark,
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 860, maxHeight: MediaQuery.sizeOf(ctx).height * 0.8),
          child: Column(
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: IconButton(
                  tooltip: ctx.t('close'),
                  onPressed: () => Navigator.pop(ctx),
                  icon: const Icon(Icons.close_rounded, color: AppColors.white),
                ),
              ),
              Expanded(child: InteractiveViewer(child: PhotoBox(photo: photo, fit: BoxFit.contain))),
            ],
          ),
        ),
      ),
    );

/// شبكة صور بعرض متساوٍ
class PhotoGrid extends StatelessWidget {
  const PhotoGrid({super.key, required this.children, this.ratio = 1});

  final List<Widget> children;
  final double ratio;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (_, box) {
          final cols = box.maxWidth >= 560 ? 3 : 2;
          return GridView.count(
            crossAxisCount: cols,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: ratio,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: children,
          );
        },
      );
}

Widget mediaStatusPill(BuildContext context, PlayerVideo v) => switch (v.status) {
      VideoStatus.pending => Pill(context.t('as_pending'), bg: AppColors.goldSoft, fg: AppColors.goldText, fontSize: 11.5),
      VideoStatus.approved => Pill(context.t('as_approved'), bg: AppColors.successSoft, fg: AppColors.success, fontSize: 11.5),
      VideoStatus.rejected => Pill(context.t('as_rejected'), bg: AppColors.dangerSoft, fg: AppColors.danger, fontSize: 11.5),
    };
