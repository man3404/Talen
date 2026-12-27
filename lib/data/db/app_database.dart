import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:sqflite_common/sqlite_api.dart';

import '../models.dart';
import '../seed.dart';
import 'data_store.dart';
import 'db_factory.dart';

export 'data_store.dart';

/// قاعدة بيانات SQLite محلية (talent_scout.db)
class AppDatabase implements DataStore {
  AppDatabase._(this.db);

  final Database db;

  @override
  String get name => 'SQLite';

  static const fileName = 'talent_scout.db';
  static const _version = 6;

  static const tables = [
    'players',
    'videos',
    'scout_requests',
    'notices',
    'saved_players',
    'contact_requests',
    'scout_applications',
    'parent_accounts',
    'verification_requests',
    'verification_audit',
    'settings',
  ];

  static Future<AppDatabase> open() async {
    final factory = await initDatabaseFactory();
    final path = kIsWeb ? fileName : p.join(await factory.getDatabasesPath(), fileName);
    final db = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: _version,
        onCreate: (db, version) async {
          await _createTables(db);
          await _seed(db);
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          // الإصدار 2: صلة القرابة بالموهبة
          if (oldVersion < 2) {
            await db.execute("ALTER TABLE players ADD COLUMN relation_key TEXT DEFAULT 'rel_father'");
          }
          // الإصدار 3: تحقق ولي الأمر. الملفات القديمة تبقى ظاهرة إلا ما ينقصه إثبات الوصاية
          if (oldVersion < 3) {
            await db.execute('ALTER TABLE players ADD COLUMN verified INTEGER NOT NULL DEFAULT 1');
            await db.execute(
                "UPDATE players SET verified = 0 WHERE is_child = 1 AND relation_key NOT IN ('rel_father', 'rel_mother')");
            for (final s in _verificationTables) {
              await db.execute(s);
            }
            await _seedVerifications(db);
          }
          // الإصدار 4: ملف الفيديو الحقيقي
          if (oldVersion < 4) {
            await db.execute('ALTER TABLE videos ADD COLUMN source TEXT');
          }
          if (oldVersion < 5) await _addSafetyColumns(db);
          // الإصدار 6: صور اللاعب
          if (oldVersion < 6) await db.execute(_addKind);
        },
      ),
    );
    return AppDatabase._(db);
  }

  // ======================================================================
  // الجداول
  // ======================================================================
  static const _verificationTables = [
    '''CREATE TABLE verification_requests(
      id TEXT PRIMARY KEY,
      player_id TEXT,
      guardian_name TEXT NOT NULL,
      name_on_doc TEXT,
      relation_key TEXT,
      child_name TEXT,
      child_age INTEGER,
      position_key TEXT,
      city_key TEXT,
      country_key TEXT,
      email TEXT,
      phone TEXT,
      doc_type TEXT,
      has_proof INTEGER NOT NULL DEFAULT 0,
      video_seconds INTEGER,
      status TEXT NOT NULL,
      reason_key TEXT,
      note TEXT,
      created_at TEXT,
      reviewed_at TEXT,
      review_seconds INTEGER
    )''',
    '''CREATE TABLE verification_audit(
      id TEXT PRIMARY KEY,
      request_id TEXT NOT NULL,
      approved INTEGER NOT NULL,
      reason_key TEXT,
      at TEXT
    )''',
  ];

  static const _addKind = "ALTER TABLE videos ADD COLUMN kind TEXT NOT NULL DEFAULT 'video'";

  /// الإصدار 5: سحب الموافقة، أسباب الرفض، التنبيهات المقروءة، مدة توثيق الكشّاف
  static Future<void> _addSafetyColumns(DatabaseExecutor db) async {
    for (final s in const [
      'ALTER TABLE players ADD COLUMN withdrawn INTEGER NOT NULL DEFAULT 0',
      "ALTER TABLE videos ADD COLUMN reason_key TEXT DEFAULT ''",
      'ALTER TABLE notices ADD COLUMN read_at TEXT',
      "ALTER TABLE scout_applications ADD COLUMN reason_key TEXT DEFAULT ''",
      'ALTER TABLE scout_applications ADD COLUMN valid_until TEXT',
    ]) {
      await db.execute(s);
    }
  }

  static Future<void> _createTables(DatabaseExecutor db) async {
    const statements = [
      '''CREATE TABLE players(
        id TEXT PRIMARY KEY,
        first_name TEXT NOT NULL,
        age INTEGER NOT NULL,
        position_key TEXT NOT NULL,
        secondary_position_key TEXT,
        city_key TEXT,
        country_key TEXT,
        foot_key TEXT,
        jersey INTEGER,
        height_cm INTEGER,
        weight_kg INTEGER,
        club_key TEXT,
        years_playing INTEGER,
        vision INTEGER,
        pass INTEGER,
        dribble INTEGER,
        color INTEGER,
        is_child INTEGER NOT NULL DEFAULT 0,
        featured INTEGER NOT NULL DEFAULT 0,
        relation_key TEXT DEFAULT 'rel_father',
        verified INTEGER NOT NULL DEFAULT 1,
        created_at TEXT
      )''',
      '''CREATE TABLE videos(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        player_id TEXT NOT NULL,
        title_key TEXT NOT NULL,
        custom_title TEXT,
        duration TEXT,
        status TEXT NOT NULL,
        highlight INTEGER NOT NULL DEFAULT 0,
        description TEXT,
        source TEXT,
        created_at TEXT
      )''',
      'CREATE INDEX idx_videos_player ON videos(player_id)',
      '''CREATE TABLE scout_requests(
        id TEXT PRIMARY KEY,
        player_id TEXT,
        name TEXT NOT NULL,
        type_key TEXT,
        country_key TEXT,
        date TEXT,
        status TEXT NOT NULL
      )''',
      '''CREATE TABLE notices(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL,
        title_key TEXT NOT NULL,
        body_key TEXT NOT NULL,
        args TEXT,
        created_at TEXT
      )''',
      'CREATE TABLE saved_players(player_id TEXT PRIMARY KEY, created_at TEXT)',
      'CREATE TABLE contact_requests(player_id TEXT PRIMARY KEY, created_at TEXT)',
      '''CREATE TABLE scout_applications(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        full_name TEXT NOT NULL,
        nationality TEXT,
        country_key TEXT,
        city TEXT,
        phone TEXT,
        email TEXT,
        scout_type TEXT,
        org_name TEXT,
        experience INTEGER,
        regions TEXT,
        website TEXT,
        status TEXT NOT NULL,
        created_at TEXT
      )''',
      // لا تُحفظ كلمات المرور في هذه النسخة التجريبية
      '''CREATE TABLE parent_accounts(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        full_name TEXT NOT NULL,
        relation TEXT,
        country_key TEXT,
        account_lang TEXT,
        phone TEXT,
        email TEXT,
        child_id TEXT,
        created_at TEXT
      )''',
      'CREATE TABLE settings(key TEXT PRIMARY KEY, value TEXT)',
    ];
    for (final s in [...statements, ..._verificationTables]) {
      await db.execute(s);
    }
    await _addSafetyColumns(db);
    await db.execute(_addKind);
  }

  static Future<void> _seed(DatabaseExecutor db) async {
    final now = DbRows.now();
    for (final pl in Seed.players()) {
      await db.insert('players', DbRows.playerToRow(pl, now));
      for (final v in pl.videos) {
        await db.insert('videos', DbRows.videoToRow(pl.id, v, now));
      }
    }
    // تُعرض الطلبات والتنبيهات بالأحدث أولاً (rowid تنازلي) لذا نكتبها معكوسة
    for (final r in Seed.requests().reversed) {
      await db.insert('scout_requests', DbRows.requestToRow(r));
    }
    for (final n in Seed.notices().reversed) {
      await db.insert('notices', DbRows.noticeToRow(n, now));
    }
    for (final a in Seed.applications()) {
      await db.insert('scout_applications', DbRows.applicationToRow(a));
    }
    await _seedVerifications(db);
  }

  static Future<void> _seedVerifications(DatabaseExecutor db) async {
    for (final v in Seed.verifications().reversed) {
      await db.insert('verification_requests', v.toMap());
    }
    for (final a in Seed.verifyAudits().reversed) {
      await db.insert('verification_audit', a.toMap());
    }
  }

  /// يحذف كل البيانات ويعيد البيانات التجريبية الأصلية
  @override
  Future<void> resetDemo() async {
    await db.transaction((txn) async {
      for (final t in tables) {
        await txn.delete(t);
      }
      await txn.execute("DELETE FROM sqlite_sequence WHERE name IN ('videos','notices','scout_applications','parent_accounts')");
      await _seed(txn);
    });
  }

  /// عدد السجلات في كل جدول (لوحة الإدارة)
  @override
  Future<Map<String, int>> tableCounts() async {
    final result = <String, int>{};
    for (final t in tables) {
      final rows = await db.rawQuery('SELECT COUNT(*) AS c FROM $t');
      result[t] = (rows.first['c'] as num?)?.toInt() ?? 0;
    }
    return result;
  }

  // ======================================================================
  // القراءة
  // ======================================================================
  @override
  Future<LoadedData> loadAll() async {
    final playerRows = await db.query('players', orderBy: 'rowid');
    final videoRows = await db.query('videos', orderBy: 'id');

    final videosByPlayer = <String, List<PlayerVideo>>{};
    for (final r in videoRows) {
      videosByPlayer.putIfAbsent(r['player_id'] as String, () => []).add(DbRows.videoFromRow(r));
    }
    final players = [for (final r in playerRows) DbRows.playerFromRow(r, videosByPlayer[r['id']] ?? [])];

    final requests = [for (final r in await db.query('scout_requests', orderBy: 'rowid DESC')) DbRows.requestFromRow(r)];
    final notices = [for (final r in await db.query('notices', orderBy: 'id DESC')) DbRows.noticeFromRow(r)];
    final saved = {for (final r in await db.query('saved_players')) r['player_id'] as String};
    final contacted = {for (final r in await db.query('contact_requests')) r['player_id'] as String};
    final applications = [for (final r in await db.query('scout_applications', orderBy: 'id DESC')) DbRows.applicationFromRow(r)];
    final settings = {for (final r in await db.query('settings')) (r['key'] as String): (r['value'] as String?) ?? ''};

    final verifications = [
      for (final r in await db.query('verification_requests', orderBy: 'rowid DESC')) GuardianVerification.fromMap(r)
    ];
    final verifyAudits = [
      for (final r in await db.query('verification_audit', orderBy: 'rowid DESC')) VerifyAudit.fromMap(r)
    ];

    return (
      players: players,
      requests: requests,
      notices: notices,
      saved: saved,
      contacted: contacted,
      applications: applications,
      settings: settings,
      verifications: verifications,
      verifyAudits: verifyAudits,
    );
  }

  // ======================================================================
  // الكتابة
  // ======================================================================
  @override
  Future<void> setSetting(String key, String value) =>
      db.insert('settings', {'key': key, 'value': value}, conflictAlgorithm: ConflictAlgorithm.replace);

  @override
  Future<void> insertPlayer(Player pl) => db.insert('players', DbRows.playerToRow(pl, DbRows.now()));

  @override
  Future<void> updatePlayer(Player pl) =>
      db.update('players', DbRows.playerChanges(pl), where: 'id = ?', whereArgs: [pl.id]);

  @override
  Future<void> deletePlayer(String id) async {
    await db.transaction((txn) async {
      await txn.delete('videos', where: 'player_id = ?', whereArgs: [id]);
      await txn.delete('saved_players', where: 'player_id = ?', whereArgs: [id]);
      await txn.delete('contact_requests', where: 'player_id = ?', whereArgs: [id]);
      await txn.delete('scout_requests', where: 'player_id = ?', whereArgs: [id]);
      await txn.delete('verification_requests', where: 'player_id = ?', whereArgs: [id]);
      await txn.delete('players', where: 'id = ?', whereArgs: [id]);
    });
  }

  @override
  Future<int> insertVideo(String playerId, PlayerVideo v) => db.insert('videos', DbRows.videoToRow(playerId, v, DbRows.now()));

  @override
  Future<void> deleteVideoRow(int id) => db.delete('videos', where: 'id = ?', whereArgs: [id]);

  @override
  Future<void> setVideoStatus(int id, VideoStatus status, {String reasonKey = '', String note = ''}) =>
      db.update('videos', {'status': status.name, 'reason_key': reasonKey}, where: 'id = ?', whereArgs: [id]);

  @override
  Future<void> setWithdrawn(String playerId, bool withdrawn) async {
    await db.update('players', {'withdrawn': withdrawn ? 1 : 0}, where: 'id = ?', whereArgs: [playerId]);
    if (withdrawn) {
      await db.update('scout_requests', {'status': RequestStatus.rejected.name}, where: 'player_id = ?', whereArgs: [playerId]);
    }
  }

  @override
  Future<void> markNoticesRead() => db.update('notices', {'read_at': DbRows.now()}, where: 'read_at IS NULL');

  @override
  Future<void> setSaved(String playerId, bool saved) async {
    if (saved) {
      await db.insert('saved_players', {'player_id': playerId, 'created_at': DbRows.now()}, conflictAlgorithm: ConflictAlgorithm.replace);
    } else {
      await db.delete('saved_players', where: 'player_id = ?', whereArgs: [playerId]);
    }
  }

  @override
  Future<void> insertContactRequest(String playerId) =>
      db.insert('contact_requests', {'player_id': playerId, 'created_at': DbRows.now()}, conflictAlgorithm: ConflictAlgorithm.replace);

  @override
  Future<void> insertScoutRequest(ScoutRequest r) => db.insert('scout_requests', DbRows.requestToRow(r));

  @override
  Future<void> setRequestStatus(String id, RequestStatus status) =>
      db.update('scout_requests', {'status': status.name}, where: 'id = ?', whereArgs: [id]);

  @override
  Future<int> insertNotice(AppNotice n) => db.insert('notices', DbRows.noticeToRow(n, DbRows.now()));

  @override
  Future<int> insertApplication(ScoutApplication a) => db.insert('scout_applications', DbRows.applicationToRow(a));

  @override
  Future<void> saveApplicationReview(ScoutApplication a, {String note = ''}) => db.update(
        'scout_applications',
        {'status': a.status.name, 'reason_key': a.reasonKey, 'valid_until': a.validUntil},
        where: 'id = ?',
        whereArgs: [a.id],
      );

  // ---------------- تحقق ولي الأمر ----------------
  @override
  Future<void> insertVerification(GuardianVerification v) => db.insert('verification_requests', v.toMap());

  @override
  Future<void> deletePendingVerification(String playerId) =>
      db.delete('verification_requests', where: 'player_id = ? AND status = ?', whereArgs: [playerId, AppStatus.pending.name]);

  /// يحفظ القرار وسطر التدقيق وحالة ملف الطفل معاً
  @override
  Future<void> saveVerificationReview(GuardianVerification v, VerifyAudit audit) => db.transaction((txn) async {
        await txn.update('verification_requests', v.toMap(), where: 'id = ?', whereArgs: [v.id]);
        await txn.insert('verification_audit', audit.toMap());
        if (v.playerId != null && v.status == AppStatus.approved) {
          await txn.update('players', {'verified': 1}, where: 'id = ?', whereArgs: [v.playerId]);
        }
      });

  @override
  Future<void> insertParentAccount({
    required String fullName,
    required String relation,
    required String countryKey,
    required String accountLang,
    required String phone,
    required String email,
    required String childId,
  }) =>
      db.insert('parent_accounts', {
        'full_name': fullName,
        'relation': relation,
        'country_key': countryKey,
        'account_lang': accountLang,
        'phone': phone,
        'email': email,
        'child_id': childId,
        'created_at': DbRows.now(),
      });
}
