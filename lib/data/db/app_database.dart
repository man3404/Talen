import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:sqflite_common/sqlite_api.dart';

import '../models.dart';
import '../seed.dart';
import 'db_factory.dart';

/// كل البيانات المحمّلة من قاعدة البيانات دفعة واحدة
typedef LoadedData = ({
  List<Player> players,
  List<ScoutRequest> requests,
  List<AppNotice> notices,
  Set<String> saved,
  Set<String> contacted,
  List<ScoutApplication> applications,
  Map<String, String> settings,
  List<GuardianVerification> verifications,
  List<VerifyAudit> verifyAudits,
});

/// قاعدة بيانات SQLite محلية (talent_scout.db)
class AppDatabase {
  AppDatabase._(this.db);

  final Database db;

  static const fileName = 'talent_scout.db';
  static const _version = 4;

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
  }

  static Future<void> _seed(DatabaseExecutor db) async {
    final now = _now();
    for (final pl in Seed.players()) {
      await db.insert('players', _playerToRow(pl, now));
      for (final v in pl.videos) {
        await db.insert('videos', _videoToRow(pl.id, v, now));
      }
    }
    // تُعرض الطلبات والتنبيهات بالأحدث أولاً (rowid تنازلي) لذا نكتبها معكوسة
    for (final r in Seed.requests().reversed) {
      await db.insert('scout_requests', _requestToRow(r));
    }
    for (final n in Seed.notices().reversed) {
      await db.insert('notices', _noticeToRow(n, now));
    }
    for (final a in Seed.applications()) {
      await db.insert('scout_applications', _applicationToRow(a));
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
  Future<LoadedData> loadAll() async {
    final playerRows = await db.query('players', orderBy: 'rowid');
    final videoRows = await db.query('videos', orderBy: 'id');

    final videosByPlayer = <String, List<PlayerVideo>>{};
    for (final r in videoRows) {
      videosByPlayer.putIfAbsent(r['player_id'] as String, () => []).add(_videoFromRow(r));
    }
    final players = [for (final r in playerRows) _playerFromRow(r, videosByPlayer[r['id']] ?? [])];

    final requests = [for (final r in await db.query('scout_requests', orderBy: 'rowid DESC')) _requestFromRow(r)];
    final notices = [for (final r in await db.query('notices', orderBy: 'id DESC')) _noticeFromRow(r)];
    final saved = {for (final r in await db.query('saved_players')) r['player_id'] as String};
    final contacted = {for (final r in await db.query('contact_requests')) r['player_id'] as String};
    final applications = [for (final r in await db.query('scout_applications', orderBy: 'id DESC')) _applicationFromRow(r)];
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
  Future<void> setSetting(String key, String value) =>
      db.insert('settings', {'key': key, 'value': value}, conflictAlgorithm: ConflictAlgorithm.replace);

  Future<void> insertPlayer(Player pl) => db.insert('players', _playerToRow(pl, _now()));

  Future<void> updatePlayer(Player pl) =>
      db.update('players', {'first_name': pl.firstName, 'age': pl.age, 'position_key': pl.positionKey, 'relation_key': pl.relationKey, 'verified': pl.verified ? 1 : 0}, where: 'id = ?', whereArgs: [pl.id]);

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

  Future<int> insertVideo(String playerId, PlayerVideo v) => db.insert('videos', _videoToRow(playerId, v, _now()));

  Future<void> setVideoStatus(int id, VideoStatus status) =>
      db.update('videos', {'status': status.name}, where: 'id = ?', whereArgs: [id]);

  Future<void> setSaved(String playerId, bool saved) async {
    if (saved) {
      await db.insert('saved_players', {'player_id': playerId, 'created_at': _now()}, conflictAlgorithm: ConflictAlgorithm.replace);
    } else {
      await db.delete('saved_players', where: 'player_id = ?', whereArgs: [playerId]);
    }
  }

  Future<void> insertContactRequest(String playerId) =>
      db.insert('contact_requests', {'player_id': playerId, 'created_at': _now()}, conflictAlgorithm: ConflictAlgorithm.replace);

  Future<void> insertScoutRequest(ScoutRequest r) => db.insert('scout_requests', _requestToRow(r));

  Future<void> setRequestStatus(String id, RequestStatus status) =>
      db.update('scout_requests', {'status': status.name}, where: 'id = ?', whereArgs: [id]);

  Future<int> insertNotice(AppNotice n) => db.insert('notices', _noticeToRow(n, _now()));

  Future<int> insertApplication(ScoutApplication a) => db.insert('scout_applications', _applicationToRow(a));

  Future<void> setApplicationStatus(int id, AppStatus status) =>
      db.update('scout_applications', {'status': status.name}, where: 'id = ?', whereArgs: [id]);

  // ---------------- تحقق ولي الأمر ----------------
  Future<void> insertVerification(GuardianVerification v) => db.insert('verification_requests', v.toMap());

  Future<void> deletePendingVerification(String playerId) =>
      db.delete('verification_requests', where: 'player_id = ? AND status = ?', whereArgs: [playerId, AppStatus.pending.name]);

  /// يحفظ القرار وسطر التدقيق وحالة ملف الطفل معاً
  Future<void> saveVerificationReview(GuardianVerification v, VerifyAudit audit) => db.transaction((txn) async {
        await txn.update('verification_requests', v.toMap(), where: 'id = ?', whereArgs: [v.id]);
        await txn.insert('verification_audit', audit.toMap());
        if (v.playerId != null && v.status == AppStatus.approved) {
          await txn.update('players', {'verified': 1}, where: 'id = ?', whereArgs: [v.playerId]);
        }
      });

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
        'created_at': _now(),
      });

  // ======================================================================
  // التحويل بين الصفوف والنماذج
  // ======================================================================
  static String _now() => DateTime.now().toIso8601String();

  static Map<String, Object?> _playerToRow(Player pl, String createdAt) => {
        'id': pl.id,
        'first_name': pl.firstName,
        'age': pl.age,
        'position_key': pl.positionKey,
        'secondary_position_key': pl.secondaryPositionKey,
        'city_key': pl.cityKey,
        'country_key': pl.countryKey,
        'foot_key': pl.footKey,
        'jersey': pl.jersey,
        'height_cm': pl.heightCm,
        'weight_kg': pl.weightKg,
        'club_key': pl.clubKey,
        'years_playing': pl.yearsPlaying,
        'vision': pl.vision,
        'pass': pl.pass,
        'dribble': pl.dribble,
        'color': pl.colorValue,
        'is_child': pl.isChild ? 1 : 0,
        'featured': pl.featured ? 1 : 0,
        'relation_key': pl.relationKey,
        'verified': pl.verified ? 1 : 0,
        'created_at': createdAt,
      };

  static int _int(Object? v, int fallback) => (v as num?)?.toInt() ?? fallback;

  static Player _playerFromRow(Map<String, Object?> r, List<PlayerVideo> videos) => Player(
        id: r['id'] as String,
        firstName: r['first_name'] as String,
        age: _int(r['age'], 12),
        positionKey: r['position_key'] as String,
        secondaryPositionKey: (r['secondary_position_key'] as String?) ?? 'pos_am',
        cityKey: (r['city_key'] as String?) ?? 'city_unknown',
        countryKey: (r['country_key'] as String?) ?? 'c_other',
        footKey: (r['foot_key'] as String?) ?? 'foot_right',
        jersey: _int(r['jersey'], 8),
        heightCm: _int(r['height_cm'], 160),
        weightKg: _int(r['weight_kg'], 48),
        clubKey: (r['club_key'] as String?) ?? 'no_club',
        yearsPlaying: _int(r['years_playing'], 1),
        vision: _int(r['vision'], 85),
        pass: _int(r['pass'], 85),
        dribble: _int(r['dribble'], 85),
        colorValue: _int(r['color'], 0xFF13563D),
        isChild: _int(r['is_child'], 0) == 1,
        featured: _int(r['featured'], 0) == 1,
        relationKey: (r['relation_key'] as String?) ?? 'rel_father',
        verified: _int(r['verified'], 1) == 1,
        videos: videos,
      );

  static Map<String, Object?> _videoToRow(String playerId, PlayerVideo v, String createdAt) => {
        'player_id': playerId,
        'title_key': v.titleKey,
        'custom_title': v.customTitle,
        'duration': v.duration,
        'status': v.status.name,
        'highlight': v.highlight ? 1 : 0,
        'description': v.description,
        'source': v.source,
        'created_at': createdAt,
      };

  static PlayerVideo _videoFromRow(Map<String, Object?> r) => PlayerVideo(
        id: _int(r['id'], 0),
        titleKey: r['title_key'] as String,
        customTitle: r['custom_title'] as String?,
        duration: (r['duration'] as String?) ?? '00:00',
        status: VideoStatus.values.asNameMap()[r['status']] ?? VideoStatus.pending,
        highlight: _int(r['highlight'], 0) == 1,
        description: r['description'] as String?,
        source: r['source'] as String?,
      );

  static Map<String, Object?> _requestToRow(ScoutRequest r) => {
        'id': r.id,
        'player_id': r.playerId,
        'name': r.name,
        'type_key': r.typeKey,
        'country_key': r.countryKey,
        'date': r.date,
        'status': r.status.name,
      };

  static ScoutRequest _requestFromRow(Map<String, Object?> r) => ScoutRequest(
        id: r['id'] as String,
        playerId: r['player_id'] as String?,
        name: r['name'] as String,
        typeKey: (r['type_key'] as String?) ?? 'scout_independent',
        countryKey: (r['country_key'] as String?) ?? 'c_other',
        date: (r['date'] as String?) ?? '',
        status: RequestStatus.values.asNameMap()[r['status']] ?? RequestStatus.fresh,
      );

  static Map<String, Object?> _noticeToRow(AppNotice n, String createdAt) => {
        'type': n.type.name,
        'title_key': n.titleKey,
        'body_key': n.bodyKey,
        'args': jsonEncode(n.args),
        'created_at': createdAt,
      };

  static AppNotice _noticeFromRow(Map<String, Object?> r) {
    final raw = r['args'] as String?;
    final decoded = raw == null || raw.isEmpty ? const <String, dynamic>{} : jsonDecode(raw) as Map<String, dynamic>;
    return AppNotice(
      id: _int(r['id'], 0),
      type: NoticeType.values.asNameMap()[r['type']] ?? NoticeType.scoutRequest,
      titleKey: r['title_key'] as String,
      bodyKey: r['body_key'] as String,
      args: decoded.map((k, v) => MapEntry(k, '$v')),
    );
  }

  static Map<String, Object?> _applicationToRow(ScoutApplication a) => {
        'full_name': a.fullName,
        'nationality': a.nationality,
        'country_key': a.countryKey,
        'city': a.city,
        'phone': a.phone,
        'email': a.email,
        'scout_type': a.scoutType,
        'org_name': a.orgName,
        'experience': a.experience,
        'regions': a.regions.join(','),
        'website': a.website,
        'status': a.status.name,
        'created_at': a.createdAt,
      };

  static ScoutApplication _applicationFromRow(Map<String, Object?> r) {
    final regions = (r['regions'] as String?) ?? '';
    return ScoutApplication(
      id: _int(r['id'], 0),
      fullName: r['full_name'] as String,
      nationality: (r['nationality'] as String?) ?? '',
      countryKey: (r['country_key'] as String?) ?? 'c_other',
      city: (r['city'] as String?) ?? '',
      phone: (r['phone'] as String?) ?? '',
      email: (r['email'] as String?) ?? '',
      scoutType: (r['scout_type'] as String?) ?? 'scout_independent',
      orgName: (r['org_name'] as String?) ?? '',
      experience: _int(r['experience'], 0),
      regions: regions.isEmpty ? const [] : regions.split(','),
      website: (r['website'] as String?) ?? '',
      status: AppStatus.values.asNameMap()[r['status']] ?? AppStatus.pending,
      createdAt: (r['created_at'] as String?) ?? '',
    );
  }
}
