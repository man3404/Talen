import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/models.dart';

/// مشغّل فيديو بسيط: تشغيل/إيقاف وشريط تقدّم.
/// أعطه key مختلفاً عند تغيير المقطع حتى يُفتح من جديد.
class VideoBox extends StatefulWidget {
  const VideoBox({super.key, required this.open, this.maxHeight = 380, this.link});

  final Future<VideoPlayerController> Function() open;

  /// رابط لفتح الملف في برنامج آخر إذا لم يدعم الجهاز صيغته (للإدارة فقط)
  final Future<Uri> Function()? link;
  final double maxHeight;

  @override
  State<VideoBox> createState() => _VideoBoxState();
}

class _VideoBoxState extends State<VideoBox> {
  VideoPlayerController? _controller;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    VideoPlayerController? c;
    try {
      c = await widget.open();
      await c.initialize();
      // المتصفح يشغّل الصوت فقط إذا لم يدعم ترميز الصورة
      if (c.value.size.isEmpty) throw StateError('Unsupported video codec');
      if (!mounted) {
        await c.dispose();
        return;
      }
      setState(() => _controller = c);
    } catch (e, st) {
      debugPrint('Video open failed: $e\n$st');
      await c?.dispose();
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _toggle(VideoPlayerController c) async {
    if (c.value.isPlaying) {
      await c.pause();
      return;
    }
    if (c.value.position >= c.value.duration) await c.seekTo(Duration.zero);
    await c.play();
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller;
    if (c == null) {
      return Container(
        height: 180,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.greenDeep, borderRadius: BorderRadius.circular(16)),
        child: _failed
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(context.t('vu_play_failed'), textAlign: TextAlign.center, style: const TextStyle(color: AppColors.white)),
                  if (widget.link != null)
                    TextButton.icon(
                      style: TextButton.styleFrom(foregroundColor: AppColors.goldLight),
                      onPressed: () async => launchUrl(await widget.link!(), mode: LaunchMode.externalApplication),
                      icon: const Icon(Icons.open_in_new_rounded, size: 18),
                      label: Text(context.t('vu_open_outside')),
                    ),
                ],
              )
            : const CircularProgressIndicator(color: AppColors.gold),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        color: Colors.black,
        constraints: BoxConstraints(maxHeight: widget.maxHeight),
        child: Center(
          heightFactor: 1,
          child: AspectRatio(
            aspectRatio: c.value.aspectRatio,
            child: Stack(
              fit: StackFit.expand,
              children: [
                VideoPlayer(c),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _toggle(c),
                  child: ValueListenableBuilder<VideoPlayerValue>(
                    valueListenable: c,
                    builder: (_, value, __) => value.isPlaying
                        ? const SizedBox.expand()
                        : const Center(child: Icon(Icons.play_circle_fill_rounded, color: AppColors.gold, size: 64)),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: VideoProgressIndicator(
                      c,
                      allowScrubbing: true,
                      colors: const VideoProgressColors(playedColor: AppColors.gold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// يعرض مقطعاً محفوظاً في نافذة
Future<void> showVideoDialog(BuildContext context, PlayerVideo video) {
  final source = video.source;
  return showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: AppColors.greenDark,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(ctx.videoTitle(video), style: AppTheme.display(18, color: AppColors.white))),
                    IconButton(
                      tooltip: ctx.t('close'),
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close_rounded, color: AppColors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (source != null)
                  VideoBox(open: () => ctx.app.openVideo(source), maxHeight: 460)
                else
                  Text(ctx.t('video_preview_demo'),
                      textAlign: TextAlign.center, style: const TextStyle(color: AppColors.white70)),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
