import 'package:flutter/material.dart';

enum VideoStatus { approved, pending, rejected }

enum RequestStatus { fresh, accepted, rejected }

enum NoticeType {
  videoApproved,
  videoRejected,
  scoutRequest,
  verifyApproved,
  verifyRejected,
  consentWithdrawn,
  consentRestored,
  scoutBlocked,
  reportReceived,
  reportResolved,
  contactAccepted,
  contactRejected,
  scoutApproved,
  scoutRejected,
  searchMatch;

  NoticeGroup get group => switch (this) {
        videoApproved || verifyApproved || scoutApproved => NoticeGroup.approvals,
        videoRejected || verifyRejected || scoutRejected => NoticeGroup.rejections,
        scoutRequest || scoutBlocked || contactAccepted || contactRejected => NoticeGroup.contact,
        consentWithdrawn || consentRestored || reportReceived || reportResolved || searchMatch => NoticeGroup.system,
      };

  /// إشعار سلامة: يصل دائماً داخل المنصة ولا يمكن كتمه
  bool get isSafety => switch (this) {
        videoApproved || verifyApproved || scoutApproved || searchMatch => false,
        _ => true,
      };
}

enum NoticeGroup { approvals, rejections, contact, system }

/// حالة طلب تسجيل الكشّاف (تراجعه الإدارة)
enum AppStatus { pending, approved, rejected }

class PlayerVideo {
  PlayerVideo({
    this.id,
    required this.titleKey,
    required this.duration,
    this.status = VideoStatus.approved,
    this.highlight = false,
    this.customTitle,
    this.description,
    this.source,
    this.reasonKey = '',
    this.isPhoto = false,
  });

  /// حد الصور لكل لاعب (مطابق لـ supabase/6_photos.sql)
  static const maxPhotos = 6;

  /// مدة غير معروفة: صيغة لا يستطيع هذا الجهاز قراءتها
  static const unknownLength = '--:--';

  /// صورة لا فيديو. تمر بنفس المراجعة والصلاحيات
  final bool isPhoto;

  /// رقم السجل في قاعدة البيانات
  int? id;

  /// مفتاح الترجمة لعنوان الفيديو
  final String titleKey;
  final String? customTitle;
  final String duration;
  VideoStatus status;
  final bool highlight;
  final String? description;

  /// مفتاح الملف المحفوظ (video_store.dart) — null للفيديوهات التجريبية بلا ملف
  final String? source;

  /// سبب الرفض (مفتاح ترجمة)
  String reasonKey;

  String get code => '${isPhoto ? 'PH' : 'VD'}-${id ?? 0}';
}

class Player {
  Player({
    required this.id,
    required this.firstName,
    required this.age,
    required this.positionKey,
    required this.cityKey,
    required this.countryKey,
    this.secondaryPositionKey = 'pos_am',
    this.footKey = 'foot_right',
    this.jersey = 8,
    this.heightCm = 160,
    this.weightKg = 48,
    this.clubKey = 'demo_club',
    this.yearsPlaying = 3,
    this.vision = 85,
    this.pass = 85,
    this.dribble = 85,
    this.colorValue = 0xFF13563D,
    this.isChild = false,
    this.featured = false,
    this.relationKey = 'rel_father',
    this.verified = true,
    this.publicListed = false,
    this.withdrawn = false,
    List<PlayerVideo>? videos,
  }) : videos = videos ?? [];

  final String id;
  String firstName;
  int age;
  String positionKey;
  final String cityKey;
  final String countryKey;
  final String secondaryPositionKey;
  final String footKey;
  final int jersey;
  int heightCm;
  final int weightKg;
  final String clubKey;
  final int yearsPlaying;
  final int vision;
  final int pass;
  final int dribble;
  final int colorValue;

  /// من أطفال ولي الأمر الحالي (لوحة ولي الأمر)
  final bool isChild;

  /// يظهر في "لاعبون مميزون"
  final bool featured;

