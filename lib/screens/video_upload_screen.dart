import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

import '../app.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/db/cloud_database.dart' show AppError;
import '../data/media_files.dart' show videoType;
import '../data/models.dart' show PlayerVideo;
import '../data/video/video_store.dart' show openPicked;
import '../widgets/account_widgets.dart' show errorText;
import '../widgets/common.dart';
import '../widgets/verify_widgets.dart' show clockText;
import '../widgets/video_box.dart';

/// رفع فيديو بمراجعة آمنة (Meta AI4) — 3 خطوات
class VideoUploadScreen extends StatefulWidget {
  const VideoUploadScreen({super.key, required this.playerId});

  final String playerId;

  @override
  State<VideoUploadScreen> createState() => _VideoUploadScreenState();
}

/// المقطع الذي اختاره ولي الأمر مع مدته وحجمه الفعليين
class _PickedVideo {
  const _PickedVideo(this.file, this.seconds, this.bytes, {required this.playable, required this.maxMb});
  final XFile file;

  /// null إذا كانت الصيغة لا تُقرأ على هذا الجهاز، فتتأكد الإدارة من المدة
  final int? seconds;
  final int bytes;

  /// هل يستطيع هذا الجهاز تشغيل الصيغة؟ يُقبل الفيديو في الحالتين
  final bool playable;
  final int maxMb;

  String get name => file.name;
  double get mb => bytes / (1024 * 1024);

  String get length => seconds == null ? PlayerVideo.unknownLength : clockText(seconds!);

  /// شروط المدة. عند تغييرها عدّل أيضاً upload_rules وchk_duration وvu_* في ملفات النصوص
  static const minSeconds = 120;
  static const maxSeconds = 180;

  bool get validDuration => seconds == null || (seconds! >= minSeconds && seconds! <= maxSeconds);
  bool get validSize => mb <= maxMb;
  bool get valid => validDuration && validSize;

  List<String> get problems => [
        if (!validSize) 'vu_bad_size',
        if (!validDuration) 'vu_bad_duration',
      ];
}

class _VideoUploadScreenState extends State<VideoUploadScreen> {
  int _step = 0;
  _PickedVideo? _file;
  bool _reading = false;
  bool _sending = false;
  String _type = 'vt_skills';
  final _desc = TextEditingController();

