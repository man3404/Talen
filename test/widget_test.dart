import 'package:flutter_test/flutter_test.dart';
import 'package:talent_scout/core/strings.dart';
import 'package:talent_scout/data/db/app_database.dart';
import 'package:talent_scout/data/models.dart';
import 'package:talent_scout/data/seed.dart';

void main() {
  test('every string has ar / en / fr', () {
    for (final e in kStrings.entries) {
      expect(e.value.length, 3, reason: e.key);
    }
  });

  test('seed data', () {
    final players = Seed.players();
    expect(players.where((p) => p.isChild).length, 2);
    expect(players.where((p) => p.featured).length, 4);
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
