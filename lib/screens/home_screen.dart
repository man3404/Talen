import 'dart:async';

import 'package:flutter/material.dart';

import '../app.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/db/cloud_database.dart';
import '../data/models.dart';
import '../widgets/account_widgets.dart';
import '../widgets/common.dart';
import '../widgets/player_card.dart';
import '../widgets/public_player_card.dart';

/// الصفحة الرئيسية (Landing) — تحويل لصفحة Meta AI3
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _playersKey = GlobalKey();
  final _howKey = GlobalKey();
  final _safetyKey = GlobalKey();
  final _scoutsKey = GlobalKey();
  final _searchKey = GlobalKey();

  void _scrollTo(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 450), curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 900;
    // البحث للكشّاف المعتمد فقط، والبطاقة والأرقام التجريبية للوضع المحلي
    final app = context.app;
    final demo = app.cloud == null;
    final canSearch = demo || app.account?.scoutApproved == true;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.cream,
      drawer: _HomeDrawer(onSection: (k) {
        Navigator.of(context).pop();
        _scrollTo(k);
      }, keys: (players: _playersKey, how: _howKey, safety: _safetyKey, scouts: _scoutsKey)),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ---------- الجزء الداكن: الترويسة + الإعلانات + الهيرو ----------
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.greenDark, AppColors.green],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: ResponsiveCenter(
                  maxWidth: 1180,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 10),
                      _TopBar(
                        wide: width >= 1180,
                        onMenu: () => _scaffoldKey.currentState?.openDrawer(),
                        onSection: _scrollTo,
                        keys: (players: _playersKey, how: _howKey, safety: _safetyKey, scouts: _scoutsKey),
                      ),
                      const SizedBox(height: 18),
                      const _AdsCarousel(),
                      const SizedBox(height: 8),
                      Text(
                        context.t('ads_note'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.white70, fontSize: 11.5),
                      ),
                      const SizedBox(height: 28),
                      if (wide && demo)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _Hero(onSearch: () => _scrollTo(_searchKey))),
                            const SizedBox(width: 32),
                            const SizedBox(width: 380, child: _DemoProfileCard()),
                          ],
                        )
                      else ...[
                        _Hero(onSearch: () => _scrollTo(_searchKey)),
                        if (demo) ...const [SizedBox(height: 24), _DemoProfileCard()],
                      ],
                      const SizedBox(height: 28),
                    ],
                  ),
                ),
              ),
            ),

            // ---------- البحث ----------
            Container(
              color: AppColors.green,
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.cream,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                padding: const EdgeInsets.only(top: 20),
                child: ResponsiveCenter(maxWidth: 1180, child: canSearch ? _SearchCard(key: _searchKey) : const SizedBox.shrink()),
              ),
            ),

            // ---------- كيف يعمل ----------
            const SizedBox(height: 40),
            ResponsiveCenter(maxWidth: 1180, child: _HowItWorks(key: _howKey, wide: wide)),

            // ---------- لاعبون مميزون ----------
            if ((canSearch ? app.featured : app.publicPlayers).isNotEmpty) ...[
              const SizedBox(height: 44),
              ResponsiveCenter(maxWidth: 1180, child: _Featured(key: _playersKey, public: !canSearch)),
            ],

            // ---------- الأمان ----------
            const SizedBox(height: 44),
            ResponsiveCenter(maxWidth: 1180, child: _Safety(key: _safetyKey, wide: wide)),

            // ---------- للكشافين ----------
            const SizedBox(height: 44),
            ResponsiveCenter(maxWidth: 1180, child: _ScoutsCta(key: _scoutsKey)),

            // ---------- أرقام ----------
            const SizedBox(height: 44),
            if (demo) const _Stats(),

            // ---------- التذييل ----------
            _Footer(onSection: _scrollTo, keys: (players: _playersKey, how: _howKey, safety: _safetyKey, scouts: _scoutsKey)),
          ],
        ),
      ),
    );
  }
}

typedef _SectionKeys = ({GlobalKey players, GlobalKey how, GlobalKey safety, GlobalKey scouts});

// =====================================================================
class _TopBar extends StatelessWidget {
  const _TopBar({required this.wide, required this.onMenu, required this.onSection, required this.keys});