  /// صلة ولي الأمر بالموهبة (أب، أم، جد، عم، خال…)
  String relationKey;

  /// هل اعتمدت الإدارة تحقق ولي الأمر؟ لا يظهر الملف للكشافين قبل ذلك
  bool verified;

  /// وافق ولي الأمر على ظهور بطاقة مختصرة للعامة (مغلق افتراضياً)
  bool publicListed;

  /// سحب ولي الأمر موافقته: الملف وفيديوهاته مخفية عن الجميع حتى يعيدها
  bool withdrawn;

  /// هل يراه الكشافون؟
  bool get visible => verified && !withdrawn;

  /// رمز ثابت مشتق من المعرّف، يبحث به الكشّاف بدل الاسم
  String get code {
    var h = 7;
    for (final c in id.codeUnits) {
      h = (h * 31 + c) % 999983;
    }
    return 'PL-${h.toString().padLeft(6, '0')}';
  }

  final List<PlayerVideo> videos;

  Color get color => Color(colorValue);

  String get initial => firstName.isEmpty ? '?' : firstName.characters.first.toUpperCase();

  List<PlayerVideo> get approvedVideos => videos.where((v) => !v.isPhoto && v.status == VideoStatus.approved).toList();

  List<PlayerVideo> get photos => videos.where((v) => v.isPhoto).toList();
  List<PlayerVideo> get approvedPhotos => photos.where((v) => v.status == VideoStatus.approved).toList();
}

class ScoutRequest {
  ScoutRequest({
    required this.id,
    required this.name,
    required this.typeKey,
    required this.countryKey,
    required this.date,
    this.playerId,
    this.orgName = '',
    String? scoutId,
    this.status = RequestStatus.fresh,
  }) : scoutId = scoutId ?? name;

  final String id;
  final String name;
  final String typeKey;
  final String countryKey;
  final String date;
  final String? playerId;

  /// جهة الكشّاف (نادٍ أو أكاديمية)
  final String orgName;

  /// حساب الكشّاف (الاسم في الوضع المحلي)
  final String scoutId;
  RequestStatus status;
}

class AppNotice {
  AppNotice({
    this.id,
    required this.type,
    required this.titleKey,
    required this.bodyKey,
    this.args = const {},
    this.read = false,
    this.at = '',
  });

  int? id;
  final NoticeType type;
  final String titleKey;
  final String bodyKey;

  /// متغيرات النص مثل {name}
  final Map<String, String> args;
  bool read;

  /// ISO 8601 (فارغ في التنبيهات التجريبية)
  final String at;
}

/// طلب تسجيل كشّاف محفوظ في قاعدة البيانات
class ScoutApplication {
  ScoutApplication({
    this.id,
    required this.fullName,
    required this.nationality,
    required this.countryKey,
    required this.city,
    required this.phone,
    required this.email,
    required this.scoutType,
    this.orgName = '',
    this.experience = 0,
    this.regions = const [],
    this.website = '',
    this.status = AppStatus.pending,
    required this.createdAt,
    this.userId = '',
    this.reasonKey = '',
    this.validUntil = '',
  });

  int? id;
  final String fullName;
  final String nationality;
  final String countryKey;
  final String city;
  final String phone;
  final String email;
  final String scoutType;
  final String orgName;
  final int experience;
  final List<String> regions;
  final String website;
  AppStatus status;
  final String createdAt;

  /// حساب الكشّاف (فارغ في الوضع المحلي)
  final String userId;
  String reasonKey;

  /// نهاية التوثيق YYYY-MM-DD — سنة من الاعتماد، ثم تجدده الإدارة
  String validUntil;

  String get code => 'SCV-${id ?? 0}';

  /// الأيام المتبقية على انتهاء التوثيق (null إذا لم يُحدد)
  int? get daysLeft {
    final d = DateTime.tryParse(validUntil);
    if (status != AppStatus.approved || d == null) return null;
    final now = DateTime.now();
    return DateTime.utc(d.year, d.month, d.day).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
  }

