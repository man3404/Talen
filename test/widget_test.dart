import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:talent_scout/core/strings.dart';
import 'package:talent_scout/core/strings_safety.dart';
import 'package:talent_scout/data/db/app_database.dart';
import 'package:talent_scout/data/fifa_content.dart';
import 'package:talent_scout/data/media_files.dart';
import 'package:talent_scout/data/models.dart';
import 'package:talent_scout/data/safety_models.dart';
import 'package:talent_scout/data/seed.dart';

void main() {
  test('every string has ar / en / fr', () {
    for (final e in [...kStrings.entries, ...kStringsSafety.entries]) {
      expect(e.value.length, 3, reason: e.key);
    }
  });

  test('seed data', () {
    final players = Seed.players();
    expect(players.where((p) => p.isChild).length, 2);
    expect(players.where((p) => p.featured).length, 4);
  });

  test('search filters survive saving', () {
    const f = SearchFilters(minAge: 13, positions: {'pos_mid'}, countryKey: 'c_ma', minHeight: 150);
    final copy = SearchFilters.fromMap(f.toMap());
    expect(Seed.players().where(copy.matches).map((p) => p.id), ['youssef']);
  });

  test('player codes are unique', () {
    final players = Seed.players();
    expect(players.map((p) => p.code).toSet().length, players.length);
  });

  test('FIFA sections match in every language', () {
    final shapes = {for (final l in ['ar', 'en', 'fr']) fifaSections(l).map((s) => s.bullets.length).join(',')};
    expect(shapes.length, 1);
  });

  test('every video format is accepted, other files are not', () {
    for (final name in ['a.mp4', 'a.MOV', 'a.mkv', 'a.avi', 'a.wmv', 'a.flv', 'a.webm', 'a.3gp', 'a.mts']) {
      expect(videoType(name, null)?.mime, startsWith('video/'), reason: name);
    }
    expect(videoType('clip.xyz', 'video/unknown'), isNotNull);
    expect(videoType('file.pdf', 'application/pdf'), isNull);
  });

  test('photos lose hidden data', () {
    final jpeg = [0xFF, 0xD8, 0xFF, 0xE1, 0, 8, ...'SECRET'.codeUnits, 0xFF, 0xDA, 0, 2, 1, 2, 3, 0xFF, 0xD9];
    final clean = stripJpeg(Uint8List.fromList(jpeg))!;
    expect(String.fromCharCodes(clean).contains('SECRET'), isFalse);
    expect(clean, [0xFF, 0xD8, 0xFF, 0xDA, 0, 2, 1, 2, 3, 0xFF, 0xD9]);
  });

  // يعمل على Windows / macOS / Linux (sqflite_common_ffi)
  test('SQLite: reset, insert, reload', () async {
    final db = await AppDatabase.open();
    await db.resetDemo();
    var data = await db.loadAll();
    expect(data.players.length, Seed.players().length);

    final id = await db.insertVideo('youssef', PlayerVideo(titleKey: 'vt_skills', duration: '01:18', status: VideoStatus.pending));
    await db.setVideoStatus(id, VideoStatus.approved);
    data = await db.loadAll();
    final youssef = data.players.firstWhere((p) => p.id == 'youssef');
    expect(youssef.videos.any((v) => v.id == id && v.status == VideoStatus.approved), isTrue);

    await db.resetDemo();
  });
}