  final bool wide;
  final VoidCallback onMenu;
  final ValueChanged<GlobalKey> onSection;
  final _SectionKeys keys;

  @override
  Widget build(BuildContext context) {
    // في الوضع السحابي تظهر لكل حساب صفحاته فقط
    final app = context.app;
    final local = app.cloud == null;
    final role = app.account?.role;
    final guest = !local && role == null;
    final brand = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const LogoBox(letter: 'M', size: 40),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Talent Scout', style: AppTheme.display(16, color: AppColors.white)),
            Text(context.t('brand_ar'), style: const TextStyle(color: AppColors.gold, fontSize: 12, fontWeight: FontWeight.w800)),
          ],
        ),
      ],
    );

    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              brand,
              const Spacer(),
              const AccountButton(),
              IconButton(
                onPressed: onMenu,
                icon: const Icon(Icons.menu_rounded, color: AppColors.white),
                tooltip: context.t('menu'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: LangSwitcher(showIcon: false))),
              const SizedBox(width: 8),
              if (local || guest)
                AppButton(
                  label: context.t('register_free'),
                  style: BtnStyle.gold,
                  expand: false,
                  height: 40,
                  onPressed: () => Navigator.of(context).pushNamed(Routes.register),
                ),
            ],
          ),
        ],
      );
    }

    Widget link(String k, GlobalKey key) => TextButton(
          onPressed: () => onSection(key),
          child: Text(context.t(k), style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w700)),
        );

    return Row(
      children: [
        brand,
        const SizedBox(width: 16),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                link('nav_players', keys.players),
                link('nav_how', keys.how),
                link('nav_safety', keys.safety),
                link('nav_scouts', keys.scouts),
                if (local || role == AccountRole.parent) TextButton(
                  onPressed: () => Navigator.of(context).pushNamed(Routes.dashboard),
                  child: Text(context.t('nav_dashboard'), style: const TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w800)),
                ),
                if (local || role == AccountRole.scout) TextButton(
                  onPressed: () => Navigator.of(context).pushNamed(Routes.scoutDashboard),
                  child: Text(context.t('nav_scout_dashboard'), style: const TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w800)),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pushNamed(Routes.clubs),
                  child: Text(context.t('nav_clubs'), style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
        ),
        if (local || role == AccountRole.admin) IconButton(
          tooltip: context.t('admin_panel'),
          onPressed: () => Navigator.of(context).pushNamed(Routes.admin),
          icon: const Icon(Icons.admin_panel_settings_outlined, color: AppColors.white),
        ),
        const LangSwitcher(showIcon: false),
        const SizedBox(width: 10),
        const AccountButton(),
        if (local || guest) AppButton(
          label: context.t('register_free'),
          style: BtnStyle.gold,
          expand: false,
          height: 42,
          onPressed: () => Navigator.of(context).pushNamed(Routes.register),
        ),
      ],
    );
  }
}

// =====================================================================
class _HomeDrawer extends StatelessWidget {
  const _HomeDrawer({required this.onSection, required this.keys});

  final ValueChanged<GlobalKey> onSection;
  final _SectionKeys keys;

  @override
  Widget build(BuildContext context) {
    Widget item(IconData icon, String k, VoidCallback onTap) => ListTile(
          leading: Icon(icon, color: AppColors.gold),
          title: Text(context.t(k), style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w700)),
          onTap: onTap,
        );
    // في الوضع السحابي تظهر لكل حساب صفحاته فقط
    final app = context.app;
    final local = app.cloud == null;
    final role = app.account?.role;
    final guest = !local && role == null;
    void go(String route, [Object? args]) {
      Navigator.of(context).pop();
      Navigator.of(context).pushNamed(route, arguments: args);
    }

