import 'package:flutter/material.dart';

import '../app.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../data/safety_models.dart';
import 'common.dart';
import 'safety_widgets.dart';

enum _Sort { newest, youngest, oldest, tallest }

/// بحث الكشّاف: عوامل تصفية، ترتيب، وبحث محفوظ مع تنبيه.
/// البحث النصي بالرمز فقط، لا بالاسم.
class ScoutSearch extends StatefulWidget {
  const ScoutSearch({super.key, required this.query, required this.onQuery, required this.tile});

  final String query;
  final ValueChanged<String> onQuery;

  /// صف اللاعب كما يظهر في بقية اللوحة
  final Widget Function(Player player) tile;

  @override
  State<ScoutSearch> createState() => _ScoutSearchState();
}

class _ScoutSearchState extends State<ScoutSearch> {
  late final _q = TextEditingController(text: widget.query);
  final _name = TextEditingController();
  SearchFilters _f = const SearchFilters();
  _Sort _sort = _Sort.newest;
  bool _alert = true;
  bool _busy = false;

  @override
  void didUpdateWidget(covariant ScoutSearch old) {
    super.didUpdateWidget(old);
    if (old.query != widget.query && _q.text != widget.query) _q.text = widget.query;
  }

  @override
  void dispose() {
    _q.dispose();
    _name.dispose();
    super.dispose();
  }

