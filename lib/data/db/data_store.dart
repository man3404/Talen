import 'dart:convert';

import '../models.dart';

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

/// ما يحتاجه التطبيق من أي قاعدة بيانات:
/// AppDatabase (SQLite محلية) أو CloudDatabase (Supabase)
abstract class DataStore {
  /// الاسم المعروض في لوحة الإدارة
  String get name;

  Future<void> resetDemo();
  Future<Map<String, int>> tableCounts();
  Future<LoadedData> loadAll();
  Future<void> setSetting(String key, String value);
  Future<void> insertPlayer(Player pl);
  Future<void> updatePlayer(Player pl);
  Future<void> deletePlayer(String id);
  Future<int> insertVideo(String playerId, PlayerVideo v);
  Future<void> deleteVideoRow(int id);
  Future<void> setVideoStatus(int id, VideoStatus status, {String reasonKey = '', String note = ''});

  /// سحب موافقة ولي الأمر أو إعادتها
  Future<void> setWithdrawn(String playerId, bool withdrawn);
  Future<void> markNoticesRead();
  Future<void> setSaved(String playerId, bool saved);
  Future<void> insertContactRequest(String playerId);
  Future<void> insertScoutRequest(ScoutRequest r);
  Future<void> setRequestStatus(String id, RequestStatus status);
  Future<int> insertNotice(AppNotice n);
  Future<int> insertApplication(ScoutApplication a);
  Future<void> saveApplicationReview(ScoutApplication a, {String note = ''});
  Future<void> insertVerification(GuardianVerification v);
  Future<void> deletePendingVerification(String playerId);
  Future<void> saveVerificationReview(GuardianVerification v, VerifyAudit audit);
  Future<void> insertParentAccount({
    required String fullName,
    required String relation,
    required String countryKey,
    required String accountLang,
    required String phone,
    required String email,
    required String childId,
  });
}

/// التحويل بين صفوف الجداول والنماذج (نفس الأعمدة في SQLite و Supabase)
class DbRows {
  DbRows._();

  static String now() => DateTime.now().toIso8601String();

  static Map<String, Object?> playerToRow(Player pl, String createdAt) => {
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

  /// الحقول التي يعدّلها ولي الأمر أو تتغير بعد التحقق
  static Map<String, Object?> playerChanges(Player pl) => {
        'first_name': pl.firstName,
        'age': pl.age,
        'position_key': pl.positionKey,
        'relation_key': pl.relationKey,
        'height_cm': pl.heightCm,
        'verified': pl.verified ? 1 : 0,
      };

  static int _int(Object? v, int fallback) => (v as num?)?.toInt() ?? fallback;

  static Player playerFromRow(Map<String, Object?> r, List<PlayerVideo> videos) => Player(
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
        publicListed: _int(r['public_listed'], 0) == 1,
        withdrawn: _int(r['withdrawn'], 0) == 1,
        videos: videos,
      );

  static Map<String, Object?> videoToRow(String playerId, PlayerVideo v, String createdAt) => {
        'player_id': playerId,
        'title_key': v.titleKey,
        'custom_title': v.customTitle,
        'duration': v.duration,
        'status': v.status.name,
        'highlight': v.highlight ? 1 : 0,
        'description': v.description,
        'source': v.source,
        'created_at': createdAt,
        // العمود يُنشئه 6_photos.sql، والفيديو هو القيمة الافتراضية
        if (v.isPhoto) 'kind': 'photo',
      };

  static PlayerVideo videoFromRow(Map<String, Object?> r) => PlayerVideo(
        id: _int(r['id'], 0),
        titleKey: r['title_key'] as String,
        customTitle: r['custom_title'] as String?,
        duration: (r['duration'] as String?) ?? '00:00',
        status: VideoStatus.values.asNameMap()[r['status']] ?? VideoStatus.pending,
        highlight: _int(r['highlight'], 0) == 1,
        description: r['description'] as String?,
        source: r['source'] as String?,
        reasonKey: (r['reason_key'] as String?) ?? '',
        isPhoto: r['kind'] == 'photo',
      );

  static Map<String, Object?> requestToRow(ScoutRequest r) => {
        'id': r.id,
        'player_id': r.playerId,
        'name': r.name,
        'type_key': r.typeKey,
        'country_key': r.countryKey,
        'date': r.date,
        'status': r.status.name,
      };

  static ScoutRequest requestFromRow(Map<String, Object?> r) => ScoutRequest(
        id: r['id'] as String,
        playerId: r['player_id'] as String?,
        name: r['name'] as String,
        typeKey: (r['type_key'] as String?) ?? 'scout_independent',
        countryKey: (r['country_key'] as String?) ?? 'c_other',
        date: (r['date'] as String?) ?? '',
        orgName: (r['org_name'] as String?) ?? '',
        scoutId: (r['scout_id'] as String?) ?? (r['name'] as String),
        status: RequestStatus.values.asNameMap()[r['status']] ?? RequestStatus.fresh,
      );

  static Map<String, Object?> noticeToRow(AppNotice n, String createdAt) => {
        'type': n.type.name,
        'title_key': n.titleKey,
        'body_key': n.bodyKey,
        'args': jsonEncode(n.args),
        'created_at': createdAt,
      };

  static AppNotice noticeFromRow(Map<String, Object?> r) {
    final raw = r['args'] as String?;
    final decoded = raw == null || raw.isEmpty ? const <String, dynamic>{} : jsonDecode(raw) as Map<String, dynamic>;
    return AppNotice(
      id: _int(r['id'], 0),
      type: NoticeType.values.asNameMap()[r['type']] ?? NoticeType.scoutRequest,
      titleKey: r['title_key'] as String,
      bodyKey: r['body_key'] as String,
      args: decoded.map((k, v) => MapEntry(k, '$v')),
      read: r['read_at'] != null,
      at: (r['created_at'] as String?) ?? '',
    );
  }

  static Map<String, Object?> applicationToRow(ScoutApplication a) => {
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

  static ScoutApplication applicationFromRow(Map<String, Object?> r) {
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
      userId: (r['user_id'] as String?) ?? '',
      reasonKey: (r['reason_key'] as String?) ?? '',
      validUntil: (r['valid_until'] as String?) ?? '',
    );
  }
}
