import 'dart:typed_data';
import 'dart:ui' as ui;

/// صيغ الفيديو المعروفة ونوع كل منها.
/// أي امتداد آخر يُقبل إذا عرّفه الجهاز نفسه كفيديو.
const _videoTypes = {
  'mp4': 'video/mp4',
  'm4v': 'video/mp4',
  'mov': 'video/quicktime',
  'qt': 'video/quicktime',
  'webm': 'video/webm',
  'mkv': 'video/x-matroska',
  'avi': 'video/x-msvideo',
  'divx': 'video/x-msvideo',
  'wmv': 'video/x-ms-wmv',
  'asf': 'video/x-ms-asf',
  'flv': 'video/x-flv',
  'f4v': 'video/mp4',
  '3gp': 'video/3gpp',
  '3g2': 'video/3gpp2',
  'mpg': 'video/mpeg',
  'mpeg': 'video/mpeg',
  'mpe': 'video/mpeg',
  'm2v': 'video/mpeg',
  'vob': 'video/mpeg',
  'ts': 'video/mp2t',
  'mts': 'video/mp2t',
  'm2ts': 'video/mp2t',
  'ogv': 'video/ogg',
  'ogg': 'video/ogg',
  'mxf': 'video/mxf',
  'rm': 'video/x-realvideo',
  'rmvb': 'video/x-realvideo',
  'hevc': 'video/hevc',
};

String _ext(String name) {
  final ext = name.contains('.') ? name.split('.').last.toLowerCase() : '';
  return RegExp(r'^[a-z0-9]{1,5}$').hasMatch(ext) ? ext : '';
}

/// امتداد الفيديو ونوعه، أو null إذا لم يكن الملف فيديو
({String ext, String mime})? videoType(String name, String? mime) {
  final ext = _ext(name);
  final known = _videoTypes[ext];
  if (known != null) return (ext: ext, mime: known);
  if (mime != null && mime.startsWith('video/')) {
    // بعض الأجهزة تعطي الملف اسماً بلا امتداد
    for (final e in _videoTypes.entries) {
      if (e.value == mime) return (ext: e.key, mime: mime);
    }
    return (ext: ext.isEmpty ? 'mp4' : ext, mime: mime);
  }
  // على الجوال قد لا يصل الاسم ولا النوع، والمعرض لا يعرض إلا فيديوهات
  return ext.isEmpty && mime == null ? (ext: 'mp4', mime: 'video/mp4') : null;
}

/// صورة جاهزة للرفع: بلا موقع GPS ولا بيانات جهاز
typedef CleanPhoto = ({Uint8List bytes, String ext});

const _maxSide = 1600;

/// يقبل أي صيغة يستطيع الجهاز قراءتها، ويحذف البيانات المخفية داخل الملف.
/// يرمي استثناء إذا لم يكن الملف صورة مقروءة.
Future<CleanPhoto> cleanPhoto(Uint8List bytes) async {
  final jpeg = stripJpeg(bytes);
  if (jpeg != null) {
    // تأكيد أن الملف ما زال يُفتح بعد التنظيف
    (await _decode(jpeg)).dispose();
    return (bytes: jpeg, ext: 'jpg');
  }
  // PNG وWEBP وGIF وHEIC وغيرها: نرسم الصورة من جديد، فلا يبقى إلا النقاط
  final image = await _decode(bytes);
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final png = data == null ? null : Uint8List.sublistView(data);
    if (png == null || png.length < 8 || png[0] != 0x89 || png[1] != 0x50) throw StateError('PNG encoding failed');
    return (bytes: png, ext: 'png');
  } finally {
    image.dispose();
  }
}

Future<ui.Image> _decode(Uint8List bytes) async {
  final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
  final codec = await ui.instantiateImageCodecWithSize(buffer, getTargetSize: (w, h) {
    final side = w > h ? w : h;
    if (side <= _maxSide) return const ui.TargetImageSize();
    return w > h ? const ui.TargetImageSize(width: _maxSide) : const ui.TargetImageSize(height: _maxSide);
  });
  try {
    return (await codec.getNextFrame()).image;
  } finally {
    codec.dispose();
  }
}

/// يعيد نسخة JPEG بلا EXIF وXMP وتعليقات، أو null إذا لم يكن الملف JPEG سليماً.
/// يبقى منها اتجاه الصورة فقط، حتى لا تظهر مقلوبة.
Uint8List? stripJpeg(Uint8List b) {
  if (b.length < 4 || b[0] != 0xFF || b[1] != 0xD8) return null;
  final body = BytesBuilder();
  int? turn;
  var i = 2;
  while (true) {
    if (i + 1 >= b.length || b[i] != 0xFF) return null;
    final marker = b[i + 1];
    if (marker == 0xFF) {
      i++; // حشو
      continue;
    }
    if (marker == 0xD9) break; // النهاية، وما بعدها (مثل الصور المتحركة) لا يُنسخ
    if (i + 3 >= b.length) return null;
    final end = i + 2 + (b[i + 2] << 8 | b[i + 3]);
    if (end > b.length || end < i + 4) return null;
    final segment = Uint8List.sublistView(b, i, end);
    if (marker == 0xE1) turn ??= _orientation(segment);
    // APP0 وملف الألوان ICC وAdobe تؤثر في شكل الصورة. بقية APPn والتعليقات بيانات مخفية
    final hidden = marker == 0xFE || (marker >= 0xE1 && marker <= 0xEF && marker != 0xEE && !_isIcc(marker, segment));
    if (!hidden) body.add(segment);
    i = end;
    if (marker != 0xDA) continue;
    // نقاط الصورة حتى العلامة التالية
    final start = i;
    while (i + 1 < b.length && !(b[i] == 0xFF && b[i + 1] != 0 && b[i + 1] != 0xFF && (b[i + 1] < 0xD0 || b[i + 1] > 0xD7))) {
      i++;
    }
    if (i + 1 >= b.length) return null;
    body.add(Uint8List.sublistView(b, start, i));
  }
  final out = BytesBuilder()..add(const [0xFF, 0xD8]);
  if (turn != null && turn > 1 && turn <= 8) {
    out.add([0xFF, 0xE1, 0, 34, ...'Exif'.codeUnits, 0, 0, 0x4D, 0x4D, 0, 42, 0, 0, 0, 8]);
    out.add([0, 1, 0x01, 0x12, 0, 3, 0, 0, 0, 1, 0, turn, 0, 0, 0, 0, 0, 0]);
  }
  out
    ..add(body.takeBytes())
    ..add(const [0xFF, 0xD9]);
  return out.takeBytes();
}

bool _isIcc(int marker, Uint8List s) =>
    marker == 0xE2 && s.length > 15 && String.fromCharCodes(s.sublist(4, 15)) == 'ICC_PROFILE';

/// قيمة الاتجاه (1–8) من مقطع EXIF
int? _orientation(Uint8List s) {
  if (s.length < 18 || String.fromCharCodes(s.sublist(4, 8)) != 'Exif') return null;
  final d = ByteData.sublistView(s, 10);
  final e = d.getUint8(0) == 0x49 ? Endian.little : Endian.big;
  try {
    final ifd = d.getUint32(4, e);
    final n = d.getUint16(ifd, e);
    for (var k = 0; k < n; k++) {
      final at = ifd + 2 + k * 12;
      if (d.getUint16(at, e) == 0x0112) return d.getUint16(at + 8, e);
    }
  } on RangeError {
    return null;
  }
  return null;
}
