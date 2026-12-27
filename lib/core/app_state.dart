import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart' show VideoPlayerController;

import '../data/db/app_database.dart';
import '../data/db/cloud_database.dart';
import '../data/db/supabase_config.dart';
import '../data/json_codec.dart';
import '../data/media_files.dart' show CleanPhoto;
import '../data/models.dart';
import '../data/safety_models.dart';
import '../data/seed.dart';
import '../data/video/video_store.dart';

/// الحالة العامة للتطبيق.
/// - إذا ضُبط مفتاح Supabase: القاعدة السحابية مع حسابات وصلاحيات
/// وإلا فالتخزين المحلي ببيانات تجريبية وبلا حسابات:
/// - الجوال وسطح المكتب: قاعدة SQLite (talent_scout.db)
/// - الويب: تخزين المتصفح المحلي (localStorage) — يعمل على أي استضافة
/// كل تعديل يُحفظ مباشرة ويبقى بعد تحديث الصفحة أو إغلاق التطبيق.
class AppState extends ChangeNotifier {
  AppState._(this._db, {this.dbOpenError, SharedPreferences? prefs})
      : _prefs = prefs;

  /// Supabase أو SQLite (null عند استخدام تخزين المتصفح أو الذاكرة)
  final DataStore? _db;
  DataStore get _d => _db!;

  /// القاعدة السحابية (null في الوضع المحلي)
  CloudDatabase? get cloud {
    final db = _db;
    return db is CloudDatabase ? db : null;
  }

  /// الحساب الحالي (null للزائر أو في الوضع المحلي)
  Account? get account => cloud?.account;

  /// تخزين المتصفح (يُستخدم عندما لا توجد SQLite)
  final SharedPreferences? _prefs;
  static const _snapshotKey = 'talent_scout_data_v1';

  /// سبب فشل فتح قاعدة البيانات (إن وجد)
  final String? dbOpenError;

  /// هل البيانات تُحفظ بشكل دائم؟
  bool get hasDatabase => _db != null || _prefs != null;

  /// اسم طريقة التخزين الحالية
  String get storageName =>
      _db?.name ?? (_prefs != null ? 'Browser storage' : 'Memory');

  static Future<AppState> load() async {
    String? error;
    if (SupabaseConfig.isConfigured) {
      // عند الفشل تظهر شاشة "إعادة المحاولة" (main.dart) ولا ننتقل لبيانات محلية
      return _loadCloud().timeout(const Duration(seconds: 25));
    }
    if (!kIsWeb) {
      try {
        final db =
            await AppDatabase.open().timeout(const Duration(seconds: 20));
        final state = AppState._(db);
        await state._reload();
        return state;
      } catch (e, st) {
        debugPrint('SQLite open failed: $e\n$st');
        error = '$e';
      }
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final state = AppState._(null, prefs: prefs, dbOpenError: error);
      state._loadSnapshotOrSeed();
      return state;
    } catch (e, st) {
      debugPrint('Local storage failed, running in memory: $e\n$st');
      final state = AppState._(null,
          dbOpenError: [if (error != null) error, '$e'].join('\n'));
      state._loadSeedInMemory();
      return state;
    }
  }

  static Future<AppState> _loadCloud() async {
    final state = AppState._(await CloudDatabase.open());
    await state._reload();
    return state;
  }

