import 'models.dart';

/// نماذج السلامة والمراجعة: البلاغات، الحظر، البحث المحفوظ، سجل القرارات.
/// الجداول في supabase/5_safety.sql، وفي الوضع المحلي تُحفظ كلها كنص JSON واحد.

int _i(Object? v, [int fallback = 0]) => (v as num?)?.toInt() ?? fallback;
String _s(Object? v, [String fallback = '']) => v == null ? fallback : '$v';

enum ReportKind { scout, video }

enum Urgency { low, medium, high, urgent }

enum ReportStatus { open, reviewing, resolved, dismissed }

class SafetyReport {
  SafetyReport({
    this.id = 0,
    required this.kind,
    this.scoutId = '',
    this.scoutName = '',
    this.videoId,
    this.playerName = '',
    required this.reasonKey,
    this.details = '',
    this.evidence = '',
    this.urgency = Urgency.medium,
    this.status = ReportStatus.open,
    this.createdAt = '',
  });

  int id;
  final ReportKind kind;
  final String scoutId;
  final String scoutName;
  final int? videoId;
  final String playerName;
  final String reasonKey;
  final String details;
  final String evidence;
  final Urgency urgency;
  ReportStatus status;
  final String createdAt;

  String get code => 'RP-$id';
  bool get isOpen => status == ReportStatus.open || status == ReportStatus.reviewing;

  Map<String, Object?> toMap() => {
        'id': id,
        'kind': kind.name,
        'scout_id': scoutId,
        'scout_name': scoutName,
        'video_id': videoId,
        'player_name': playerName,
        'reason_key': reasonKey,
        'details': details,
        'evidence': evidence,
        'urgency': urgency.name,
        'status': status.name,
        'created_at': createdAt,
      };

  static SafetyReport fromMap(Map<String, dynamic> m) => SafetyReport(
        id: _i(m['id']),
        kind: ReportKind.values.asNameMap()[m['kind']] ?? ReportKind.scout,
        scoutId: _s(m['scout_id']),
        scoutName: _s(m['scout_name']),
        videoId: (m['video_id'] as num?)?.toInt(),
        playerName: _s(m['player_name']),
        reasonKey: _s(m['reason_key'], 'rp_other'),
        details: _s(m['details']),
        evidence: _s(m['evidence']),
        urgency: Urgency.values.asNameMap()[m['urgency']] ?? Urgency.medium,
        status: ReportStatus.values.asNameMap()[m['status']] ?? ReportStatus.open,
        createdAt: _s(m['created_at']),
      );
}

/// كشّاف حظره ولي الأمر
class ScoutBlock {
  const ScoutBlock({required this.scoutId, required this.name, this.at = ''});

  final String scoutId;
  final String name;
  final String at;

  Map<String, Object?> toMap() => {'scout_id': scoutId, 'scout_name': name, 'created_at': at};

  static ScoutBlock fromMap(Map<String, dynamic> m) =>
      ScoutBlock(scoutId: _s(m['scout_id']), name: _s(m['scout_name']), at: _s(m['created_at']));
}

/// عوامل تصفية بحث الكشّاف
class SearchFilters {
  const SearchFilters({
    this.minAge = 11,
    this.maxAge = 16,
    this.positions = const {},
    this.footKey,
    this.countryKey,
    this.cityKey,
    this.minHeight,
    this.maxHeight,
    this.withVideo = false,
  });

  final int minAge;
  final int maxAge;
  final Set<String> positions;
  final String? footKey;
  final String? countryKey;
  final String? cityKey;

  /// null = بلا شرط على الطول
  final int? minHeight;
  final int? maxHeight;
  final bool withVideo;

  static const minCm = 120;
  static const maxCm = 200;

  bool get isEmpty =>
      minAge == 11 &&
      maxAge == 16 &&
      positions.isEmpty &&
      footKey == null &&
      countryKey == null &&
      cityKey == null &&
      minHeight == null &&
      maxHeight == null &&
      !withVideo;

  bool matches(Player p) {
    if (p.age < minAge || p.age > maxAge) return false;
    if (positions.isNotEmpty && !positions.contains(p.positionKey)) return false;
    if (footKey != null && p.footKey != footKey) return false;
    if (countryKey != null && p.countryKey != countryKey) return false;
    if (cityKey != null && p.cityKey != cityKey) return false;
    if (minHeight != null && p.heightCm < minHeight!) return false;
    if (maxHeight != null && p.heightCm > maxHeight!) return false;
    if (withVideo && p.approvedVideos.isEmpty) return false;
    return true;
  }

  Map<String, Object?> toMap() => {
        'min_age': minAge,
        'max_age': maxAge,
        'positions': positions.toList(),
        'foot_key': footKey,
        'country_key': countryKey,
        'city_key': cityKey,
        'min_height': minHeight,
        'max_height': maxHeight,
        'with_video': withVideo,
      };

  static SearchFilters fromMap(Map<String, dynamic> m) => SearchFilters(
        minAge: _i(m['min_age'], 11),
        maxAge: _i(m['max_age'], 16),
        positions: {for (final e in (m['positions'] as List<dynamic>? ?? const [])) '$e'},
        footKey: m['foot_key'] as String?,
        countryKey: m['country_key'] as String?,
        cityKey: m['city_key'] as String?,
        minHeight: (m['min_height'] as num?)?.toInt(),
        maxHeight: (m['max_height'] as num?)?.toInt(),
        withVideo: m['with_video'] == true,
      );
}

class SavedSearch {
  SavedSearch({this.id = 0, required this.name, required this.filters, this.alert = true});

  int id;
  final String name;
  final SearchFilters filters;