  // الخطوة 2: فحوصات ولي الأمر
  final Map<String, bool> _checks = {
    'no_school': false,
    'no_home': false,
    'no_plate': false,
    'no_contact': false,
    'football_only': false,
  };
  bool _consent = false;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _desc.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _desc.dispose();
    super.dispose();
  }

  bool get _canNext => switch (_step) {
        0 => _file != null && _file!.valid,
        1 => _checks.values.every((v) => v) && _consent,
        _ => !_submitted,
      };

  /// يقبل كل صيغ الفيديو، ويقرأ المدة والحجم إن أمكن
  Future<void> _pick() async {
    if (_reading) return;
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.t('vu_read_failed');
    final notVideo = context.t('vu_not_video');
    final maxMb = context.app.maxVideoMb;
    VideoPlayerController? controller;
    try {
      final file = await ImagePicker().pickVideo(source: ImageSource.gallery);
      if (file == null || !mounted) return;
      if (videoType(file.name, file.mimeType) == null) {
        messenger.showSnackBar(SnackBar(backgroundColor: AppColors.danger, content: Text(notVideo)));
        return;
      }
      setState(() => _reading = true);
      final bytes = await file.length();
      int? seconds;
      var playable = false;
      try {
        controller = await openPicked(file);
        await controller.initialize().timeout(const Duration(seconds: 20));
        final ms = controller.value.duration.inMilliseconds;
        if (ms > 0) seconds = (ms / 1000).round();
        // صوت بلا صورة: المتصفح يعرف المدة لكنه لا يدعم ترميز الفيديو (مثل HEVC)
        playable = !controller.value.size.isEmpty;
      } catch (e) {
        debugPrint('Format not playable here, accepted anyway: $e');
      }
      if (mounted) setState(() => _file = _PickedVideo(file, seconds, bytes, playable: playable, maxMb: maxMb));
    } catch (e, st) {
      debugPrint('Pick video failed: $e\n$st');
      messenger.showSnackBar(SnackBar(backgroundColor: AppColors.danger, content: Text(failed)));
    } finally {
      await controller?.dispose();
      if (mounted) setState(() => _reading = false);
    }
  }

  /// يحفظ المقطع على الجهاز ثم يرسله لمراجعة الإدارة
  Future<void> _submit(_PickedVideo f) async {
    if (_sending) return;
    setState(() => _sending = true);
    final app = context.app;
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.t('vu_save_failed');
    try {
      final source = await app.storeVideo(f.file);
      await app.addPendingVideo(widget.playerId, _type, f.length, description: _desc.text, source: source);
      if (mounted) setState(() => _submitted = true);
    } catch (e, st) {
      debugPrint('Save video failed: $e\n$st');
      final text = e is AppError && mounted ? errorText(context, e) : failed;
      messenger.showSnackBar(SnackBar(backgroundColor: AppColors.danger, content: Text(text)));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final p = app.playerById(widget.playerId);
    if (p == null) {
      return Scaffold(appBar: AppBar(), body: Center(child: Text(context.t('player_not_found'))));
    }
    final wide = MediaQuery.sizeOf(context).width >= 980;
    final stepLabels = ['up_s1', 'up_s2', 'up_s3'];

    final mainCol = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ملخّص
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.white20),
            gradient: const LinearGradient(colors: [Color(0xFF0E4430), AppColors.greenDark]),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.t('upload_for', {'name': p.firstName, 'age': context.years(p.age), 'pos': context.t(p.positionKey)}),
                style: const TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w800),
              ),
              Text(context.t('upload_parent_note'), style: const TextStyle(color: AppColors.white70, fontSize: 13)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Pill('${p.age} • ${context.t(p.positionKey)}', bg: AppColors.white, fg: AppColors.text),
                  Pill(context.t('vu_minutes'), bg: AppColors.white10, fg: AppColors.white),
                  Pill(context.t('vu_all_formats'), bg: AppColors.white10, fg: AppColors.white),
                  Pill(context.t('upload_demo'), bg: AppColors.gold, fg: AppColors.green),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // تبويبات الخطوات
        Row(
          children: [
            for (var i = 0; i < 3; i++)
              Expanded(
                child: Container(
                  margin: const EdgeInsetsDirectional.only(end: 6),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: i == _step ? AppColors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 15,
                        backgroundColor: i == _step ? AppColors.gold : (i < _step ? AppColors.success : AppColors.white20),
                        child: i < _step
                            ? const Icon(Icons.check_rounded, size: 17, color: AppColors.white)
                            : Text('${i + 1}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: i == _step ? AppColors.green : AppColors.white70,
                                )),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        context.t(stepLabels[i]),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: i == _step ? AppColors.text : AppColors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(context.t('step_of', {'n': _step + 1, 'total': 3}),
            style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        AppCard(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: KeyedSubtree(
              key: ValueKey('$_step$_submitted'),
              child: switch (_step) { 0 => _stepPick(p.firstName), 1 => _stepChecks(), _ => _stepSubmit(p.firstName) },
            ),
          ),
        ),
      ],
    );

    final sideCol = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _notAllowed(),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: AppColors.gold, borderRadius: BorderRadius.circular(22)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('2–3', style: AppTheme.numbers(30, color: AppColors.green)),
              Text(context.t('upload_rules', {'mb': context.app.maxVideoMb}), style: const TextStyle(color: AppColors.green, fontWeight: FontWeight.w800)),
            ],
          ),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: AppColors.greenDark,
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveCenter(
            maxWidth: wide ? 1100 : 720,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                DarkHeader(title: context.t('platform_name'), letter: p.initial),
                const SizedBox(height: 14),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    Text(context.t('upload_video'), style: AppTheme.display(28, color: AppColors.white, weight: FontWeight.w900)),
                    Pill(context.t('safe_review_kids'), icon: Icons.lock_outline_rounded, bg: AppColors.white10, fg: AppColors.white, border: AppColors.white20),
                  ],
                ),
                const SizedBox(height: 14),
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: mainCol),
                      const SizedBox(width: 18),
                      Expanded(flex: 2, child: sideCol),
                    ],
                  )
                else ...[
                  mainCol,
                  const SizedBox(height: 16),
                  sideCol,
                ],
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navButtons({required String nextLabel, required VoidCallback? onNext, IconData? nextIcon}) {
    return Column(
      children: [
        const SizedBox(height: 16),
        const Divider(),
        const SizedBox(height: 12),
        Row(
          children: [
            if (_step > 0 && !_submitted) ...[
              Expanded(
                child: AppButton(label: context.t('back'), style: BtnStyle.light, onPressed: () => setState(() => _step--)),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: AppButton(
                label: nextLabel,
                icon: nextIcon ?? (context.isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded),
                iconAfter: true,
                onPressed: onNext,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ---------------- الخطوة 1 ----------------
  Widget _stepPick(String name) {
    final f = _file;
    final types = [('vt_skills', 'vt_skills_sub'), ('vt_match', 'vt_match_sub'), ('vt_training', 'vt_training_sub')];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(context.t('choose_skills_video'), style: AppTheme.display(21)),
        Text(context.t('choose_skills_sub', {'name': name}), style: const TextStyle(color: AppColors.muted)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.successSoft,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.success, width: 1.4),
          ),
          child: Column(
            children: [
              InkWell(
                onTap: _pick,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(color: AppColors.greenDark, borderRadius: BorderRadius.circular(16)),
                  child: const Icon(Icons.upload_rounded, color: AppColors.gold, size: 28),
                ),
              ),
              const SizedBox(height: 10),
              Text(context.t('drop_here'), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              Text(context.t('upload_rules', {'mb': context.app.maxVideoMb}), textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
              const SizedBox(height: 12),
              if (_reading)
                Column(
                  children: [
                    const CircularProgressIndicator(color: AppColors.success),
                    const SizedBox(height: 8),
                    Text(context.t('vu_reading'), style: const TextStyle(color: AppColors.muted)),
                  ],
                )
              else if (f == null)
                AppButton(label: context.t('pick_demo_file'), style: BtnStyle.outline, expand: false, height: 42, onPressed: _pick)
              else ...[
                if (f.playable)
                  VideoBox(key: ValueKey(f.file.path), open: () => openPicked(f.file))
                else
                  DemoNotice(context.t('vu_unplayable'), icon: Icons.info_outline_rounded),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(14)),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: AppColors.successSoft, borderRadius: BorderRadius.circular(10)),
                        child: const Icon(Icons.video_file_outlined, color: AppColors.success),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(f.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                            Text(
                              '${f.length} · ${f.mb.toStringAsFixed(1)} ${context.t('mb')} · ${f.valid ? context.t('valid') : context.t('invalid')}',
                              style: TextStyle(color: f.valid ? AppColors.success : AppColors.danger, fontWeight: FontWeight.w700, fontSize: 12.5),
                            ),
                            for (final k in f.problems)
                              Text('• ${context.t(k, {'mb': f.maxMb})}', style: const TextStyle(color: AppColors.danger, fontSize: 12.5)),
                          ],
                        ),
                      ),
                      OutlinedButton(
                        onPressed: () => setState(() => _file = null),
                        style: OutlinedButton.styleFrom(shape: const StadiumBorder(), foregroundColor: AppColors.text),
                        child: Text(context.t('remove')),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        FieldLabel(context.t('video_type')),
        for (final t in types)
          ChoiceTile(
            title: context.t(t.$1),
            subtitle: context.t(t.$2),
            selected: _type == t.$1,
            onTap: () => setState(() => _type = t.$1),
          ),
        FieldLabel(
          context.t('optional_desc'),
          trailing: Text(context.t('chars_left', {'n': 100 - _desc.text.length}),
              style: const TextStyle(color: AppColors.muted, fontSize: 12, fontWeight: FontWeight.w700)),
        ),
        TextField(
          controller: _desc,
          maxLength: 100,
          maxLines: 3,
          decoration: InputDecoration(hintText: context.t('desc_hint')),
        ),
        _navButtons(nextLabel: context.t('next'), onNext: _canNext ? () => setState(() => _step = 1) : null),
      ],
    );
  }

  // ---------------- الخطوة 2 ----------------
  Widget _stepChecks() {
    final f = _file!;
    Widget auto(String k, bool ok) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Icon(ok ? Icons.check_circle_rounded : Icons.cancel_rounded, color: ok ? AppColors.success : AppColors.danger, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text(context.t(k, {'mb': f.maxMb}), style: const TextStyle(fontWeight: FontWeight.w700))),
            ],
          ),
        );
    // فحص تكمله الإدارة لأن هذا الجهاز لا يقرأ الصيغة
    Widget later(String k) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              const Icon(Icons.hourglass_top_rounded, color: AppColors.goldText, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text(context.t(k), style: const TextStyle(fontWeight: FontWeight.w700))),
            ],
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(context.t('up_s2'), style: AppTheme.display(21)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: AppColors.creamCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.t('auto_checks'), style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.muted)),
              const SizedBox(height: 10),
              if (f.playable) auto('chk_format', true) else later('chk_format_later'),
              auto('chk_size', f.validSize),
              if (f.seconds != null) auto('chk_duration', f.validDuration) else later('chk_duration_later'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(context.t('parent_confirms'), style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        for (final k in _checks.keys)
          CheckTile(value: _checks[k]!, onChanged: (v) => setState(() => _checks[k] = v), label: context.t('confirm_$k')),
        const SizedBox(height: 6),
        CheckTile(value: _consent, onChanged: (v) => setState(() => _consent = v), label: context.t('consent_publish')),
        _navButtons(nextLabel: context.t('next'), onNext: _canNext ? () => setState(() => _step = 2) : null),
      ],
    );
  }

  // ---------------- الخطوة 3 ----------------
  Widget _stepSubmit(String name) {
    final f = _file!;
    final timeline = [
      ('st_received', _submitted),
      ('st_review', false),
      ('st_published', false),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(context.t('up_s3'), style: AppTheme.display(21)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: AppColors.creamCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
          child: Column(
            children: [
              _kv(context.t('file'), f.name),
              _kv(context.t('video_type'), context.t(_type)),
              _kv(context.t('duration'), f.length),
              if (_desc.text.trim().isNotEmpty) _kv(context.t('optional_desc'), _desc.text.trim()),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (_submitted) ...[
          Text(context.t('status'), style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          for (var i = 0; i < timeline.length; i++)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    CircleAvatar(
                      radius: 13,
                      backgroundColor: timeline[i].$2 ? AppColors.success : (i == 1 ? AppColors.gold : AppColors.border),
                      child: Icon(
                        timeline[i].$2 ? Icons.check_rounded : (i == 1 ? Icons.hourglass_top_rounded : Icons.public_rounded),
                        size: 15,
                        color: AppColors.white,
                      ),
                    ),
                    if (i != timeline.length - 1) Container(width: 2, height: 26, color: AppColors.border),
                  ],
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(context.t(timeline[i].$1),
                        style: TextStyle(fontWeight: FontWeight.w800, color: i == 2 ? AppColors.muted : AppColors.text)),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 14),
          DemoNotice(context.t('upload_submitted_note', {'name': name}), icon: Icons.info_outline_rounded),
          const SizedBox(height: 14),
          if (context.app.cloud == null) AppButton(
            label: context.t('view_in_admin'),
            style: BtnStyle.gold,
            icon: Icons.admin_panel_settings_outlined,
            onPressed: () => Navigator.of(context).pushReplacementNamed(Routes.admin),
          ),
          const SizedBox(height: 10),
          AppButton(
            label: context.t('go_dashboard'),
            icon: Icons.dashboard_outlined,
            onPressed: () {
              final nav = Navigator.of(context);
              nav.popUntil((r) => r.isFirst);
              nav.pushNamed(Routes.dashboard);
            },
          ),
        ] else
          _navButtons(
            nextLabel: context.t('submit_for_review'),
            nextIcon: Icons.send_rounded,
            onNext: _sending ? null : () => _submit(f),
          ),
      ],
    );
  }

  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(k, style: const TextStyle(color: AppColors.muted)),
            const SizedBox(width: 12),
            Expanded(child: Text(v, textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w800))),
          ],
        ),
      );

  Widget _notAllowed() {
    const items = ['na_school', 'na_home', 'na_plate', 'na_contact', 'na_football'];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.dangerDark,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0x55FF8F87)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Color(0xFFFF8F87)),
              const SizedBox(width: 8),
              Text(context.t('not_allowed'), style: AppTheme.display(18, color: const Color(0xFFFF8F87))),
            ],
          ),
          const SizedBox(height: 12),
          for (final k in items)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(color: AppColors.white10, borderRadius: BorderRadius.circular(14)),
              child: Row(
                children: [
                  const Text('✕', style: TextStyle(color: Color(0xFFFF8F87), fontWeight: FontWeight.w900)),
                  const SizedBox(width: 10),
                  Expanded(child: Text(context.t(k), style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w700))),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