    return Drawer(
      backgroundColor: AppColors.greenDark,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            ListTile(
              leading: const LogoBox(letter: 'M', size: 38),
              title: Text('Talent Scout', style: AppTheme.display(16, color: AppColors.white)),
              subtitle: Text(context.t('brand_ar'), style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700)),
            ),
            const Divider(color: AppColors.white20),
            item(Icons.groups_rounded, 'nav_players', () => onSection(keys.players)),
            item(Icons.route_rounded, 'nav_how', () => onSection(keys.how)),
            item(Icons.shield_outlined, 'nav_safety', () => onSection(keys.safety)),
            item(Icons.travel_explore_rounded, 'nav_scouts', () => onSection(keys.scouts)),
            const Divider(color: AppColors.white20),
            if (guest) item(Icons.login_rounded, 'login', () => go(Routes.login)),
            if (local || guest) ...[
              item(Icons.how_to_reg_outlined, 'gw_title', () => go(Routes.register)),
              item(Icons.person_add_alt_1_rounded, 'nav_register_player', () => go(Routes.registerPlayer)),
              item(Icons.badge_outlined, 'nav_register_scout', () => go(Routes.registerScout)),
            ],
            if (local || role == AccountRole.parent) ...[
              item(Icons.dashboard_outlined, 'nav_dashboard', () => go(Routes.dashboard)),
              item(Icons.verified_user_outlined, 'gv_nav', () => go(Routes.verifyGuardian)),
              item(Icons.flag_outlined, 'sf_center', () => go(Routes.familySafety)),
            ],
            if (local || role == AccountRole.scout)
              item(Icons.travel_explore_rounded, 'nav_scout_dashboard', () => go(Routes.scoutDashboard)),
            item(Icons.sports_soccer_rounded, 'nav_clubs', () => go(Routes.clubs)),
            if (local) ...[
              item(Icons.video_call_outlined, 'nav_upload', () => go(Routes.upload, 'youssef')),
              item(Icons.account_circle_outlined, 'nav_profile', () => go(Routes.profile, 'youssef')),
            ],
            if (local || role == AccountRole.admin) ...[
              item(Icons.admin_panel_settings_outlined, 'admin_panel', () => go(Routes.admin)),
              item(Icons.fact_check_outlined, 'av_queue', () => go(Routes.adminVerify)),
              item(Icons.shield_outlined, 'as_title', () => go(Routes.adminSafety)),
            ],
            const Divider(color: AppColors.white20),
            item(Icons.menu_book_outlined, 'ff_nav', () => go(Routes.fifa)),
            item(Icons.gavel_rounded, 'nav_legal', () => go(Routes.legal)),
            item(Icons.policy_outlined, 'nav_user_policies', () => go(Routes.userPolicies)),
            if (role != null) item(Icons.logout_rounded, 'logout', () => logOut(context)),
            if (local) item(Icons.restart_alt_rounded, 'reset_demo', () async {
              final app = context.app;
              final messenger = ScaffoldMessenger.of(context);
              final msg = context.t('reset_done');
              Navigator.of(context).pop();
              await app.resetDemo();
              messenger.showSnackBar(SnackBar(content: Text(msg)));
            }),
            const Divider(color: AppColors.white20),
            const Padding(padding: EdgeInsets.all(16), child: LangSwitcher()),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
class _AdsCarousel extends StatefulWidget {
  const _AdsCarousel();

  @override
  State<_AdsCarousel> createState() => _AdsCarouselState();
}

class _AdsCarouselState extends State<_AdsCarousel> {
  final _controller = PageController();
  int _index = 0;
  Timer? _timer;

  static const _ads = [
    ('01', 'ad1_brand', 'ad1_title', 'ad1_body', 'ad1_cta', [Color(0xFF13563D), Color(0xFF0A2E22)]),
    ('02', 'ad2_brand', 'ad2_title', 'ad2_body', 'ad2_cta', [Color(0xFF8A6A0F), Color(0xFF3A2D05)]),
    ('03', 'ad3_brand', 'ad3_title', 'ad3_body', 'ad3_cta', [Color(0xFF0E4430), Color(0xFF071A13)]),
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _go(_index + 1));
  }