  bool get expired => (daysLeft ?? 0) < 0;
  bool get expiringSoon => daysLeft != null && daysLeft! >= 0 && daysLeft! <= 30;
}

/// بيانات ولي الأمر التي تظهر للكشّاف بعد قبول طلبه
typedef GuardianContact = ({String name, String phone, String email});

/// قوائم ثابتة تستخدمها الشاشات (مفاتيح ترجمة)
class Lists {
  Lists._();

  static const countries = [
    'c_sa', 'c_ae', 'c_eg', 'c_ma', 'c_dz', 'c_tn', 'c_jo', 'c_ng',
    'c_sn', 'c_gh', 'c_ci', 'c_cm', 'c_ke', 'c_za', 'c_other',
  ];

  static const positions = ['pos_gk', 'pos_def', 'pos_mid', 'pos_rw', 'pos_lw', 'pos_fwd'];

  static const feet = ['foot_right', 'foot_left', 'foot_both'];

  static const ages = [11, 12, 13, 14, 15, 16];

  static const scoutTypes = ['scout_independent', 'scout_academy', 'scout_club'];

  /// صلة القرابة بالموهبة: من يحق له التسجيل
  static const relations = ['rel_father', 'rel_mother', 'rel_guardian'];

  /// الأب والأم لا يحتاجان إثبات وصاية إضافي
  static bool isParentRelation(String r) => r == 'rel_father' || r == 'rel_mother';

  /// أنواع وثائق هوية ولي الأمر
  static const idDocs = ['doc_national_id', 'doc_passport', 'doc_residence'];

  /// أسباب رفض طلب التحقق
  static const rejectReasons = ['rr_mismatch', 'rr_doc_unclear', 'rr_video_unclear', 'rr_statement', 'rr_no_proof', 'rr_other'];
}

/// تسجيل اهتمام نادٍ (صفحة الأندية — قريباً). ليس حساباً ولا تسجيلاً.
class ClubInterest {
  ClubInterest({
    required this.clubName,
    required this.country,
    required this.contactName,
    required this.email,
    this.message = '',
    required this.createdAt,
  });

  final String clubName;
  final String country;
  final String contactName;
  final String email;
  final String message;
  final String createdAt;

  Map<String, dynamic> toJson() => {
        'club': clubName,
        'country': country,
        'contact': contactName,
        'email': email,
        'message': message,
        'createdAt': createdAt,
      };

  static ClubInterest fromJson(Map<String, dynamic> j) => ClubInterest(
        clubName: '${j['club'] ?? ''}',
        country: '${j['country'] ?? ''}',
        contactName: '${j['contact'] ?? ''}',
        email: '${j['email'] ?? ''}',
        message: '${j['message'] ?? ''}',
        createdAt: '${j['createdAt'] ?? ''}',
      );
}

/// طلب تحقق ولي الأمر: بياناته + وثيقته + فيديو الإقرار (تراجعه الإدارة)
class GuardianVerification {
  GuardianVerification({
    required this.id,
    this.playerId,
    required this.guardianName,
    required this.nameOnDoc,
    required this.relationKey,
    required this.childName,
    required this.childAge,
    required this.positionKey,
    required this.cityKey,
    required this.countryKey,
    this.email = '',
    this.phone = '',
    this.docType = 'doc_national_id',
    this.hasProof = false,
    this.videoSeconds = 0,
    this.status = AppStatus.pending,
    this.reasonKey = '',
    this.note = '',
    required this.createdAt,
    this.reviewedAt = '',
    this.reviewSeconds = 0,
  });

  /// مثل VR-1042
  final String id;

  /// ملف الطفل المرتبط (null في البيانات التجريبية)
  final String? playerId;
  final String guardianName;