  /// تنبيه عند ظهور لاعب مطابق جديد
  bool alert;

  Map<String, Object?> toMap() => {'id': id, 'name': name, 'alert': alert, ...filters.toMap()};

  static SavedSearch fromMap(Map<String, dynamic> m) => SavedSearch(
        id: _i(m['id']),
        name: _s(m['name']),
        filters: SearchFilters.fromMap(m),
        alert: m['alert'] != false,
      );
}

/// سطر في سجل قرارات الإدارة. لا يحوي أسماء أطفال
class SafetyLogEntry {
  const SafetyLogEntry({required this.action, required this.target, this.reasonKey = '', this.note = '', required this.at});

  final String action;
  final String target;
  final String reasonKey;

  /// ملاحظة داخلية: لا يراها ولي الأمر ولا الكشّاف
  final String note;
  final String at;

  Map<String, Object?> toMap() => {'action': action, 'target': target, 'reason_key': reasonKey, 'note': note, 'at': at};

  static SafetyLogEntry fromMap(Map<String, dynamic> m) => SafetyLogEntry(
        action: _s(m['action']),
        target: _s(m['target']),
        reasonKey: _s(m['reason_key']),
        note: _s(m['note']),
        at: _s(m['at']),
      );
}

/// كل بيانات السلامة المسموح للحساب الحالي برؤيتها
class SafetyData {
  SafetyData({List<SafetyReport>? reports, List<ScoutBlock>? blocks, List<SavedSearch>? searches, List<SafetyLogEntry>? log, Map<String, String>? acks})
      : reports = reports ?? [],
        blocks = blocks ?? [],
        searches = searches ?? [],
        log = log ?? [],
        acks = acks ?? {};

  final List<SafetyReport> reports;
  final List<ScoutBlock> blocks;
  final List<SavedSearch> searches;
  final List<SafetyLogEntry> log;

  /// "policy@version" ← تاريخ الإقرار
  final Map<String, String> acks;

  Map<String, Object?> toMap() => {
        'reports': [for (final r in reports) r.toMap()],
        'blocks': [for (final b in blocks) b.toMap()],
        'searches': [for (final s in searches) s.toMap()],
        'log': [for (final l in log) l.toMap()],
        'acks': acks,
      };

  static SafetyData fromMap(Map<String, dynamic> m) {
    List<T> list<T>(String k, T Function(Map<String, dynamic>) f) =>
        [for (final e in (m[k] as List<dynamic>? ?? const [])) f(e as Map<String, dynamic>)];
    return SafetyData(
      reports: list('reports', SafetyReport.fromMap),
      blocks: list('blocks', ScoutBlock.fromMap),
      searches: list('searches', SavedSearch.fromMap),
      log: list('log', SafetyLogEntry.fromMap),
      acks: {for (final e in ((m['acks'] as Map<String, dynamic>?) ?? const {}).entries) e.key: '${e.value}'},
    );
  }
}

/// أسباب جاهزة (مفاتيح ترجمة في strings_safety.dart)
class SafetyLists {
  SafetyLists._();

  /// بلاغ ولي الأمر عن كشّاف
  static const scoutReportReasons = ['rp_child', 'rp_money', 'rp_abroad', 'rp_docs', 'rp_harass', 'rp_fake', 'rp_other'];

  /// رفض فيديو أو الإبلاغ عنه
  static const videoReasons = ['vr_kids', 'vr_logo', 'vr_contact', 'vr_place', 'vr_consent', 'vr_notfootball', 'vr_quality', 'vr_other'];

  /// للمشرف فقط، وللفيديو دون الصور
  static const videoRejectReasons = [...videoReasons, 'vr_format'];

  /// رفض طلب كشّاف
  static const scoutRejectReasons = ['sr_identity', 'sr_org', 'sr_info', 'sr_risk', 'sr_other'];

  /// إيقاف كشّاف معتمد
  static const scoutSuspendReasons = ['sr_report', 'sr_direct', 'sr_org', 'sr_other'];
}

enum Risk { low, medium, high }

/// تقدير آلي يساعد المراجع على ترتيب الأولويات، ولا يتخذ أي قرار
({Risk level, List<String> reasons}) scoutRisk(
  ScoutApplication a, {
  required Iterable<ScoutApplication> all,
  required Iterable<SafetyReport> reports,
}) {
  const freeMail = ['gmail.', 'hotmail.', 'outlook.', 'yahoo.', 'live.', 'icloud.', 'proton'];
  String digits(String v) => v.replaceAll(RegExp(r'\D'), '');
  final high = <String>[];
  final medium = <String>[];

  if (reports.any((r) => r.kind == ReportKind.scout && r.isOpen && r.scoutId.isNotEmpty && r.scoutId == a.userId)) {
    high.add('rk_reports');
  }
  final phone = digits(a.phone);
  if (phone.length >= 8 && all.any((o) => !identical(o, a) && o.id != a.id && digits(o.phone) == phone)) high.add('rk_phone');
  final independent = a.scoutType == 'scout_independent';
  if (independent && a.orgName.trim().isNotEmpty) high.add('rk_claim');

  final domain = a.email.contains('@') ? a.email.split('@').last.toLowerCase() : '';
  if (!independent && freeMail.any(domain.startsWith)) medium.add('rk_mail');
  if (!independent && a.website.trim().isEmpty) medium.add('rk_site');
  if (a.experience == 0) medium.add('rk_exp');

  return (
    level: high.isNotEmpty ? Risk.high : (medium.isNotEmpty ? Risk.medium : Risk.low),
    reasons: [...high, ...medium],
  );
}