  void _go(int i) {
    if (!_controller.hasClients) return;
    final next = i % _ads.length;
    _controller.animateToPage(next, duration: const Duration(milliseconds: 450), curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 178,
          child: PageView.builder(
            controller: _controller,
            itemCount: _ads.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) {
              final ad = _ads[i];
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: LinearGradient(colors: ad.$6, begin: AlignmentDirectional.topStart, end: AlignmentDirectional.bottomEnd),
                  border: Border.all(color: AppColors.white10),
                ),
                child: Stack(
                  children: [
                    PositionedDirectional(
                      end: -6,
                      bottom: -24,
                      child: Text(ad.$1, style: AppTheme.numbers(120, color: const Color(0x14FFFFFF))),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Pill(context.t('ad_label'), bg: AppColors.goldLight, fg: AppColors.green, fontSize: 11),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(context.t(ad.$2),
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w800, fontSize: 12.5)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(context.t(ad.$3), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(19, color: AppColors.white)),
                        Text(context.t(ad.$4), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.white70, fontSize: 13)),
                        const Spacer(),
                        AppButton(
                          label: context.t(ad.$5),
                          style: BtnStyle.gold,
                          expand: false,
                          height: 38,
                          icon: context.isRtl ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded,
                          iconAfter: true,
                          onPressed: () => ScaffoldMessenger.of(context)
                              .showSnackBar(SnackBar(content: Text(context.t('ad_demo')))),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < _ads.length; i++)
              GestureDetector(
                onTap: () => _go(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: _index == i ? 22 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _index == i ? AppColors.gold : AppColors.white20,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

// =====================================================================
class _Hero extends StatelessWidget {
  const _Hero({required this.onSearch});

  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Pill(context.t('hero_kicker'), icon: Icons.public_rounded, bg: const Color(0x33D4AA2E), fg: AppColors.goldLight),
        const SizedBox(height: 14),
        Text.rich(
          TextSpan(children: [
            TextSpan(text: '${context.t('hero_title_1')} ', style: const TextStyle(color: AppColors.white)),
            TextSpan(text: context.t('hero_title_2'), style: const TextStyle(color: AppColors.gold)),
          ]),
          style: AppTheme.display(32, weight: FontWeight.w900),
        ),
        const SizedBox(height: 12),
        Text(context.t('hero_body'), style: const TextStyle(color: AppColors.white70, fontSize: 15, height: 1.7)),
        const SizedBox(height: 20),
        AppButton(
          label: context.t('hero_cta_parent'),
          style: BtnStyle.gold,
          icon: context.isRtl ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded,
          iconAfter: true,
          onPressed: () => Navigator.of(context).pushNamed(Routes.registerPlayer),
        ),
        const SizedBox(height: 10),
        AppButton(
          label: context.t('hero_cta_scout'),
          style: BtnStyle.outlineLight,
          onPressed: () => Navigator.of(context).pushNamed(Routes.registerScout),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final k in ['trust_parents', 'trust_review', 'trust_no_direct'])
              Pill(context.t(k), icon: Icons.check_circle_outline_rounded, bg: AppColors.white10, fg: AppColors.white, border: AppColors.white20),
          ],
        ),
      ],
    );
  }
}

class _DemoProfileCard extends StatelessWidget {
  const _DemoProfileCard();

  @override
  Widget build(BuildContext context) {
    Widget stat(int v, String label) => Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(color: AppColors.white10, borderRadius: BorderRadius.circular(14)),
            child: Column(
              children: [
                Text('$v', style: AppTheme.numbers(30, color: AppColors.white)),
                const SizedBox(height: 4),
                Text(label, style: const TextStyle(color: AppColors.white70, fontSize: 12)),
              ],
            ),
          ),
        );

    return GestureDetector(
      onTap: () => Navigator.of(context).pushNamed(Routes.profile, arguments: 'youssef'),
      child: AppCard(
        color: AppColors.greenCard,
        borderColor: AppColors.white10,
        radius: 26,
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Pill(context.t('demo_profile'), bg: AppColors.gold, fg: AppColors.green, fontSize: 11),
                const Spacer(),
                Text(context.t('demo_numbers'), style: const TextStyle(color: AppColors.white70, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 16),
            const InitialAvatar(letter: 'Y', size: 92, bg: AppColors.gold, fg: AppColors.green, ring: Color(0x55F0D267)),
            const SizedBox(height: 12),
            Text('${context.t('youssef_ar')} • 14', style: AppTheme.display(20, color: AppColors.white)),
            Text('${context.t('pos_mid')} • ${context.t('city_casablanca')}', style: const TextStyle(color: AppColors.white70)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              alignment: WrapAlignment.center,
              children: [
                Pill('✓ ${context.t('trust_parents')}', bg: AppColors.white10, fg: AppColors.white, fontSize: 11),
                Pill('✓ ${context.t('trust_review')}', bg: AppColors.white10, fg: AppColors.white, fontSize: 11),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                stat(92, 'Vision'),
                const SizedBox(width: 8),
                stat(88, 'Pass'),
                const SizedBox(width: 8),
                stat(90, 'Dribble'),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(14)),
              child: Row(
                children: [
                  const Icon(Icons.verified_user_rounded, color: AppColors.success),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.t('reviewed'), style: const TextStyle(fontWeight: FontWeight.w800)),
                        Text(context.t('within_24h'), style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
class _SearchCard extends StatefulWidget {
  const _SearchCard({super.key});

  @override
  State<_SearchCard> createState() => _SearchCardState();
}

class _SearchCardState extends State<_SearchCard> {
  String? _country;
  int? _age;
  String? _position;
  List<Player>? _results;

  static const _searchCountries = [
    'c_ma', 'c_eg', 'c_sn', 'c_sa', 'c_dz', 'c_tn', 'c_jo', 'c_ae', 'c_ng', 'c_ke', 'c_gh', 'c_za',
  ];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 760;

    Widget dd<T>(String label, T? value, List<(T?, String)> items, ValueChanged<T?> onChanged) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FieldLabel(label),
            DropdownButtonFormField<T?>(
              value: value,
              isExpanded: true,
              borderRadius: BorderRadius.circular(14),
              items: [for (final it in items) DropdownMenuItem<T?>(value: it.$1, child: Text(it.$2))],
              onChanged: onChanged,
            ),
          ],
        );

    final fields = [
      dd<String>(
        context.t('country'),
        _country,
        [(null, context.t('all_countries')), for (final c in _searchCountries) (c, context.t(c))],
        (v) => setState(() => _country = v),
      ),
      dd<int>(
        context.t('age'),
        _age,
        [(null, context.t('all_ages')), for (final a in Lists.ages) (a, context.years(a))],
        (v) => setState(() => _age = v),
      ),
      dd<String>(
        context.t('position'),
        _position,
        [(null, context.t('all_positions')), for (final p in Lists.positions) (p, context.t(p))],
        (v) => setState(() => _position = v),
      ),
    ];

    final results = _results;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTitle(context.t('search_title'), icon: Icons.search_rounded, subtitle: context.t('search_sub')),
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final f in fields) ...[Expanded(child: f), const SizedBox(width: 12)],
                SizedBox(
                  width: 140,
                  child: AppButton(label: context.t('search'), icon: Icons.search_rounded, onPressed: _search),
                ),
              ],
            )
          else ...[
            ...fields,
            const SizedBox(height: 16),
            AppButton(label: context.t('search'), icon: Icons.search_rounded, onPressed: _search),
          ],
          if (results != null) ...[
            const SizedBox(height: 18),
            Text(
              context.t('results_count', {'n': results.length}),
              style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.muted),
            ),
            const SizedBox(height: 8),
            if (results.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(context.t('no_results'), textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted)),
              )
            else
              for (final p in results) PlayerRow(player: p),
          ],
        ],
      ),
    );
  }

  void _search() {
    setState(() {
      _results = context.app.search(countryKey: _country, age: _age, positionKey: _position);
    });
  }
}

