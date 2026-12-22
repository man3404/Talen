import 'dart:js_interop';

import 'package:image_picker/image_picker.dart' show XFile;
import 'package:video_player/video_player.dart';

const _cacheName = 'talent_scout_videos';

@JS('caches')
external _CacheStorage get _caches;

@JS('URL')
external _UrlApi get _url;

@JS('fetch')
external JSPromise<_Response> _fetch(JSString url);

extension type _CacheStorage._(JSObject _) implements JSObject {
  external JSPromise<_Cache> open(JSString name);
  external JSPromise<JSBoolean> delete(JSString name);
}

extension type _Cache._(JSObject _) implements JSObject {
  external JSPromise<JSAny?> put(JSString key, _Response response);
  external JSPromise<_Response?> match(JSString key);
  external JSPromise<JSBoolean> delete(JSString key);
}

extension type _Response._(JSObject _) implements JSObject {
  external JSPromise<JSObject> blob();
}

extension type _UrlApi._(JSObject _) implements JSObject {
  external JSString createObjectURL(JSObject blob);
}

Future<_Cache> _open() => _caches.open(_cacheName.toJS).toDart;

/// يحفظ المقطع في تخزين المتصفح ويعيد مفتاحه
Future<String> saveVideo(XFile file) async {
  final key = 'talent-video-${DateTime.now().microsecondsSinceEpoch}.mp4';
  final response = await _fetch(file.path.toJS).toDart;
  final cache = await _open();
  await cache.put(key.toJS, response).toDart;
  return key;
}

/// مشغّل للمقطع المختار قبل حفظه (المسار على الويب رابط blob:)
Future<VideoPlayerController> openPicked(XFile file) async => VideoPlayerController.networkUrl(Uri.parse(file.path));

/// مشغّل لمقطع محفوظ
Future<VideoPlayerController> openSaved(String source) async {
  final cache = await _open();
  final response = await cache.match(source.toJS).toDart;
  if (response == null) throw StateError('Video not found: $source');
  final blob = await response.blob().toDart;
  return VideoPlayerController.networkUrl(Uri.parse(_url.createObjectURL(blob).toDart));
}

Future<void> deleteVideo(String source) async {
  final cache = await _open();
  await cache.delete(source.toJS).toDart;
}

Future<void> clearVideos() async {
  await _caches.delete(_cacheName.toJS).toDart;
}
