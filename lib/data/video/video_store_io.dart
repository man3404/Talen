import 'dart:io';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart' show XFile;
import 'package:path/path.dart' as p;
import 'package:video_player/video_player.dart';

import '../db/db_factory.dart';

Future<Directory> _folder() async {
  final factory = await initDatabaseFactory();
  return Directory(p.join(await factory.getDatabasesPath(), 'talent_videos')).create(recursive: true);
}

/// ينسخ المقطع إلى مجلد التطبيق ويعيد اسمه المحفوظ.
/// نحفظ الاسم فقط لأن مسار التطبيق قد يتغير بعد التحديث (iOS).
Future<String> saveVideo(XFile file) async {
  // نحتفظ بالامتداد الأصلي لأن بعض المشغّلات تعتمد عليه لمعرفة الصيغة
  var ext = p.extension(file.name);
  if (ext.isEmpty) ext = p.extension(file.path);
  if (ext.isEmpty) ext = '.mp4';
  final name = 'video_${DateTime.now().microsecondsSinceEpoch}$ext';
  await File(file.path).copy(p.join((await _folder()).path, name));
  return name;
}

/// مشغّل للمقطع المختار قبل حفظه
Future<VideoPlayerController> openPicked(XFile file) async => VideoPlayerController.file(File(file.path));

/// مشغّل لمقطع محفوظ
Future<VideoPlayerController> openSaved(String source) async =>
    VideoPlayerController.file(File(p.join((await _folder()).path, source)));

Future<String> savePhoto(Uint8List bytes, String ext) async {
  final name = 'photo_${DateTime.now().microsecondsSinceEpoch}.$ext';
  await File(p.join((await _folder()).path, name)).writeAsBytes(bytes, flush: true);
  return name;
}

Future<Uint8List> readPhoto(String source) async => File(p.join((await _folder()).path, source)).readAsBytes();

Future<void> deleteVideo(String source) async {
  final file = File(p.join((await _folder()).path, source));
  if (await file.exists()) await file.delete();
}

Future<void> clearVideos() async => (await _folder()).delete(recursive: true);
