import 'models.dart';

/// البيانات التجريبية التي تُكتب في قاعدة البيانات عند أول تشغيل
/// (وعند الضغط على "إعادة ضبط البيانات التجريبية").
class Seed {
  Seed._();

  static List<Player> players() => [
        Player(
          id: 'youssef',
          firstName: 'Youssef',
          age: 14,
          positionKey: 'pos_mid',
          secondaryPositionKey: 'pos_am',
          cityKey: 'city_casablanca',
          countryKey: 'c_ma',
          footKey: 'foot_right',
          jersey: 8,
          heightCm: 162,
          weightKg: 48,
          yearsPlaying: 4,
          vision: 92,
          pass: 88,
          dribble: 90,
          colorValue: 0xFF13563D,
          isChild: true,
          featured: true,
          videos: [
            PlayerVideo(titleKey: 'vid_highlights', duration: '01:24', highlight: true),
            PlayerVideo(titleKey: 'vid_dribbling', duration: '00:47'),
            PlayerVideo(titleKey: 'vid_passing', duration: '01:12'),
            PlayerVideo(titleKey: 'vid_third', duration: '01:05', status: VideoStatus.rejected),
          ],
        ),
        Player(
          id: 'ahmed',
          firstName: 'Ahmed',
          age: 13,
          positionKey: 'pos_fwd',
          cityKey: 'city_cairo',
          countryKey: 'c_eg',
          jersey: 9,
          heightCm: 158,
          weightKg: 45,
          colorValue: 0xFFB8901E,
          featured: true,
          videos: [PlayerVideo(titleKey: 'vid_highlights', duration: '01:10', highlight: true)],
        ),
        Player(
          id: 'ibrahim',
          firstName: 'Ibrahim',
          age: 15,
          positionKey: 'pos_def',
          cityKey: 'city_dakar',
          countryKey: 'c_sn',
          jersey: 4,
          heightCm: 171,
          weightKg: 58,
          footKey: 'foot_left',
          colorValue: 0xFF0E4430,
          featured: true,
          videos: [PlayerVideo(titleKey: 'vid_highlights', duration: '01:18', highlight: true)],
        ),
        Player(
          id: 'omar',
          firstName: 'Omar',
          age: 12,
          positionKey: 'pos_fwd',
          cityKey: 'city_riyadh',
          countryKey: 'c_sa',
          jersey: 11,
          heightCm: 150,
          weightKg: 40,
          colorValue: 0xFF7A5A12,
          featured: true,
          videos: [PlayerVideo(titleKey: 'vid_highlights', duration: '00:58', highlight: true)],
        ),
        Player(id: 'mehdi', firstName: 'Mehdi', age: 13, positionKey: 'pos_fwd', cityKey: 'city_rabat', countryKey: 'c_ma', colorValue: 0xFF0A2E22),
        Player(id: 'adam', firstName: 'Adam', age: 15, positionKey: 'pos_def', cityKey: 'city_marrakech', countryKey: 'c_ma', colorValue: 0xFF0A2E22),
        Player(id: 'lina', firstName: 'Lina', age: 12, positionKey: 'pos_mid', cityKey: 'city_tangier', countryKey: 'c_ma', colorValue: 0xFF0A2E22),
        Player(
          id: 'omar_c',
          firstName: 'Omar',
          age: 12,
          positionKey: 'pos_fwd',
          cityKey: 'city_casablanca',
          countryKey: 'c_ma',
          jersey: 10,
          colorValue: 0xFF0A2E22,
          isChild: true,
          videos: [PlayerVideo(titleKey: 'vid_highlights', duration: '01:02', highlight: true)],
        ),
      ];

  /// بالترتيب المعروض (الأحدث أولاً)
  static List<ScoutRequest> requests() => [
        ScoutRequest(id: 'r1', name: 'Karim', typeKey: 'scout_independent', countryKey: 'c_sn', date: '2026-12-10', playerId: 'youssef'),
        ScoutRequest(
          id: 'r2',
          name: 'Academy Scout',
          typeKey: 'scout_academy',
          countryKey: 'c_eg',
          date: '2026-12-08',
          playerId: 'youssef',
          status: RequestStatus.accepted,
        ),
        ScoutRequest(id: 'r3', name: 'Independent Scout', typeKey: 'scout_independent', countryKey: 'c_ng', date: '2026-12-11', playerId: 'omar_c'),
      ];

  /// بالترتيب المعروض (الأحدث أولاً)
  static List<AppNotice> notices() => [
        AppNotice(type: NoticeType.videoApproved, titleKey: 'n_approved_t', bodyKey: 'n_approved_b'),
        AppNotice(type: NoticeType.videoRejected, titleKey: 'n_rejected_t', bodyKey: 'n_rejected_b'),
        AppNotice(type: NoticeType.scoutRequest, titleKey: 'n_scout_t', bodyKey: 'n_scout_b'),
      ];

  /// طلب كشّاف واحد قيد المراجعة لعرض لوحة الإدارة
  static List<ScoutApplication> applications() => [
        ScoutApplication(
          fullName: 'Samir Haddad',
          nationality: 'Tunisian',
          countryKey: 'c_tn',
          city: 'Tunis',
          phone: '+216 20 000 000',
          email: 'samir@example.com',
          scoutType: 'scout_academy',
          orgName: 'Example Academy',
          experience: 6,
          regions: const ['c_tn', 'c_dz', 'c_ma'],
          createdAt: '2026-12-12',
        ),
      ];
}