  void _set({
    RangeValues? age,
    Set<String>? positions,
    String? Function()? foot,
    String? Function()? country,
    String? Function()? city,
    RangeValues? height,
    bool? video,
  }) {
    int? low = _f.minHeight, high = _f.maxHeight;
    if (height != null) {
      low = height.start.round() <= SearchFilters.minCm ? null : height.start.round();
      high = height.end.round() >= SearchFilters.maxCm ? null : height.end.round();
    }
    setState(() => _f = SearchFilters(
          minAge: age?.start.round() ?? _f.minAge,
          maxAge: age?.end.round() ?? _f.maxAge,
          positions: positions ?? _f.positions,
          footKey: foot == null ? _f.footKey : foot(),
          countryKey: country == null ? _f.countryKey : country(),
          cityKey: city == null ? _f.cityKey : city(),
          minHeight: low,
          maxHeight: high,
          withVideo: video ?? _f.withVideo,
        ));
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final ok = await context.app.saveSearch(_name.text, _f, alert: _alert);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (ok) _name.clear();
    });
  }

  List<Player> _results() {
    final app = context.app;
    final q = widget.query.toUpperCase().replaceAll(RegExp(r'[^0-9]'), '');
    final typed = widget.query.trim().isNotEmpty;
    final list = app.search().where((p) => _f.matches(p) && (!typed || (q.isNotEmpty && p.code.contains(q)))).toList();
    return switch (_sort) {
      _Sort.newest => list.reversed.toList(),
      _Sort.youngest => list..sort((a, b) => a.age - b.age),
      _Sort.oldest => list..sort((a, b) => b.age - a.age),
      _Sort.tallest => list..sort((a, b) => b.heightCm - a.heightCm),
    };
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final results = _results();
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= 860;
        final list = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 10,
              children: [
                Text(context.t('results_count', {'n': results.length}),
                    style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.muted)),
                PickChips<_Sort>(
                  items: [for (final s in _Sort.values) (s, context.t('sx_${s.name}'))],
                  isSelected: (s) => _sort == s,
                  onTap: (s) => setState(() => _sort = s),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (results.isEmpty) EmptyCard(context.t('no_results')),
            for (final p in results) widget.tile(p),
          ],
        );
        final side = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _filters(),
            if (app.safetyReady) ...[const SizedBox(height: 14), _saved()],
          ],
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DemoNotice(context.t('sx_art19'), icon: Icons.gavel_rounded),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => Navigator.of(context).pushNamed(Routes.fifa),
                icon: const Icon(Icons.menu_book_outlined, size: 17),
                label: Text(context.t('sx_read_rules')),
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _q,
              onChanged: widget.onQuery,
              decoration: InputDecoration(hintText: context.t('sx_hint'), prefixIcon: const Icon(Icons.search_rounded)),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 14),
              child: Text(context.t('sx_code_only'), style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
            ),
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [SizedBox(width: 330, child: side), const SizedBox(width: 16), Expanded(child: list)],
              )
            else ...[
              side,
              const SizedBox(height: 16),
              list,
            ],
          ],
        );
      },
    );
  }

  // ---------------- عوامل التصفية ----------------
  Widget _filters() {
    final app = context.app;
    final cities = {
      for (final p in app.search())
        if (p.cityKey != 'city_unknown' && (_f.countryKey == null || p.countryKey == _f.countryKey)) p.cityKey,
      if (_f.cityKey != null) _f.cityKey!,
    }.toList();

    Widget drop(String? value, String all, List<String> keys, ValueChanged<String?> onChanged) => DropdownButtonFormField<String?>(
          // المفتاح يجبر الحقل على قراءة القيمة بعد "مسح الكل" أو تطبيق بحث محفوظ
          key: ValueKey('$all-$value-${keys.length}'),
          value: value,
          isExpanded: true,
          borderRadius: BorderRadius.circular(14),
          items: [
            DropdownMenuItem<String?>(value: null, child: Text(context.t(all))),
            for (final k in keys) DropdownMenuItem<String?>(value: k, child: Text(context.t(k))),
          ],
          onChanged: onChanged,
        );

    final low = _f.minHeight ?? SearchFilters.minCm;
    final high = _f.maxHeight ?? SearchFilters.maxCm;
    final anyHeight = _f.minHeight == null && _f.maxHeight == null;

    final body = [
      FieldLabel(context.t('sx_age', {'a': _f.minAge, 'b': _f.maxAge})),
      RangeSlider(
        min: 11,
        max: 16,
        divisions: 5,
        activeColor: AppColors.green,
        values: RangeValues(_f.minAge.toDouble(), _f.maxAge.toDouble()),
        onChanged: (v) => _set(age: v),
      ),
      FieldLabel(context.t('position')),
      PickChips<String>(
        items: [for (final p in Lists.positions) (p, context.t(p))],
        isSelected: _f.positions.contains,
        onTap: (p) => _set(positions: _f.positions.contains(p) ? ({..._f.positions}..remove(p)) : {..._f.positions, p}),
      ),
      FieldLabel(context.t('preferred_foot')),
      PickChips<String?>(
        items: [(null, context.t('sf_all')), for (final f in Lists.feet) (f, context.t(f))],
        isSelected: (f) => _f.footKey == f,
        onTap: (f) => _set(foot: () => f),
      ),
      FieldLabel(context.t('country')),
      drop(_f.countryKey, 'all_countries', Lists.countries, (v) => _set(country: () => v, city: () => null)),
      FieldLabel(context.t('city')),
      drop(_f.cityKey, 'sx_all_cities', cities, (v) => _set(city: () => v)),
      FieldLabel(anyHeight ? context.t('sx_height_any') : context.t('sx_height', {'a': low, 'b': high})),
      RangeSlider(
        min: SearchFilters.minCm.toDouble(),
        max: SearchFilters.maxCm.toDouble(),
        divisions: 16,
        activeColor: AppColors.green,
        values: RangeValues(low.toDouble(), high.toDouble()),
        onChanged: (v) => _set(height: v),
      ),
      CheckTile(value: _f.withVideo, onChanged: (v) => _set(video: v), label: context.t('sx_video')),
    ];

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: EdgeInsets.zero,
          childrenPadding: const EdgeInsets.only(bottom: 10),
          expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
          initiallyExpanded: MediaQuery.sizeOf(context).width >= 1000,
          title: Text(context.t('sx_filters'), style: AppTheme.display(17)),
          children: [
            ...body,
            AppButton(
              label: context.t('sx_clear'),
              style: BtnStyle.light,
              height: 42,
              onPressed: _f.isEmpty ? null : () => setState(() => _f = const SearchFilters()),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- البحث المحفوظ ----------------
  Widget _saved() {
    final app = context.app;
    final searches = app.safety.searches;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('${context.t('sx_saved')} (${searches.length})', style: AppTheme.display(17)),
          const SizedBox(height: 8),
          if (searches.isEmpty) Text(context.t('sx_none'), style: const TextStyle(color: AppColors.muted, fontSize: 13)),
          for (final s in searches)
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _f = s.filters),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text('${s.name} (${app.search().where(s.filters.matches).length})',
                          style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.green)),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: context.t('sx_alert'),
                  onPressed: () => app.setSearchAlert(s, !s.alert),
                  icon: Icon(s.alert ? Icons.notifications_active_outlined : Icons.notifications_off_outlined,
                      size: 20, color: s.alert ? AppColors.green : AppColors.muted),
                ),
                IconButton(
                  tooltip: context.t('delete'),
                  onPressed: () => app.deleteSearch(s),
                  icon: const Icon(Icons.delete_outline_rounded, size: 20, color: AppColors.danger),
                ),
              ],
            ),
          const Divider(height: 24),
          TextField(
            controller: _name,
            maxLength: 60,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(hintText: context.t('sx_name'), counterText: ''),
          ),
          const SizedBox(height: 10),
          CheckTile(value: _alert, onChanged: (v) => setState(() => _alert = v), label: context.t('sx_alert')),
          AppButton(
            label: context.t('sx_save'),
            icon: Icons.bookmark_add_outlined,
            height: 44,
            onPressed: _busy || _name.text.trim().isEmpty ? null : _save,
          ),
        ],
      ),
    );
  }
}
