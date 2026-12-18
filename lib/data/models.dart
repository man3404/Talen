import 'package:flutter/material.dart';

enum VideoStatus { approved, pending, rejected }

enum RequestStatus { fresh, accepted, rejected }

enum NoticeType { videoApproved, videoRejected, scoutRequest }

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
  });

  /// رقم السجل في قاعدة البيانات
  int? id;

  /// مفتاح الترجمة لعنوان الفيديو
  final String titleKey;
  final String? customTitle;
  final String duration;
  VideoStatus status;
  final bool highlight;
  final String? description;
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
  final int heightCm;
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
  final List<PlayerVideo> videos;

  Color get color => Color(colorValue);

  String get initial => firstName.isEmpty ? '?' : firstName.characters.first.toUpperCase();

  List<PlayerVideo> get approvedVideos => videos.where((v) => v.status == VideoStatus.approved).toList();
}

class ScoutRequest {
  ScoutRequest({
    required this.id,
    required this.name,
    required this.typeKey,
    required this.countryKey,
    required this.date,
    this.playerId,
    this.status = RequestStatus.fresh,
  });

  final String id;
  final String name;
  final String typeKey;
  final String countryKey;
  final String date;
  final String? playerId;
  RequestStatus status;
}

class AppNotice {
  AppNotice({this.id, required this.type, required this.titleKey, required this.bodyKey, this.args = const {}});

  int? id;
  final NoticeType type;
  final String titleKey;
  final String bodyKey;

  /// متغيرات النص مثل {name}
  final Map<String, String> args;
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
}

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

  /// صلة القرابة بالموهبة
  static const relations = [
    'rel_father', 'rel_mother', 'rel_grandfather', 'rel_grandmother',
    'rel_uncle_paternal', 'rel_aunt_paternal', 'rel_uncle_maternal', 'rel_aunt_maternal',
    'rel_brother', 'rel_sister', 'rel_guardian', 'rel_other',
  ];

  /// الأب والأم لا يحتاجان إثبات وصاية إضافي
  static bool isParentRelation(String r) => r == 'rel_father' || r == 'rel_mother';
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
