import 'dart:convert';

import 'package:image_picker/image_picker.dart' show XFile;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models.dart';
import 'data_store.dart';
import 'supabase_config.dart';

enum AccountRole { parent, scout, admin }

/// الحساب الذي سجّل الدخول
class Account {
  const Account({
    required this.id,
    required this.email,
    required this.role,
    required this.fullName,
    required this.phone,
    this.application,
  });

  final String id;
  final String email;
  final AccountRole role;
  final String fullName;
  final String phone;

  /// طلب الاعتماد (للكشّاف فقط)
  final ScoutApplication? application;

  bool get scoutApproved => application?.status == AppStatus.approved;

  /// الاسم الأول، أو بداية البريد إن لم يوجد اسم
  String get shortName => fullName.trim().isEmpty ? email.split('@').first : fullName.trim().split(' ').first;
}

/// خطأ معروف له نص مترجم في strings_auth.dart
class AppError implements Exception {
  const AppError(this.key);
  final String key;

  @override
  String toString() => key;
}

/// قاعدة Supabase: الحسابات والبيانات وملفات الفيديو.
/// الجداول والصلاحيات في supabase/2_schema.sql — القاعدة نفسها تحدد ما يراه
/// كل حساب، لذلك تجلب الاستعلامات هنا "كل المسموح" بلا شروط إضافية.
class CloudDatabase implements DataStore {
  CloudDatabase._(this._client, this._prefs);

  final SupabaseClient _client;
  final SharedPreferences _prefs;

  static bool _initialized = false;
  static const _langKey = 'talent_scout_lang';
  static const _pendingChildKey = 'talent_scout_pending_child';
  static const _bucket = 'videos';

  /// حد حجم الملف في الخطة المجانية (مطابق لإعداد المجلد في 2_schema.sql)
  static const maxVideoMb = 50;

  static const _tables = [
    'profiles',
    'players',
    'videos',
    'scout_requests',
    'scout_applications',
    'verification_requests',
    'verification_audit',
    'club_interests',
  ];

  @override
  String get name => 'Supabase';

  /// null = زائر
  Account? get account => _account;
  Account? _account;

  static Future<CloudDatabase> open() async {
    if (!_initialized) {
      await Supabase.initialize(url: SupabaseConfig.url, anonKey: SupabaseConfig.publishableKey);
      _initialized = true;
    }
    return CloudDatabase._(Supabase.instance.client, await SharedPreferences.getInstance());
  }

  // ======================================================================
  // الحساب
  // ======================================================================
  /// ينفّذ عملية دخول أو تسجيل ويحوّل الأخطاء المعروفة إلى نص مترجم
  Future<T> _auth<T>(Future<T> Function() op) async {
    try {
      return await op();
    } on AuthException catch (e) {
      throw AppError(switch (e.code) {
        'invalid_credentials' => 'auth_bad_login',
        'email_not_confirmed' => 'auth_not_confirmed',
        'user_already_exists' || 'email_exists' => 'auth_exists',
        'weak_password' => 'auth_weak',
        'over_email_send_rate_limit' || 'over_request_rate_limit' => 'auth_rate',
        _ => 'auth_failed',
      });
    }
  }

  Future<void> signIn(String email, String password) =>
      _auth(() => _client.auth.signInWithPassword(email: email.trim(), password: password));

  Future<void> signOut() async {
    _account = null;
    await _client.auth.signOut(scope: SignOutScope.local);
  }

  /// يعيد true إذا دخل المستخدم مباشرة، وfalse إذا بقي تأكيد البريد
  Future<bool> signUp(String email, String password, Map<String, dynamic> data) => _auth(() async {
        final r = await _client.auth.signUp(email: email.trim(), password: password, data: data);
        // عند تفعيل تأكيد البريد يعيد Supabase مستخدماً بلا هويات إذا كان البريد مسجّلاً
        if (r.session == null && (r.user?.identities?.isEmpty ?? false)) throw const AppError('auth_exists');
        return r.session != null;
      });