  /// الاسم كما كتبه ولي الأمر من وثيقته — يُقارن بـ guardianName
  final String nameOnDoc;
  final String relationKey;
  final String childName;
  final int childAge;
  final String positionKey;
  final String cityKey;
  final String countryKey;
  final String email;
  final String phone;
  final String docType;

  /// أُرفق إثبات وصاية (لغير الأب والأم)
  final bool hasProof;
  final int videoSeconds;
  AppStatus status;
  String reasonKey;
  String note;

  /// ISO 8601
  final String createdAt;
  String reviewedAt;
  int reviewSeconds;

  /// تنبيه: الاسم في النموذج لا يطابق الاسم في الوثيقة
  bool get mismatch => !sameName(guardianName, nameOnDoc);

  static bool sameName(String a, String b) => _normalize(a) == _normalize(b);

  static String _normalize(String v) => v
      .toLowerCase()
      .replaceAll(RegExp('[\u064B-\u0652\u0640]'), '')
      .replaceAll(RegExp('[أإآ]'), 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  /// المفاتيح نفسها هي أعمدة جدول verification_requests وحقول JSON
  Map<String, Object?> toMap() => {
        'id': id,
        'player_id': playerId,
        'guardian_name': guardianName,
        'name_on_doc': nameOnDoc,
        'relation_key': relationKey,
        'child_name': childName,
        'child_age': childAge,
        'position_key': positionKey,
        'city_key': cityKey,
        'country_key': countryKey,
        'email': email,
        'phone': phone,
        'doc_type': docType,
        'has_proof': hasProof ? 1 : 0,
        'video_seconds': videoSeconds,
        'status': status.name,
        'reason_key': reasonKey,
        'note': note,
        'created_at': createdAt,
        'reviewed_at': reviewedAt,
        'review_seconds': reviewSeconds,
      };

  static GuardianVerification fromMap(Map<String, Object?> m) {
    String s(String k, [String fallback = '']) => (m[k] as String?) ?? fallback;
    int i(String k, [int fallback = 0]) => (m[k] as num?)?.toInt() ?? fallback;
    return GuardianVerification(
      id: s('id'),
      playerId: m['player_id'] as String?,
      guardianName: s('guardian_name'),
      nameOnDoc: s('name_on_doc'),
      relationKey: s('relation_key', 'rel_guardian'),
      childName: s('child_name'),
      childAge: i('child_age', 12),
      positionKey: s('position_key', 'pos_mid'),
      cityKey: s('city_key', 'city_unknown'),
      countryKey: s('country_key', 'c_other'),
      email: s('email'),
      phone: s('phone'),
      docType: s('doc_type', 'doc_national_id'),
      hasProof: i('has_proof') == 1,
      videoSeconds: i('video_seconds'),
      status: AppStatus.values.asNameMap()[m['status']] ?? AppStatus.pending,
      reasonKey: s('reason_key'),
      note: s('note'),
      createdAt: s('created_at'),
      reviewedAt: s('reviewed_at'),
      reviewSeconds: i('review_seconds'),
    );
  }
}

/// سطر في سجل التدقيق. لا يحوي أسماء حتى يبقى السجل بعد حذف ملف الطفل
class VerifyAudit {
  const VerifyAudit({required this.id, required this.requestId, required this.approved, this.reasonKey = '', required this.at});

  final String id;
  final String requestId;
  final bool approved;
  final String reasonKey;
  final String at;

  Map<String, Object?> toMap() => {
        'id': id,
        'request_id': requestId,
        'approved': approved ? 1 : 0,
        'reason_key': reasonKey,
        'at': at,
      };

  static VerifyAudit fromMap(Map<String, Object?> m) => VerifyAudit(
        id: '${m['id']}',
        requestId: '${m['request_id']}',
        approved: (m['approved'] as num?)?.toInt() == 1,
        reasonKey: (m['reason_key'] as String?) ?? '',
        at: (m['at'] as String?) ?? '',
      );
}
