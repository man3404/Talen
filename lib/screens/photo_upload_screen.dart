import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/media_files.dart';
import '../data/models.dart';
import '../widgets/common.dart';
import '../widgets/photo_box.dart';
import '../widgets/safety_widgets.dart';

/// ولي الأمر: صور اللاعب — رفع للمراجعة، ومتابعة الحالة، وحذف
class PhotoUploadScreen extends StatefulWidget {
  const PhotoUploadScreen({super.key, required this.playerId});

  final String playerId;

  @override
  State<PhotoUploadScreen> createState() => _PhotoUploadScreenState();
}

class _PhotoUploadScreenState extends State<PhotoUploadScreen> {
  final List<CleanPhoto> _picked = [];
  final Map<String, bool> _checks = {'ck_alone': false, 'ck_private': false, 'ck_football': false, 'ph_consent': false};
  bool _busy = false;

  bool get _ready => _picked.isNotEmpty && !_busy && _checks.values.every((v) => v);

  Future<void> _pick(int free) async {
    final messenger = ScaffoldMessenger.of(context);
    final unreadable = context.t('ph_read_failed');
    final tooMany = context.t('ph_limit', {'n': PlayerVideo.maxPhotos});
    setState(() => _busy = true);
    var failed = 0;
    try {
      final files = await ImagePicker().pickMultiImage(maxWidth: 1600, maxHeight: 1600, imageQuality: 85, requestFullMetadata: false);
      for (final f in files.take(free)) {
        try {
          _picked.add(await cleanPhoto(await f.readAsBytes()));
        } catch (e) {
          debugPrint('Photo unreadable: $e');
          failed++;
        }
      }
      if (files.length > free) messenger.showSnackBar(SnackBar(content: Text(tooMany)));
    } catch (e, st) {
      debugPrint('Pick photo failed: $e\n$st');
      failed++;
    }
    if (failed > 0) messenger.showSnackBar(SnackBar(backgroundColor: AppColors.danger, content: Text(unreadable)));
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _send() async {
    final app = context.app;
    final messenger = ScaffoldMessenger.of(context);
    final sent = context.t('ph_sent');
    final failed = context.t('sf_failed');
    setState(() => _busy = true);
    try {
      // نزيل كل صورة بعد نجاحها، فلا تُرفع مرتين إذا انقطع الاتصال في المنتصف
      while (_picked.isNotEmpty) {
        await app.addPhoto(widget.playerId, _picked.first);
        _picked.removeAt(0);
      }
      _checks.updateAll((_, __) => false);
      messenger.showSnackBar(SnackBar(content: Text(sent)));
    } catch (e, st) {
      debugPrint('Photo upload failed: $e\n$st');
      messenger.showSnackBar(SnackBar(backgroundColor: AppColors.danger, content: Text(failed)));
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _delete(Player p, PlayerVideo v) async {
    final app = context.app;
    final ok = await confirmDialog(context, title: context.t('ph_del_q'), body: context.t('ph_del_b'), action: context.t('delete'));
    if (ok) await app.deleteMedia(p, v);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final p = app.playerById(widget.playerId);
    if (p == null) {
      return Scaffold(appBar: AppBar(), body: Center(child: Text(context.t('player_not_found'))));
    }
    final photos = p.photos;
    final used = photos.where((v) => v.status != VideoStatus.rejected).length;
    final free = PlayerVideo.maxPhotos - used - _picked.length;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(title: Text('${context.t('ph_title')} · ${iso(p.firstName)}')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveCenter(
            maxWidth: 760,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!app.photosReady)
                  EmptyCard(context.t('ph_not_ready'))
                else ...[
                  DemoNotice(context.t('ph_who'), icon: Icons.shield_outlined),
                  const SizedBox(height: 14),
                  _uploadCard(free),
                ],
                const SizedBox(height: 18),
                Text('${context.t('ph_mine')} (${photos.length})', style: AppTheme.display(20)),
                const SizedBox(height: 10),
                if (photos.isEmpty)
                  EmptyCard(context.t('ph_none'))
                else
                  PhotoGrid(ratio: 0.72, children: [for (final v in photos.reversed) _saved(p, v)]),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _uploadCard(int free) => AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.t('ph_add'), style: AppTheme.display(20)),
            Text(context.t('ph_rules', {'n': PlayerVideo.maxPhotos}), style: const TextStyle(color: AppColors.muted, height: 1.6)),
            const SizedBox(height: 14),
            if (_picked.isNotEmpty) ...[
              PhotoGrid(children: [for (final c in _picked) _preview(c)]),
              const SizedBox(height: 14),
            ],
            AppButton(
              label: context.t(free > 0 ? 'ph_pick' : 'ph_full'),
              style: BtnStyle.outline,
              icon: Icons.add_photo_alternate_outlined,
              onPressed: _busy || free <= 0 ? null : () => _pick(free),
            ),
            if (_picked.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(context.t('ph_confirm'), style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              for (final k in _checks.keys)
                CheckTile(value: _checks[k]!, onChanged: (v) => setState(() => _checks[k] = v), label: context.t(k)),
              AppButton(label: context.t('submit_for_review'), icon: Icons.send_rounded, onPressed: _ready ? _send : null),
            ],
            if (_busy)
              const Padding(padding: EdgeInsets.only(top: 14), child: LinearProgressIndicator(color: AppColors.success)),
          ],
        ),
      );

  Widget _preview(CleanPhoto c) => ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.memory(c.bytes, fit: BoxFit.cover),
            PositionedDirectional(
              top: 6,
              end: 6,
              child: IconButton.filled(
                tooltip: context.t('remove'),
                style: IconButton.styleFrom(backgroundColor: AppColors.danger),
                onPressed: _busy ? null : () => setState(() => _picked.remove(c)),
                icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.white),
              ),
            ),
          ],
        ),
      );

  Widget _saved(Player p, PlayerVideo v) => AppCard(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => showPhotoDialog(context, v),
                child: ClipRRect(borderRadius: BorderRadius.circular(14), child: PhotoBox(photo: v)),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: Align(alignment: AlignmentDirectional.centerStart, child: mediaStatusPill(context, v))),
                IconButton(
                  tooltip: context.t('delete'),
                  visualDensity: VisualDensity.compact,
                  onPressed: _busy ? null : () => _delete(p, v),
                  icon: const Icon(Icons.delete_outline_rounded, size: 20, color: AppColors.danger),
                ),
              ],
            ),
            if (v.status == VideoStatus.rejected && v.reasonKey.isNotEmpty)
              Text(context.t(v.reasonKey),
                  maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.danger, fontSize: 12)),
          ],
        ),
      );
}
