import 'models.dart';

/// تحويل النماذج إلى JSON وبالعكس — يُستخدم للحفظ في تخزين المتصفح (نسخة الويب)
class JsonCodecs {
  JsonCodecs._();

  static int _i(Object? v, int fallback) => (v as num?)?.toInt() ?? fallback;
  static String? _s(Object? v) => v as String?;

  static Map<String, Object?> player(Player p) => {
        'id': p.id,
        'firstName': p.firstName,
        'age': p.age,
        'positionKey': p.positionKey,
        'secondaryPositionKey': p.secondaryPositionKey,
        'cityKey': p.cityKey,
        'countryKey': p.countryKey,
        'footKey': p.footKey,
        'jersey': p.jersey,
        'heightCm': p.heightCm,
        'weightKg': p.weightKg,
        'clubKey': p.clubKey,
        'yearsPlaying': p.yearsPlaying,
        'vision': p.vision,
        'pass': p.pass,
        'dribble': p.dribble,
        'color': p.colorValue,
        'isChild': p.isChild,
        'featured': p.featured,
        'relationKey': p.relationKey,
        'verified': p.verified,
        'withdrawn': p.withdrawn,
        'videos': [for (final v in p.videos) video(v)],
      };

  static Player playerFrom(Map<String, dynamic> j) => Player(
        id: j['id'] as String,
        firstName: j['firstName'] as String,
        age: _i(j['age'], 12),
        positionKey: j['positionKey'] as String,
        secondaryPositionKey: _s(j['secondaryPositionKey']) ?? 'pos_am',
        cityKey: _s(j['cityKey']) ?? 'city_unknown',
        countryKey: _s(j['countryKey']) ?? 'c_other',
        footKey: _s(j['footKey']) ?? 'foot_right',
        jersey: _i(j['jersey'], 8),
        heightCm: _i(j['heightCm'], 160),
        weightKg: _i(j['weightKg'], 48),
        clubKey: _s(j['clubKey']) ?? 'no_club',
        yearsPlaying: _i(j['yearsPlaying'], 1),
        vision: _i(j['vision'], 85),
        pass: _i(j['pass'], 85),
        dribble: _i(j['dribble'], 85),
        colorValue: _i(j['color'], 0xFF13563D),
        isChild: j['isChild'] == true,
        featured: j['featured'] == true,
        relationKey: _s(j['relationKey']) ?? 'rel_father',
        // نسخ محفوظة قبل إضافة التحقق: يبقى الملف ظاهراً إلا إذا كان ينقصه إثبات الوصاية
        verified: (j['verified'] as bool?) ??
            (j['isChild'] != true || Lists.isParentRelation(_s(j['relationKey']) ?? 'rel_father')),
        withdrawn: j['withdrawn'] == true,
        videos: [
          for (final v in (j['videos'] as List<dynamic>? ?? const [])) videoFrom(v as Map<String, dynamic>),
        ],
      );

  static Map<String, Object?> video(PlayerVideo v) => {
        'id': v.id,
        'titleKey': v.titleKey,
        'customTitle': v.customTitle,
        'duration': v.duration,
        'status': v.status.name,
        'highlight': v.highlight,
        'description': v.description,
        'source': v.source,
        'reasonKey': v.reasonKey,
        'photo': v.isPhoto,
      };

  static PlayerVideo videoFrom(Map<String, dynamic> j) => PlayerVideo(
        id: (j['id'] as num?)?.toInt(),
        titleKey: j['titleKey'] as String,
        customTitle: _s(j['customTitle']),
        duration: _s(j['duration']) ?? '00:00',
        status: VideoStatus.values.asNameMap()[j['status']] ?? VideoStatus.pending,
        highlight: j['highlight'] == true,
        description: _s(j['description']),
        source: _s(j['source']),
        reasonKey: _s(j['reasonKey']) ?? '',
        isPhoto: j['photo'] == true,
      );

  static Map<String, Object?> request(ScoutRequest r) => {
        'id': r.id,
        'playerId': r.playerId,
        'name': r.name,
        'typeKey': r.typeKey,
        'countryKey': r.countryKey,
        'date': r.date,
        'status': r.status.name,
      };

  static ScoutRequest requestFrom(Map<String, dynamic> j) => ScoutRequest(
        id: j['id'] as String,
        playerId: _s(j['playerId']),
        name: j['name'] as String,
        typeKey: _s(j['typeKey']) ?? 'scout_independent',
        countryKey: _s(j['countryKey']) ?? 'c_other',
        date: _s(j['date']) ?? '',
        scoutId: j['name'] as String,
        status: RequestStatus.values.asNameMap()[j['status']] ?? RequestStatus.fresh,
      );

  static Map<String, Object?> notice(AppNotice n) => {
        'type': n.type.name,
        'titleKey': n.titleKey,
        'bodyKey': n.bodyKey,
        'args': n.args,
        'read': n.read,
        'at': n.at,
      };

  static AppNotice noticeFrom(Map<String, dynamic> j) => AppNotice(
        type: NoticeType.values.asNameMap()[j['type']] ?? NoticeType.scoutRequest,
        titleKey: j['titleKey'] as String,
        bodyKey: j['bodyKey'] as String,
        args: {for (final e in ((j['args'] as Map<String, dynamic>?) ?? const {}).entries) e.key: '${e.value}'},
        read: j['read'] == true,
        at: _s(j['at']) ?? '',
      );

  static Map<String, Object?> application(ScoutApplication a) => {
        'id': a.id,
        'reasonKey': a.reasonKey,
        'validUntil': a.validUntil,
        'fullName': a.fullName,
        'nationality': a.nationality,
        'countryKey': a.countryKey,
        'city': a.city,
        'phone': a.phone,
        'email': a.email,
        'scoutType': a.scoutType,
        'orgName': a.orgName,
        'experience': a.experience,
        'regions': a.regions,
        'website': a.website,
        'status': a.status.name,
        'createdAt': a.createdAt,
      };

  static ScoutApplication applicationFrom(Map<String, dynamic> j) => ScoutApplication(
        id: (j['id'] as num?)?.toInt(),
        reasonKey: _s(j['reasonKey']) ?? '',
        validUntil: _s(j['validUntil']) ?? '',
        fullName: j['fullName'] as String,
        nationality: _s(j['nationality']) ?? '',
        countryKey: _s(j['countryKey']) ?? 'c_other',
        city: _s(j['city']) ?? '',
        phone: _s(j['phone']) ?? '',
        email: _s(j['email']) ?? '',
        scoutType: _s(j['scoutType']) ?? 'scout_independent',
        orgName: _s(j['orgName']) ?? '',
        experience: _i(j['experience'], 0),
        regions: [for (final r in (j['regions'] as List<dynamic>? ?? const [])) '$r'],
        website: _s(j['website']) ?? '',
        status: AppStatus.values.asNameMap()[j['status']] ?? AppStatus.pending,
        createdAt: _s(j['createdAt']) ?? '',
      );
}