// =====================================================================
class _HowItWorks extends StatelessWidget {
  const _HowItWorks({super.key, required this.wide});

  final bool wide;

  @override
  Widget build(BuildContext context) {
    final steps = [
      ('01', Icons.family_restroom_rounded, 'how1_t', 'how1_b'),
      ('02', Icons.videocam_outlined, 'how2_t', 'how2_b'),
      ('03', Icons.verified_user_outlined, 'how3_t', 'how3_b'),
    ];
    final cards = [
      for (final s in steps)
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(s.$1, style: AppTheme.numbers(40, color: AppColors.gold)),
                  const Spacer(),
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(color: AppColors.greenSoft, borderRadius: BorderRadius.circular(14)),
                    child: Icon(s.$2, color: AppColors.green),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(context.t(s.$3), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text(context.t(s.$4), style: const TextStyle(color: AppColors.muted, height: 1.6)),
            ],
          ),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(context.t('how_title'), kicker: context.t('how_kicker'), subtitle: context.t('how_sub')),
        const SizedBox(height: 18),
        if (wide)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < cards.length; i++) ...[
                  Expanded(child: cards[i]),
                  if (i != cards.length - 1) const SizedBox(width: 14),
                ],
              ],
            ),
          )
        else
          for (final c in cards) Padding(padding: const EdgeInsets.only(bottom: 12), child: c),
      ],
    );
  }
}