  /// طفل سُجّل مع الحساب قبل تأكيد البريد: يُحفظ على الجهاز ويُضاف عند أول دخول
  Future<void> keepPendingChild(String email, Player child) => _prefs.setString(
        _pendingChildKey,
        jsonEncode({'email': email.trim().toLowerCase(), 'child': DbRows.playerToRow(child, DbRows.now())}),
      );

  Future<void> addPendingChild() async {
    final a = _account;
    final raw = _prefs.getString(_pendingChildKey);
    if (a == null || a.role != AccountRole.parent || raw == null) return;
    final j = jsonDecode(raw) as Map<String, dynamic>;
    if (j['email'] != a.email.toLowerCase()) return;
    await insertPlayer(DbRows.playerFromRow(j['child'] as Map<String, dynamic>, []));
    await _prefs.remove(_pendingChildKey);
  }

  Future<void> _loadAccount() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      _account = null;
      return;
    }
    final row = await _client.from('profiles').select().eq('id', user.id).maybeSingle();
    if (row == null) {
      // جلسة قديمة لحساب محذوف أو مجهول
      await signOut();
      return;
    }
    final role = AccountRole.values.asNameMap()[row['role']] ?? AccountRole.parent;
    ScoutApplication? application;
    if (role == AccountRole.scout) {
      final a = await _client.from('scout_applications').select().eq('user_id', user.id).maybeSingle();
      if (a != null) application = DbRows.applicationFromRow(a);
    }
    _account = Account(
      id: user.id,
      email: user.email ?? '',
      role: role,
      fullName: (row['full_name'] as String?) ?? '',
      phone: (row['phone'] as String?) ?? '',
      application: application,
    );
  }

  // ======================================================================
  // القراءة
  // ======================================================================
  Future<List<Map<String, dynamic>>> _rows(String table, String orderBy, {bool ascending = true}) =>
      _client.from(table).select().order(orderBy, ascending: ascending);

  @override
  Future<LoadedData> loadAll() async {
    await _loadAccount();
    final a = _account;
    final settings = <String, String>{'lang': _prefs.getString(_langKey) ?? 'ar'};
    if (a == null) {
      return (
        players: <Player>[],
        requests: <ScoutRequest>[],
        notices: <AppNotice>[],
        saved: <String>{},
        contacted: <String>{},
        applications: <ScoutApplication>[],
        settings: settings,
        verifications: <GuardianVerification>[],
        verifyAudits: <VerifyAudit>[],
      );
    }

    final r = await Future.wait([
      _rows('players', 'seq'),
      _rows('videos', 'id'),
      _rows('scout_requests', 'seq', ascending: false),
      _rows('notices', 'id', ascending: false),
      _rows('saved_players', 'player_id'),
      _rows('scout_applications', 'id', ascending: false),
      _rows('verification_requests', 'seq', ascending: false),
      _rows('verification_audit', 'seq', ascending: false),
      _rows('club_interests', 'id', ascending: false),
    ]);

    final videosByPlayer = <String, List<PlayerVideo>>{};
    for (final row in r[1]) {
      videosByPlayer.putIfAbsent(row['player_id'] as String, () => []).add(DbRows.videoFromRow(row));
    }

    if (a.role == AccountRole.parent) {
      settings['parent_name'] = a.shortName;
      settings['parent_full_name'] = a.fullName;
      settings['parent_email'] = a.email;
      settings['parent_phone'] = a.phone;
    }
    settings['club_interests'] = jsonEncode([
      for (final c in r[8])
        ClubInterest(
          clubName: '${c['club_name']}',
          country: '${c['country']}',
          contactName: '${c['contact_name']}',
          email: '${c['email']}',
          message: '${c['message'] ?? ''}',
          createdAt: '${c['created_at']}'.split('T').first,
        ).toJson(),
    ]);

    return (
      players: [
        for (final row in r[0])
          DbRows.playerFromRow(
            // "طفلي" تعني أن صاحب الحساب الحالي هو من سجّله
            {...row, 'is_child': row['owner'] == a.id ? 1 : 0},
            videosByPlayer[row['id']] ?? [],
          ),
      ],
      requests: [for (final row in r[2]) DbRows.requestFromRow(row)],
      notices: [for (final row in r[3]) DbRows.noticeFromRow(row)],
      saved: {for (final row in r[4]) row['player_id'] as String},
      contacted: {
        if (a.role == AccountRole.scout)
          for (final row in r[2]) row['player_id'] as String,
      },
      applications: [for (final row in r[5]) DbRows.applicationFromRow(row)],
      settings: settings,
      verifications: [for (final row in r[6]) GuardianVerification.fromMap(row)],
      verifyAudits: [for (final row in r[7]) VerifyAudit.fromMap(row)],
    );
  }

  @override
  Future<Map<String, int>> tableCounts() async {
    final counts = await Future.wait([for (final t in _tables) _client.from(t).count()]);
    return {for (var i = 0; i < counts.length; i++) _tables[i]: counts[i]};
  }

  // ======================================================================
  // الكتابة
  // ======================================================================
  /// تعديل سجل واحد. إذا لم تسمح به القاعدة لا يعود أي سجل، فنعتبره خطأ
  Future<void> _update(String table, Object id, Map<String, Object?> values) async {
    final r = await _client.from(table).update(values).eq('id', id).select('id');
    if (r.isEmpty) throw const AppError('auth_denied');
  }

  /// اللغة إعداد للجهاز لا للحساب
  @override
  Future<void> setSetting(String key, String value) async {
    if (key == 'lang') await _prefs.setString(_langKey, value);
  }

  @override
  Future<void> insertPlayer(Player pl) =>
      _client.from('players').insert(DbRows.playerToRow(pl, DbRows.now())..remove('is_child'));

  /// "verified" لا يعدّلها ولي الأمر: القاعدة تلغيها عند تغيير صلة القرابة
  @override
  Future<void> updatePlayer(Player pl) => _update('players', pl.id, DbRows.playerChanges(pl)..remove('verified'));

  /// موافقة ولي الأمر على ظهور البطاقة المختصرة للعامة
  Future<void> setPublicListed(String playerId, bool listed) =>
      _update('players', playerId, {'public_listed': listed ? 1 : 0});

  /// بطاقات العامة: القاعدة ترسل الحقول المسموحة فقط
  Future<List<Player>> publicPlayers() async {
    final rows = await _client.rpc('public_players') as List<dynamic>;
    return [
      for (final r in rows.cast<Map<String, dynamic>>())
        Player(
          id: r['card_id'] as String,
          firstName: r['first_name'] as String,
          age: (r['age'] as num).toInt(),
          positionKey: r['position_key'] as String,
          footKey: (r['foot_key'] as String?) ?? 'foot_right',
          countryKey: (r['country_key'] as String?) ?? 'c_other',
          cityKey: 'city_unknown',
        ),
    ];
  }

  /// null إذا لم يعد الطلب مقبولاً
  Future<GuardianContact?> guardianContact(String requestId) async {
    final rows = await _client.rpc('guardian_contact', params: {'req': requestId}) as List<dynamic>;
    if (rows.isEmpty) return null;
    final r = rows.first as Map<String, dynamic>;
    return (name: '${r['full_name'] ?? ''}', phone: '${r['phone'] ?? ''}', email: '${r['email'] ?? ''}');
  }

  /// الفيديوهات والطلبات المرتبطة تُحذف تلقائياً (on delete cascade)
  @override
  Future<void> deletePlayer(String id) => _client.from('players').delete().eq('id', id);

  @override
  Future<int> insertVideo(String playerId, PlayerVideo v) async {
    final r = await _client.from('videos').insert(DbRows.videoToRow(playerId, v, DbRows.now())).select('id').single();
    return (r['id'] as num).toInt();
  }

  @override
  Future<void> setVideoStatus(int id, VideoStatus status) => _update('videos', id, {'status': status.name});

  @override
  Future<void> setSaved(String playerId, bool saved) async {
    if (saved) {
      await _client.from('saved_players').upsert(
        {'player_id': playerId},
        onConflict: 'scout_id,player_id',
        ignoreDuplicates: true,
      );
    } else {
      await _client.from('saved_players').delete().eq('player_id', playerId);
    }
  }

  /// يُشتق من scout_requests
  @override
  Future<void> insertContactRequest(String playerId) async {}

  /// اسم الكشّاف ونوعه وبلده تملؤها القاعدة من طلبه المعتمد
  @override
  Future<void> insertScoutRequest(ScoutRequest r) =>
      _client.from('scout_requests').insert({'id': r.id, 'player_id': r.playerId});

  @override
  Future<void> setRequestStatus(String id, RequestStatus status) =>
      _update('scout_requests', id, {'status': status.name});

  /// التنبيهات تكتبها القاعدة تلقائياً لصاحبها
  @override
  Future<int> insertNotice(AppNotice n) async => 0;

  /// طلب الكشّاف يُنشأ مع حسابه (signUp)
  @override
  Future<int> insertApplication(ScoutApplication a) => throw UnsupportedError('Created on sign-up');

  @override
  Future<void> setApplicationStatus(int id, AppStatus status) =>
      _update('scout_applications', id, {'status': status.name});

  @override
  Future<void> insertVerification(GuardianVerification v) => _client.from('verification_requests').insert(v.toMap());

  @override
  Future<void> deletePendingVerification(String playerId) => _client
      .from('verification_requests')
      .delete()
      .eq('player_id', playerId)
      .eq('status', AppStatus.pending.name);

  /// القاعدة تكمل الباقي في العملية نفسها: سجل التدقيق وحالة الملف والتنبيه
  @override
  Future<void> saveVerificationReview(GuardianVerification v, VerifyAudit audit) =>
      _update('verification_requests', v.id, {
        'status': v.status.name,
        'reason_key': v.reasonKey,
        'note': v.note,
        'reviewed_at': v.reviewedAt,
        'review_seconds': v.reviewSeconds,
      });

  Future<void> insertClubInterest(ClubInterest c) => _client.from('club_interests').insert({
        'club_name': c.clubName,
        'country': c.country,
        'contact_name': c.contactName,
        'email': c.email,
        'message': c.message,
      });

  /// بيانات ولي الأمر تُحفظ مع الحساب (signUp)
  @override
  Future<void> insertParentAccount({
    required String fullName,
    required String relation,
    required String countryKey,
    required String accountLang,
    required String phone,
    required String email,
    required String childId,
  }) async {}

  @override
  Future<void> resetDemo() => throw UnsupportedError('No demo data in the cloud');

  // ======================================================================
  // ملفات الفيديو (مجلد خاص: لا يفتح إلا برابط مؤقت لمن له صلاحية)
  // ======================================================================
  static const _types = {
    'mp4': 'video/mp4',
    'm4v': 'video/mp4',
    'mov': 'video/quicktime',
    'webm': 'video/webm',
    '3gp': 'video/3gpp',
  };

  Future<String> uploadVideo(XFile file) async {
    if (await file.length() > maxVideoMb * 1024 * 1024) throw const AppError('vu_cloud_size');
    final found = file.name.contains('.') ? file.name.split('.').last.toLowerCase() : '';
    final ext = _types.containsKey(found) ? found : 'mp4';
    final path = '${_account!.id}/${DateTime.now().microsecondsSinceEpoch}.$ext';
    await _client.storage.from(_bucket).uploadBinary(
          path,
          await file.readAsBytes(),
          fileOptions: FileOptions(contentType: _types[ext]),
        );
    return path;
  }

  Future<Uri> videoUrl(String source) async =>
      Uri.parse(await _client.storage.from(_bucket).createSignedUrl(source, 3600));

  Future<void> removeVideo(String source) => _client.storage.from(_bucket).remove([source]);
}