  // ---------------- تخزين المتصفح ----------------
  void _loadSnapshotOrSeed() {
    final raw = _prefs?.getString(_snapshotKey);
    if (raw == null || raw.isEmpty) {
      _loadSeedInMemory();
      _saveSnapshot();
      return;
    }
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      List<Map<String, dynamic>> list(String k) => [
            for (final e in (j[k] as List<dynamic>? ?? const []))
              e as Map<String, dynamic>
          ];
      players
        ..clear()
        ..addAll(list('players').map(JsonCodecs.playerFrom));
      scoutRequests
        ..clear()
        ..addAll(list('requests').map(JsonCodecs.requestFrom));
      notices
        ..clear()
        ..addAll(list('notices').map(JsonCodecs.noticeFrom));
      applications
        ..clear()
        ..addAll(list('applications').map(JsonCodecs.applicationFrom));
      savedPlayers
        ..clear()
        ..addAll(
            [for (final e in (j['saved'] as List<dynamic>? ?? const [])) '$e']);
      contactRequested
        ..clear()
        ..addAll([
          for (final e in (j['contacted'] as List<dynamic>? ?? const [])) '$e'
        ]);
      clubInterests
        ..clear()
        ..addAll([
          for (final e in (j['clubInterests'] as List<dynamic>? ?? const []))
            ClubInterest.fromJson(e as Map<String, dynamic>)
        ]);
      // نسخة محفوظة قبل إضافة التحقق: نبدأ بالطلبات التجريبية
      verifications
        ..clear()
        ..addAll(j['verifications'] == null
            ? Seed.verifications()
            : list('verifications').map(GuardianVerification.fromMap));
      verifyAudits
        ..clear()
        ..addAll(j['verifyAudits'] == null
            ? Seed.verifyAudits()
            : list('verifyAudits').map(VerifyAudit.fromMap));
      parentFullName = j['parentFullName'] as String?;
      parentEmail = j['parentEmail'] as String?;
      parentPhone = j['parentPhone'] as String?;
      safety = SafetyData.fromMap((j['safety'] as Map<String, dynamic>?) ?? const {});
      _locale = Locale((j['lang'] as String?) ?? 'ar');
      parentName = j['parentName'] as String?;
      savedRegistrations = (j['savedRegistrations'] as num?)?.toInt() ?? 0;
      notifyListeners();
    } catch (e, st) {
      debugPrint('Snapshot corrupted, reseeding: $e\n$st');
      _loadSeedInMemory();
      _saveSnapshot();
    }
  }

  Future<void> _saveSnapshot() async {
    final prefs = _prefs;
    _ensureIds();
    if (prefs == null) return;
    try {
      final data = {
        'safety': safety.toMap(),
        'version': 1,
        'lang': lang,
        'parentName': parentName,
        'savedRegistrations': savedRegistrations,
        'players': [for (final p in players) JsonCodecs.player(p)],
        'requests': [for (final r in scoutRequests) JsonCodecs.request(r)],
        'notices': [for (final n in notices) JsonCodecs.notice(n)],
        'applications': [
          for (final a in applications) JsonCodecs.application(a)
        ],
        'saved': savedPlayers.toList(),
        'contacted': contactRequested.toList(),
        'clubInterests': [for (final c in clubInterests) c.toJson()],
        'verifications': [for (final v in verifications) v.toMap()],
        'verifyAudits': [for (final a in verifyAudits) a.toMap()],
        'parentFullName': parentFullName,
        'parentEmail': parentEmail,
        'parentPhone': parentPhone,
      };
      await prefs.setString(_snapshotKey, jsonEncode(data));
    } catch (e, st) {
      debugPrint('Snapshot save failed: $e\n$st');
      onDbError?.call(e);
    }
  }

  /// البيانات التجريبية في الذاكرة (عند تعذّر فتح قاعدة البيانات)
  void _loadSeedInMemory() {
    players
      ..clear()
      ..addAll(Seed.players());
    scoutRequests
      ..clear()
      ..addAll(Seed.requests());
    notices
      ..clear()
      ..addAll(Seed.notices());
    applications
      ..clear()
      ..addAll(Seed.applications());
    savedPlayers.clear();
    contactRequested.clear();
    clubInterests.clear();
    verifications
      ..clear()
      ..addAll(Seed.verifications());
    verifyAudits
      ..clear()
      ..addAll(Seed.verifyAudits());
    safety = SafetyData();
    _ensureIds();
    parentName = null;
    parentFullName = null;
    parentEmail = null;
    parentPhone = null;
    savedRegistrations = 0;
    notifyListeners();
  }

  /// بلا قاعدة لا توجد أرقام تلقائية، فنرقّم الفيديوهات وطلبات الكشافين هنا
  void _ensureIds() {
    final videos = [for (final p in players) ...p.videos];
    var video = videos.fold(0, (m, v) => (v.id ?? 0) > m ? v.id! : m);
    for (final v in videos) {
      v.id ??= ++video;
    }
    var app = applications.fold(0, (m, a) => (a.id ?? 0) > m ? a.id! : m);
    for (final a in applications.reversed) {
      a.id ??= ++app;
    }
  }

  Future<void> _reload() async {
    final d = await _d.loadAll();
    final db = cloud;
    safety = db != null ? await db.loadSafety() : _decodeSafety(d.settings['safety']);
    players
      ..clear()
      ..addAll(d.players);
    scoutRequests
      ..clear()
      ..addAll(d.requests);
    notices
      ..clear()
      ..addAll(d.notices);
    savedPlayers
      ..clear()
      ..addAll(d.saved);
    contactRequested
      ..clear()
      ..addAll(d.contacted);
    applications
      ..clear()
      ..addAll(d.applications);
    clubInterests
      ..clear()
      ..addAll(_decodeClubInterests(d.settings['club_interests']));
    _locale = Locale(d.settings['lang'] ?? 'ar');
    verifications
      ..clear()
      ..addAll(d.verifications);
    verifyAudits
      ..clear()
      ..addAll(d.verifyAudits);
    parentName = d.settings['parent_name'];
    parentFullName = d.settings['parent_full_name'];
    parentEmail = d.settings['parent_email'];
    parentPhone = d.settings['parent_phone'];
    savedRegistrations =
        int.tryParse(d.settings['saved_registrations'] ?? '') ?? 0;
    notifyListeners();
    _loadPublicPlayers();
  }

  /// بطاقات العامة للصفحة الرئيسية. فشلها لا يمنع فتح التطبيق
  Future<void> _loadPublicPlayers() async {
    final db = cloud;
    if (db == null) return;
    try {
      final list = await db.publicPlayers();
      publicPlayers
        ..clear()
        ..addAll(list);
      notifyListeners();
    } catch (e) {
      debugPrint('Public players failed: $e');
    }
  }

  /// يُستدعى عند فشل الكتابة في قاعدة البيانات (يعرض رسالة على الشاشة)
  void Function(Object error)? onDbError;

  /// تنفيذ كتابة في قاعدة البيانات مع إظهار أي خطأ دون إيقاف الواجهة
  /// يعيد false إذا لم يُحفظ التغيير
  Future<bool> _write(Future<void> Function() op) async {
    if (cloud != null) {
      var saved = true;
      try {
        await op();
      } catch (e, st) {
        debugPrint('Supabase write failed: $e\n$st');
        saved = false;
        onDbError?.call(e);
      }
      // القاعدة هي المرجع: نعيد القراءة لنعرض ما حُفظ فعلاً
      await refresh();
      return saved;
    }
    if (_db == null) {
      // بلا قاعدة: نحفظ نسخة كاملة من البيانات في تخزين المتصفح
      await _saveSnapshot();
      return true;
    }
    try {
      await op();
      return true;
    } catch (e, st) {
      debugPrint('DB error: $e\n$st');
      onDbError?.call(e);
      return false;
    }
  }

  // ---------------- الحساب ----------------
  /// يجلب آخر البيانات من السيرفر
  Future<void> refresh() async {
    if (cloud == null) return;
    try {
      await _reload();
    } catch (e, st) {
      debugPrint('Supabase refresh failed: $e\n$st');
      onDbError?.call(e);
    }
  }

  Future<void> signIn(String email, String password) async {
    final db = cloud!;
    await db.signIn(email, password);
    await _reload();
    if (account == null) throw const AppError('auth_failed');
    // طفل سُجّل قبل تأكيد البريد
    await _write(db.addPendingChild);
  }

  Future<void> signOut() async {
    await cloud?.signOut();
    await _reload();
  }

  /// معرّف لا يتكرر بين المستخدمين
  String _newId(String prefix) {
    final id = '${prefix}_${DateTime.now().millisecondsSinceEpoch}';
    final uid = account?.id;
    return uid == null ? id : '${id}_${uid.substring(0, 8)}';
  }

  // ---------------- اللغة ----------------
  Locale _locale = const Locale('ar');
  Locale get locale => _locale;
  String get lang => _locale.languageCode;

  void setLanguage(String code) {
    if (code == _locale.languageCode) return;
    _locale = Locale(code);
    notifyListeners();
    _write(() => _d.setSetting('lang', code));
  }

  // ---------------- البيانات ----------------
  final List<Player> players = [];

  /// بطاقات مختصرة يراها الزائر (بعد موافقة ولي الأمر)
  final List<Player> publicPlayers = [];
  final List<ScoutRequest> scoutRequests = [];
  final List<AppNotice> notices = [];
  final List<ScoutApplication> applications = [];
  final Set<String> savedPlayers = {};
  final Set<String> contactRequested = {};

  /// البلاغات والحظر والبحث المحفوظ وسجل القرارات
  SafetyData safety = SafetyData();

  /// في السحابة تعمل ميزات السلامة بعد تنفيذ supabase/5_safety.sql
  bool get safetyReady => cloud?.safetyReady ?? true;

  /// الصور تعمل في السحابة بعد تنفيذ supabase/6_photos.sql
  bool get photosReady => cloud?.photosReady ?? true;

  /// حد حجم الفيديو: خطة Supabase المجانية 50، والوضع المحلي 100
  int get maxVideoMb => cloud == null ? 100 : CloudDatabase.maxVideoMb;

  /// اهتمامات الأندية (صفحة الأندية — قريباً)
  final List<ClubInterest> clubInterests = [];

  int savedRegistrations = 0;
  String? parentName;

  /// بيانات حساب ولي الأمر المسجّل (لتعبئة نموذج التحقق)
  String? parentFullName;
  String? parentEmail;
  String? parentPhone;

  /// طلبات تحقق أولياء الأمور وسجل التدقيق (الأحدث أولاً)
  final List<GuardianVerification> verifications = [];
  final List<VerifyAudit> verifyAudits = [];

  Player? playerById(String id) {
    for (final p in players) {
      if (p.id == id) return p;
    }
    return null;
  }

  List<Player> get children => players.where((p) => p.isChild).toList();

  /// اللاعبون المميزون: المسجّلون حديثاً أولاً ثم البيانات التجريبية
  List<Player> get featured {
    final list = players.where((p) => p.featured && p.visible).toList();
    final fresh =
        list.where((p) => p.id.startsWith('child_')).toList().reversed;
    return [...fresh, ...list.where((p) => !p.id.startsWith('child_'))];
  }

  List<Player> search({String? countryKey, int? age, String? positionKey}) {
    return players.where((p) {
      // لا يظهر للكشافين ملف لم يُعتمد تحقق ولي أمره أو سُحبت موافقته
      if (!p.visible) return false;
      if (countryKey != null && p.countryKey != countryKey) return false;
      if (age != null && p.age != age) return false;
      if (positionKey != null && p.positionKey != positionKey) return false;
      return true;
    }).toList();
  }

  List<Player> similarTo(Player player) {
    final list = players
        .where((p) =>
            p.visible &&
            p.id != player.id &&
            p.countryKey == player.countryKey)
        .toList();
    if (list.length < 3) {
      final extra = players
          .where((p) => p.visible && p.id != player.id && !list.contains(p))
          .take(3 - list.length)
          .toList();
      list.addAll(extra);
    }
    return list.take(3).toList();
  }

  int get approvedVideosCount =>
      children.fold(0, (sum, p) => sum + p.approvedVideos.length);

  int get newRequestsCount => scoutRequests
      .where((r) => r.status == RequestStatus.fresh && _isChildRequest(r))
      .length;

  bool _isChildRequest(ScoutRequest r) =>
      r.playerId == null || (playerById(r.playerId!)?.isChild ?? false);

  /// طلبات الكشافين الخاصة بأطفال ولي الأمر
  List<ScoutRequest> get parentRequests =>
      scoutRequests.where(_isChildRequest).toList();

  /// الفيديوهات بانتظار مراجعة الإدارة
  List<(Player, PlayerVideo)> get pendingVideos => [
        for (final p in players)
          for (final v in p.videos)
            if (v.status == VideoStatus.pending) (p, v),
      ];

  List<ScoutApplication> get pendingApplications =>
      applications.where((a) => a.status == AppStatus.pending).toList();

  Future<Map<String, int>> tableCounts() {
    if (_db != null) {
      return _d.tableCounts().then((m) => {
            ...m,
            'club_interests': clubInterests.length,
            if (safetyReady) 'reports': safety.reports.length,
          });
    }
    return Future.value({
      'players': players.length,
      'videos': players.fold(0, (sum, p) => sum + p.videos.length),
      'scout_requests': scoutRequests.length,
      'notices': notices.length,
      'saved_players': savedPlayers.length,
      'contact_requests': contactRequested.length,
      'scout_applications': applications.length,
      'club_interests': clubInterests.length,
      'verification_requests': verifications.length,
      'verification_audit': verifyAudits.length,
    });
  }

  // ---------------- تحقق ولي الأمر ----------------
  List<GuardianVerification> get pendingVerifications =>
      verifications.where((v) => v.status == AppStatus.pending).toList();

  GuardianVerification? verificationById(String id) {
    for (final v in verifications) {
      if (v.id == id) return v;
    }
    return null;
  }

  /// آخر طلب تحقق أُرسل لهذا الطفل
  GuardianVerification? verificationFor(String playerId) {
    for (final v in verifications) {
      if (v.playerId == playerId) return v;
    }
    return null;
  }

  /// الأطفال الذين يمكن إرسال طلب تحقق لهم الآن
  List<Player> get childrenToVerify => children
      .where((p) =>
          !p.verified &&
          verificationFor(p.id)?.status != AppStatus.pending)
      .toList();

  String nextVerificationId() {
    // ولي الأمر لا يرى طلبات غيره، فلا يمكن حساب الرقم التالي من القائمة
    if (cloud != null) return 'VR-${DateTime.now().millisecondsSinceEpoch ~/ 100 % 100000000}';
    var last = 1000;
    for (final id in [
      ...verifications.map((v) => v.id),
      ...verifyAudits.map((a) => a.requestId)
    ]) {
      final n = int.tryParse(id.replaceFirst('VR-', '')) ?? 0;
      if (n > last) last = n;
    }
    return 'VR-${last + 1}';
  }

  /// يعيد false إذا لم يُحفظ الطلب
  Future<bool> submitVerification(GuardianVerification v) async {
    verifications.insert(0, v);
    notifyListeners();
    return _write(() => _d.insertVerification(v));
  }

  /// قرار الإدارة: يحدّث الطلب وملف الطفل، ويضيف سطر تدقيق وتنبيهاً لولي الأمر
  Future<void> reviewVerification(GuardianVerification v,
      {required bool approve,
      String reasonKey = '',
      String note = '',
      int seconds = 0}) async {
    if (v.status != AppStatus.pending) return;
    final now = DateTime.now();
    v
      ..status = approve ? AppStatus.approved : AppStatus.rejected
      ..reasonKey = approve ? '' : reasonKey
      ..note = note.trim()
      ..reviewedAt = now.toIso8601String()
      ..reviewSeconds = seconds;
    final audit = VerifyAudit(
      id: 'au_${now.microsecondsSinceEpoch}',
      requestId: v.id,
      approved: approve,
      reasonKey: v.reasonKey,
      at: v.reviewedAt,
    );
    verifyAudits.insert(0, audit);

    final player = v.playerId == null ? null : playerById(v.playerId!);
    if (player != null && approve) player.verified = true;
    final notice = player != null && player.isChild
        ? AppNotice(
            type:
                approve ? NoticeType.verifyApproved : NoticeType.verifyRejected,
            titleKey: approve ? 'n_verify_ok_t' : 'n_verify_bad_t',
            bodyKey: approve ? 'n_verify_ok_b' : 'n_verify_bad_b',
            args: {'name': player.firstName},
          )
        : null;
    if (notice != null) notices.insert(0, notice);
    notifyListeners();
    await _write(() async {
      await _d.saveVerificationReview(v, audit);
      if (notice != null) notice.id = await _d.insertNotice(notice);
    });
  }

  // ---------------- لوحة الكشّاف ----------------
  /// حالة طلب التواصل الذي أرسله الكشّاف لهذا اللاعب
  RequestStatus contactStatusFor(String playerId) {
    for (final r in scoutRequests) {
      if (r.playerId == playerId && (cloud != null || r.name == _demoScout)) return r.status;
    }
    return RequestStatus.fresh;
  }

  int requestsWithStatus(RequestStatus s) =>
      scoutRequests.where((r) => r.status == s).length;

  // ---------------- الأندية ----------------
  /// يعيد false إذا لم يُحفظ
  Future<bool> submitClubInterest(ClubInterest c) async {
    final db = cloud;
    if (db != null) return _write(() => db.insertClubInterest(c));
    clubInterests.insert(0, c);
    notifyListeners();
    return _write(() => _d.setSetting('club_interests',
        jsonEncode([for (final x in clubInterests) x.toJson()])));
  }

  static List<ClubInterest> _decodeClubInterests(String? raw) {
    if (raw == null || raw.isEmpty) return [];
    try {
      return [
        for (final e in jsonDecode(raw) as List<dynamic>)
          ClubInterest.fromJson(e as Map<String, dynamic>)
      ];
    } catch (_) {
      return [];
    }
  }

  // ---------------- إجراءات الكشّاف ----------------
  void toggleSaved(String id) {
    final nowSaved = !savedPlayers.contains(id);
    nowSaved ? savedPlayers.add(id) : savedPlayers.remove(id);
    notifyListeners();
    _write(() => _d.setSaved(id, nowSaved));
  }

  /// طلب تواصل من الكشّاف — يظهر لولي الأمر في لوحته إذا كان اللاعب من أطفاله
  /// يعيد false إذا لم يُرسل
  Future<bool> requestContact(String id) async {
    if (contactRequested.contains(id)) return false;
    if (cloud != null) {
      // القاعدة تملأ بيانات الكشّاف وتنبّه ولي الأمر
      final request = ScoutRequest(
        id: _newId('req'),
        playerId: id,
        name: '',
        typeKey: '',
        countryKey: '',
        date: _today(),
      );
      return _write(() => _d.insertScoutRequest(request));
    }
    contactRequested.add(id);
    final player = playerById(id);
    final forChild = player != null && player.isChild;
    final request = forChild
        ? ScoutRequest(
            id: 'req_${DateTime.now().millisecondsSinceEpoch}',
            playerId: id,
            name: _demoScout,
            scoutId: _demoScout,
            typeKey: 'scout_independent',
            countryKey: 'c_sa',
            date: _today(),
          )
        : null;
    final notice = forChild
        ? AppNotice(
            type: NoticeType.scoutRequest,
            titleKey: 'n_scout_t',
            bodyKey: 'n_scout_for_b',
            args: {'name': player.firstName},
            at: DateTime.now().toIso8601String())
        : null;
    if (request != null) scoutRequests.insert(0, request);
    if (notice != null) notices.insert(0, notice);
    notifyListeners();
    return _write(() async {
      await _d.insertContactRequest(id);
      if (request != null) await _d.insertScoutRequest(request);
      if (notice != null) notice.id = await _d.insertNotice(notice);
    });
  }

  // ---------------- إجراءات ولي الأمر ----------------
  /// إظهار بطاقة الطفل المختصرة للعامة أو إخفاؤها
  void setPublicListed(Player p, bool listed) {
    final db = cloud;
    if (db == null) return;
    p.publicListed = listed;
    notifyListeners();
    _write(() => db.setPublicListed(p.id, listed));
  }

  void setRequestStatus(String id, RequestStatus status) {
    for (final r in scoutRequests) {
      if (r.id == id) r.status = status;
    }
    notifyListeners();
    _write(() => _d.setRequestStatus(id, status));
  }

  /// تسجيل ولي أمر مع أول طفل. يعيد null إذا بقي تأكيد البريد قبل الدخول.
  /// قد يرمي [AppError].
  Future<String?> registerChild({
    String password = '',
    required String parent,
    required String relation,
    required String parentCountryKey,
    required String accountLang,
    required String phone,
    required String email,
    required String firstName,
    required int age,
    required String positionKey,
    required String countryKey,
    required String footKey,
    String city = '',
    String club = '',
  }) async {
    final db = cloud;
    var active = true;
    if (db != null) {
      active = await db.signUp(email, password, {
        'role': AccountRole.parent.name,
        'full_name': parent.trim(),
        'phone': phone,
        'country_key': parentCountryKey,
        'relation': relation,
      });
      if (active) await _reload();
    }
    final id = _newId('child');
    final player = Player(
      id: id,
      firstName: firstName,
      age: age,
      positionKey: positionKey,
      cityKey: city.isEmpty ? 'city_unknown' : city,
      countryKey: countryKey,
      footKey: footKey,
      clubKey: club.isEmpty ? 'no_club' : club,
      yearsPlaying: 1,
      colorValue: 0xFF1A5A40,
      isChild: true,
      featured: true,
      relationKey: relation,
      verified: false,
    );
    if (db != null) {
      if (!active) {
        await db.keepPendingChild(email, player);
        return null;
      }
      if (!await _write(() => db.insertPlayer(player))) throw const AppError('auth_child_failed');
      return id;
    }
    players.add(player);
    parentName = parent.trim().split(' ').first;
    parentFullName = parent.trim();
    parentEmail = email;
    parentPhone = phone;
    savedRegistrations++;
    notifyListeners();
    await _write(() async {
      await _d.insertPlayer(player);
      await _d.insertParentAccount(
        fullName: parent.trim(),
        relation: relation,
        countryKey: parentCountryKey,
        accountLang: accountLang,
        phone: phone,
        email: email,
        childId: id,
      );
      await _d.setSetting('parent_name', parentName!);
      await _d.setSetting('parent_full_name', parentFullName!);
      await _d.setSetting('parent_email', email);
      await _d.setSetting('parent_phone', phone);
      await _d.setSetting('saved_registrations', '$savedRegistrations');
    });
    return id;
  }

  /// إضافة موهبة من لوحة ولي الأمر (ولي الأمر مسجّل مسبقاً).
  /// يعيد null إذا لم تُحفظ
  Future<String?> addTalent({
    required String relationKey,
    required String firstName,
    required int age,
    required String positionKey,
    required String countryKey,
    required String footKey,
    int? heightCm,
    String city = '',
    String club = '',
  }) async {
    final id = _newId('child');
    final player = Player(
      id: id,
      firstName: firstName.trim(),
      age: age,
      positionKey: positionKey,
      cityKey: city.trim().isEmpty ? 'city_unknown' : city.trim(),
      countryKey: countryKey,
      footKey: footKey,
      clubKey: club.trim().isEmpty ? 'no_club' : club.trim(),
      yearsPlaying: 1,
      colorValue: 0xFF1A5A40,
      isChild: true,
      featured: true,
      relationKey: relationKey,
      heightCm: heightCm ?? 160,
      verified: false,
    );
    players.add(player);
    notifyListeners();
    return await _write(() => _d.insertPlayer(player)) ? id : null;
  }

  void updateChild(String id,
      {String? firstName, int? age, String? positionKey, String? relationKey, int? heightCm}) {
    final p = playerById(id);
    if (p == null) return;
    var relationChanged = false;
    if (relationKey != null && relationKey != p.relationKey) {
      // تغيّرت صلة القرابة: التحقق السابق لم يعد يثبتها
      p.relationKey = relationKey;
      p.verified = false;
      verifications.removeWhere(
          (v) => v.playerId == id && v.status == AppStatus.pending);
      relationChanged = true;
    }
    if (firstName != null && firstName.trim().isNotEmpty)
      p.firstName = firstName.trim();
    if (age != null) p.age = age;
    if (positionKey != null) p.positionKey = positionKey;
    if (heightCm != null) p.heightCm = heightCm;
    notifyListeners();
    _write(() async {
      if (relationChanged) await _d.deletePendingVerification(id);
      await _d.updatePlayer(p);
    });
  }

  /// حذف ملفات الفيديو من الجهاز. الفشل لا يوقف العملية الأساسية
  Future<void> _deleteFiles(Future<void> Function() op) async {
    try {
      await op();
    } catch (e) {
      debugPrint('Video cleanup failed: $e');
    }
  }

  void deleteChild(String id) {
    for (final v in playerById(id)?.videos ?? const <PlayerVideo>[]) {
      final source = v.source;
      if (source != null) _deleteFiles(() => cloud?.removeVideo(source) ?? deleteVideo(source));
    }
    players.removeWhere((p) => p.id == id);
    savedPlayers.remove(id);
    contactRequested.remove(id);
    scoutRequests.removeWhere((r) => r.playerId == id);
    verifications.removeWhere((v) => v.playerId == id);
    notifyListeners();
    _write(() => _d.deletePlayer(id));
  }

  /// يحفظ ملف الفيديو: في مجلد السحابة الخاص، أو على الجهاز في الوضع المحلي
  Future<String> storeVideo(XFile file) => cloud?.uploadVideo(file) ?? saveVideo(file);

  /// مشغّل لمقطع محفوظ
  Future<VideoPlayerController> openVideo(String source) async {
    final db = cloud;
    if (db == null) return openSaved(source);
    return VideoPlayerController.networkUrl(await db.videoUrl(source));
  }

  /// روابط الصور المؤقتة تُعاد لدقائق حتى لا نطلب رابطاً جديداً مع كل رسم
  final Map<String, (DateTime, Future<ImageProvider>)> _photoLinks = {};

  Future<ImageProvider> openPhoto(String source) {
    final old = _photoLinks[source];
    if (old != null && DateTime.now().isBefore(old.$1)) return old.$2;
    final db = cloud;
    final image = db == null
        ? readPhoto(source).then<ImageProvider>(MemoryImage.new)
        : db.videoUrl(source, seconds: 600).then<ImageProvider>((u) => NetworkImage('$u'));
    _photoLinks[source] = (DateTime.now().add(const Duration(minutes: 8)), image);
    // رابط فشل لا يبقى محفوظاً
    image.then((_) {}, onError: (Object _) => _photoLinks.remove(source));
    return image;
  }

  Future<void> addPhoto(String playerId, CleanPhoto photo) async {
    final db = cloud;
    final source = db == null
        ? await savePhoto(photo.bytes, photo.ext)
        : await db.uploadBytes(photo.bytes, photo.ext, photo.ext == 'png' ? 'image/png' : 'image/jpeg');
    await addPendingVideo(playerId, 'ph_photo', '', source: source, isPhoto: true);
  }

  /// ولي الأمر يحذف صورة أو فيديو: السجل ثم الملف
  Future<bool> deleteMedia(Player p, PlayerVideo v) async {
    p.videos.remove(v);
    notifyListeners();
    final ok = await _write(() async {
      if (v.id != null) await _d.deleteVideoRow(v.id!);
    });
    final source = v.source;
    if (ok && source != null) await _deleteFiles(() => cloud?.removeVideo(source) ?? deleteVideo(source));
    return ok;
  }

  Future<void> addPendingVideo(String playerId, String typeKey, String duration,
      {String? description, String? source, bool isPhoto = false}) async {
    final p = playerById(playerId);
    if (p == null) return;
    final video = PlayerVideo(
      titleKey: typeKey,
      duration: duration,
      status: VideoStatus.pending,
      isPhoto: isPhoto,
      highlight: !isPhoto && p.approvedVideos.isEmpty,
      description: (description == null || description.trim().isEmpty)
          ? null
          : description.trim(),
      source: source,
    );
    p.videos.add(video);
    notifyListeners();
    final saved = await _write(() async => video.id = await _d.insertVideo(playerId, video));
    if (!saved && cloud != null) {
      if (source != null) await _deleteFiles(() => cloud!.removeVideo(source));
      throw const AppError('auth_denied');
    }
  }

  // ---------------- تسجيل الكشّاف ----------------
  /// يعيد false إذا بقي تأكيد البريد قبل الدخول. قد يرمي [AppError].
  Future<bool> submitScoutApplication(ScoutApplication a, {String password = ''}) async {
    final db = cloud;
    if (db != null) {
      final active = await db.signUp(a.email, password, {
        'role': AccountRole.scout.name,
        'full_name': a.fullName,
        'phone': a.phone,
        'country_key': a.countryKey,
        'application': {
          'nationality': a.nationality,
          'country_key': a.countryKey,
          'city': a.city,
          'scout_type': a.scoutType,
          'org_name': a.orgName,
          'experience': a.experience,
          'regions': a.regions.join(','),
          'website': a.website,
        },
      });
      if (active) await _reload();
      return active;
    }
    applications.insert(0, a);
    notifyListeners();
    await _write(() async => a.id = await _d.insertApplication(a));
    return true;
  }

  // ---------------- الإدارة ----------------
  /// اعتماد فيديو أو رفضه، أو إزالة فيديو سبق اعتماده
  Future<bool> reviewVideo(Player p, PlayerVideo v,
      {required bool approve, String reasonKey = '', String note = ''}) async {
    final wasApproved = v.status == VideoStatus.approved;
    v
      ..status = approve ? VideoStatus.approved : VideoStatus.rejected
      ..reasonKey = approve ? '' : reasonKey;
    final kind = v.isPhoto ? 'photo' : 'video';
    _logLocal('${kind}_${approve ? 'approved' : (wasApproved ? 'removed' : 'rejected')}', v.code, reasonKey, note);
    final notice = p.isChild
        ? AppNotice(
            type: approve ? NoticeType.videoApproved : NoticeType.videoRejected,
            titleKey: v.isPhoto
                ? (approve ? 'n_photo_ok_t' : 'n_photo_bad_t')
                : (approve ? 'n_approved_t' : 'n_rejected_t'),
            bodyKey: 'n_${kind}_${approve ? 'ok_b' : (reasonKey.isEmpty ? 'bad_b' : 'bad_r')}',
            args: {'name': p.firstName, if (!approve && reasonKey.isNotEmpty) 'reason': reasonKey},
            at: DateTime.now().toIso8601String(),
          )
        : null;
    if (notice != null) notices.insert(0, notice);
    notifyListeners();
    return _write(() async {
      if (v.id != null) await _d.setVideoStatus(v.id!, v.status, reasonKey: v.reasonKey, note: note);
      if (notice != null) notice.id = await _d.insertNotice(notice);
      await _saveSafety();
    });
  }

  /// اعتماد كشّاف أو تجديد توثيقه، أو رفضه، أو إيقافه بعد الاعتماد
  Future<bool> reviewApplication(ScoutApplication a, {required bool approve, String reasonKey = '', String note = ''}) {
    final was = a.status;
    a
      ..status = approve ? AppStatus.approved : AppStatus.rejected
      ..reasonKey = approve ? '' : reasonKey;
    if (approve) {
      final now = DateTime.now();
      a.validUntil = DateTime.utc(now.year + 1, now.month, now.day).toIso8601String().substring(0, 10);
    }
    final action = approve
        ? (was == AppStatus.approved ? 'scout_renewed' : 'scout_approved')
        : (was == AppStatus.approved ? 'scout_suspended' : 'scout_rejected');
    _logLocal(action, a.code, reasonKey, note);
    notifyListeners();
    return _write(() async {
      if (a.id != null) await _d.saveApplicationReview(a, note: note);
      await _saveSafety();
    });
  }

  // ---------------- السلامة ----------------
  /// الكشّاف الافتراضي في الوضع المحلي
  static const _demoScout = 'Demo Scout';

  static SafetyData _decodeSafety(String? raw) {
    if (raw == null || raw.isEmpty) return SafetyData();
    try {
      return SafetyData.fromMap(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return SafetyData();
    }
  }

  /// في السحابة لكل نوع جدوله، ومحلياً تُحفظ معاً في settings
  Future<void> _saveSafety() async {
    if (cloud == null) await _d.setSetting('safety', jsonEncode(safety.toMap()));
  }

  /// السجل السحابي تكتبه القاعدة نفسها
  void _logLocal(String action, String target, [String reasonKey = '', String note = '']) {
    if (cloud != null) return;
    safety.log.insert(
      0,
      SafetyLogEntry(action: action, target: target, reasonKey: reasonKey, note: note.trim(), at: DateTime.now().toIso8601String()),
    );
  }

  /// كتابة في جداول السلامة: طلب واحد للسحابة، أو [local] ثم الحفظ محلياً
  Future<bool> _safetyWrite(Future<void> Function(CloudDatabase db) remote,
      {required void Function() local, Future<void> Function()? localDb, AppNotice? notice}) {
    final db = cloud;
    if (db != null) return _write(() => remote(db));
    local();
    if (notice != null) notices.insert(0, notice);
    notifyListeners();
    return _write(() async {
      await localDb?.call();
      if (notice != null) notice.id = await _d.insertNotice(notice);
      await _saveSafety();
    });
  }

  AppNotice _notice(NoticeType type, String key, [Map<String, String> args = const {}]) =>
      AppNotice(type: type, titleKey: '${key}_t', bodyKey: '${key}_b', args: args, at: DateTime.now().toIso8601String());

  int get unreadNotices => notices.where((n) => !n.read).length;

  Future<void> markNoticesRead() async {
    if (unreadNotices == 0 || !safetyReady) return;
    for (final n in notices) {
      n.read = true;
    }
    notifyListeners();
    await _write(_d.markNoticesRead);
  }

  /// الكشافون الذين تواصلوا مع ولي الأمر، بلا تكرار
  List<ScoutRequest> get knownScouts {
    final seen = <String>{};
    return [
      for (final r in parentRequests)
        if (r.scoutId.isNotEmpty && seen.add(r.scoutId)) r,
    ];
  }

  bool isBlocked(String scoutId) => safety.blocks.any((b) => b.scoutId == scoutId);

  /// يقطع كل طلبات الكشّاف ويخفي عنه أطفال ولي الأمر
  Future<bool> blockScout(ScoutRequest scout) => _safetyWrite(
        (db) => db.blockScout(scout.scoutId),
        local: () {
          safety.blocks.insert(0, ScoutBlock(scoutId: scout.scoutId, name: scout.name, at: DateTime.now().toIso8601String()));
          for (final r in parentRequests) {
            if (r.scoutId == scout.scoutId) r.status = RequestStatus.rejected;
          }
          _logLocal('scout_blocked', scout.scoutId);
        },
        localDb: () async {
          for (final r in parentRequests) {
            if (r.scoutId == scout.scoutId) await _d.setRequestStatus(r.id, r.status);
          }
        },
        notice: _notice(NoticeType.scoutBlocked, 'n_blocked', {'name': scout.name}),
      );

  Future<bool> unblockScout(String scoutId) => _safetyWrite(
        (db) => db.unblockScout(scoutId),
        local: () => safety.blocks.removeWhere((b) => b.scoutId == scoutId),
      );

  /// سحب الموافقة يخفي الملف وفيديوهاته ويقطع التواصل فوراً، دون حذف البيانات
  Future<bool> setWithdrawn(Player p, bool withdrawn) => _safetyWrite(
        (db) => db.setWithdrawn(p.id, withdrawn),
        local: () {
          p.withdrawn = withdrawn;
          if (withdrawn) {
            p.publicListed = false;
            for (final r in scoutRequests) {
              if (r.playerId == p.id) r.status = RequestStatus.rejected;
            }
          }
          _logLocal(withdrawn ? 'consent_withdrawn' : 'consent_restored', p.code);
        },
        localDb: () => _d.setWithdrawn(p.id, withdrawn),
        notice: _notice(
          withdrawn ? NoticeType.consentWithdrawn : NoticeType.consentRestored,
          withdrawn ? 'n_withdrawn' : 'n_restored',
          {'name': p.firstName},
        ),
      );

  Future<bool> submitReport(SafetyReport r) {
    final id = safety.reports.fold(0, (m, x) => x.id > m ? x.id : m) + 1;
    return _safetyWrite(
      (db) => db.insertReport(r),
      local: () => safety.reports.insert(0, r..id = id),
      notice: _notice(NoticeType.reportReceived, 'n_report', {'id': '$id'}),
    );
  }

  List<SafetyReport> get openReports => safety.reports.where((r) => r.isOpen).toList();

  /// بلاغ مفتوح على هذا الفيديو؟
  bool isReported(PlayerVideo v) =>
      v.id != null && safety.reports.any((r) => r.isOpen && r.kind == ReportKind.video && r.videoId == v.id);

  (Player, PlayerVideo)? videoById(int? id) {
    if (id == null) return null;
    for (final p in players) {
      for (final v in p.videos) {
        if (v.id == id) return (p, v);
      }
    }
    return null;
  }

  ScoutApplication? applicationOf(SafetyReport r) {
    for (final a in applications) {
      if (r.scoutId.isNotEmpty && a.userId == r.scoutId) return a;
    }
    return null;
  }

  /// [enforce]: يوقف الكشّاف أو يزيل الفيديو مع إغلاق البلاغ
  Future<bool> reviewReport(SafetyReport r, ReportStatus status, {bool enforce = false, String note = ''}) async {
    if (cloud == null && enforce) {
      final video = videoById(r.videoId);
      final app = applicationOf(r);
      if (r.kind == ReportKind.video && video != null && video.$2.status == VideoStatus.approved) {
        await reviewVideo(video.$1, video.$2, approve: false, reasonKey: 'vr_report', note: note);
      } else if (app != null && app.status == AppStatus.approved) {
        await reviewApplication(app, approve: false, reasonKey: 'sr_report', note: note);
      }
    }
    return _safetyWrite(
      (db) => db.reviewReport(r.id, status, enforce: enforce, note: note),
      local: () {
        r.status = status;
        _logLocal('report_${status.name}', r.code, r.reasonKey, note);
      },
      notice: status == ReportStatus.reviewing
          ? null
          : AppNotice(
              type: NoticeType.reportResolved,
              titleKey: 'n_report_done_t',
              bodyKey: enforce ? 'n_report_done_b' : 'n_report_closed_b',
              args: {'id': '${r.id}'},
              at: DateTime.now().toIso8601String(),
            ),
    );
  }

  Future<bool> saveSearch(String name, SearchFilters filters, {required bool alert}) {
    final id = safety.searches.fold(0, (m, x) => x.id > m ? x.id : m) + 1;
    final s = SavedSearch(id: id, name: name.trim(), filters: filters, alert: alert);
    return _safetyWrite((db) => db.insertSearch(s), local: () => safety.searches.insert(0, s));
  }

  Future<bool> setSearchAlert(SavedSearch s, bool alert) =>
      _safetyWrite((db) => db.setSearchAlert(s.id, alert), local: () => s.alert = alert);

  Future<bool> deleteSearch(SavedSearch s) =>
      _safetyWrite((db) => db.deleteSearch(s.id), local: () => safety.searches.remove(s));

  /// تاريخ إقرار الحساب بهذا الإصدار من القواعد، أو null
  String? ackDate(String policy, String version) => safety.acks['$policy@$version'];

  Future<bool> acknowledge(String policy, String version) => _safetyWrite(
        (db) => db.acknowledge(policy, version),
        local: () => safety.acks['$policy@$version'] = DateTime.now().toIso8601String(),
      );

  /// يمسح كل البيانات ويعيد البيانات التجريبية (مفيد قبل كل عرض)
  Future<void> resetDemo() async {
    await _deleteFiles(clearVideos);
    if (_db == null) {
      final keepLang = lang;
      _loadSeedInMemory();
      _locale = Locale(keepLang);
      await _saveSnapshot();
      notifyListeners();
      return;
    }
    final currentLang = lang;
    await _write(_d.resetDemo);
    await _write(() => _d.setSetting('lang', currentLang));
    await _reload();
  }

  static String _today() => DateTime.now().toIso8601String().substring(0, 10);
}

/// يوفّر AppState لكل الشجرة ويعيد البناء عند التغيير
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found');
    return scope!.notifier!;
  }
}