// =====================================================================
class _Featured extends StatelessWidget {
  const _Featured({super.key, required this.public});

  /// بطاقات مختصرة للعامة بدل الملفات الكاملة
  final bool public;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final players = public ? app.publicPlayers : app.featured;
    final cloud = app.cloud != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          context.t(cloud ? 'pub_title' : 'featured_title'),
          kicker: context.t(cloud ? 'pub_kicker' : 'featured_kicker'),
          subtitle: public ? context.t('pub_sub') : (cloud ? null : context.t('featured_sub')),
        ),
        const SizedBox(height: 18),
        LayoutBuilder(builder: (context, c) {
          final cols = c.maxWidth >= 1000 ? 4 : (c.maxWidth >= 560 ? 2 : 1);
          const gap = 14.0;
          final w = (c.maxWidth - gap * (cols - 1)) / cols;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [for (final p in players) SizedBox(width: w, child: public ? PublicPlayerCard(player: p) : FeaturedPlayerCard(player: p))],
          );
        }),
      ],
    );
  }
}

// =====================================================================
class _Safety extends StatelessWidget {
  const _Safety({super.key, required this.wide});

  final bool wide;

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.family_restroom_rounded, 'safe1_t', 'safe1_b'),
      (Icons.fact_check_outlined, 'safe2_t', 'safe2_b'),
      (Icons.lock_outline_rounded, 'safe3_t', 'safe3_b'),
      (Icons.delete_outline_rounded, 'safe4_t', 'safe4_b'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(context.t('safety_title'), kicker: 'SAFETY', subtitle: context.t('safety_sub')),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: AppColors.green, borderRadius: BorderRadius.circular(20)),
          child: Row(
            children: [
              const Icon(Icons.favorite_border_rounded, color: AppColors.gold),
              const SizedBox(width: 12),
              Expanded(
                child: Text(context.t('safety_quote'),
                    style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w700, height: 1.6)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        LayoutBuilder(builder: (context, c) {
          final cols = c.maxWidth >= 900 ? 4 : (c.maxWidth >= 560 ? 2 : 1);
          const gap = 12.0;
          final w = (c.maxWidth - gap * (cols - 1)) / cols;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final it in items)
                SizedBox(
                  width: w,
                  child: AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(color: AppColors.greenSoft, borderRadius: BorderRadius.circular(14)),
                          child: Icon(it.$1, color: AppColors.green),
                        ),
                        const SizedBox(height: 12),
                        Text(context.t(it.$2), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                        const SizedBox(height: 4),
                        Text(context.t(it.$3), style: const TextStyle(color: AppColors.muted, height: 1.6)),
                      ],
                    ),
                  ),
                ),
            ],
          );
        }),
      ],
    );
  }
}

// =====================================================================
class _ScoutsCta extends StatelessWidget {
  const _ScoutsCta({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(colors: [AppColors.greenMid, AppColors.greenDark]),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(context.t('scouts_title'), kicker: context.t('scouts_kicker'), subtitle: context.t('scouts_sub'), onDark: true),
          const SizedBox(height: 16),
          for (final k in ['scouts_f1', 'scouts_f2', 'scouts_f3', 'scouts_f4'])
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_rounded, color: AppColors.gold, size: 20),
                  const SizedBox(width: 10),
                  Expanded(child: Text(context.t(k), style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w700))),
                ],
              ),
            ),
          const SizedBox(height: 8),
          AppButton(
            label: context.t('hero_cta_scout'),
            style: BtnStyle.gold,
            expand: false,
            icon: context.isRtl ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded,
            iconAfter: true,
            onPressed: () => Navigator.of(context).pushNamed(Routes.registerScout),
          ),
          const SizedBox(height: 10),
          AppButton(
            label: context.t('nav_scout_dashboard'),
            style: BtnStyle.outlineLight,
            expand: false,
            icon: Icons.dashboard_outlined,
            onPressed: () => Navigator.of(context).pushNamed(Routes.scoutDashboard),
          ),
          const SizedBox(height: 12),
          Text(context.t('scouts_note'), style: const TextStyle(color: AppColors.white70, fontSize: 12)),
        ],
      ),
    );
  }
}

// =====================================================================
class _Stats extends StatelessWidget {
  const _Stats();

  @override
  Widget build(BuildContext context) {
    final stats = [('1200+', 'stat_players'), ('18', 'stat_countries'), ('240', 'stat_scouts'), ('98%', 'stat_reviewed')];
    return Container(
      color: AppColors.green,
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: ResponsiveCenter(
        maxWidth: 1180,
        child: Column(
          children: [
            Pill(context.t('demo_numbers'), bg: AppColors.white10, fg: AppColors.goldLight),
            const SizedBox(height: 18),
            LayoutBuilder(builder: (context, c) {
              final cols = c.maxWidth >= 700 ? 4 : 2;
              final w = c.maxWidth / cols;
              return Wrap(
                children: [
                  for (final s in stats)
                    SizedBox(
                      width: w,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Column(
                          children: [
                            Text(s.$1, style: AppTheme.numbers(40, color: AppColors.white)),
                            const SizedBox(height: 4),
                            Text(context.t(s.$2), textAlign: TextAlign.center, style: const TextStyle(color: AppColors.white70)),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
class _Footer extends StatelessWidget {
  const _Footer({required this.onSection, required this.keys});

  final ValueChanged<GlobalKey> onSection;
  final _SectionKeys keys;

  @override
  Widget build(BuildContext context) {
    Widget link(String k, VoidCallback onTap) => InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Text(context.t(k), style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600)),
          ),
        );

    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: ResponsiveCenter(
        maxWidth: 1180,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const LogoBox(letter: 'M', size: 36),
                const SizedBox(width: 10),
                Text('Talent Scout', style: AppTheme.display(17)),
                Text(' • ${context.t('brand_ar')}', style: const TextStyle(color: AppColors.goldText, fontWeight: FontWeight.w800)),
              ],
            ),
            const SizedBox(height: 10),
            Text(context.t('footer_about'), style: const TextStyle(color: AppColors.muted, height: 1.6)),
            const SizedBox(height: 18),
            Wrap(
              spacing: 40,
              runSpacing: 16,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.t('about_us'), style: const TextStyle(fontWeight: FontWeight.w800)),
                    link('nav_how', () => onSection(keys.how)),
                    link('nav_players', () => onSection(keys.players)),
                    link('nav_scouts', () => onSection(keys.scouts)),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.t('child_policy'), style: const TextStyle(fontWeight: FontWeight.w800)),
                    link('lg_privacy_short', () => Navigator.of(context).pushNamed(Routes.legal, arguments: 0)),
                    link('lg_terms_short', () => Navigator.of(context).pushNamed(Routes.legal, arguments: 1)),
                    link('lg_ahkam_short', () => Navigator.of(context).pushNamed(Routes.legal, arguments: 2)),
                    link('nav_user_policies', () => Navigator.of(context).pushNamed(Routes.userPolicies)),
                    link('ff_nav', () => Navigator.of(context).pushNamed(Routes.fifa)),
                    link('nav_clubs', () => Navigator.of(context).pushNamed(Routes.clubs)),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.t('contact'), style: const TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 5),
                    SizedBox(
                      width: 260,
                      child: Text(context.t('contact_note'), style: const TextStyle(color: AppColors.muted, height: 1.5)),
                    ),
                    const SizedBox(height: 10),
                    AppButton(
                      label: context.t('register_free'),
                      style: BtnStyle.gold,
                      expand: false,
                      height: 40,
                      onPressed: () => Navigator.of(context).pushNamed(Routes.register),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 22),
            const Divider(),
            const SizedBox(height: 8),
            Text('© Talent Scout • Mawhiba — ${context.t('demo_numbers')}',
                style: const TextStyle(color: AppColors.muted, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
