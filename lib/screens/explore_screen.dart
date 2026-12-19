import 'package:material_ui/material_ui.dart';

import '../api/dreamland_api.dart';
import '../app_strings.dart';
import '../models/property_listing.dart';
import '../theme/dreamland_theme.dart';
import '../widgets/glass_panel.dart';
import '../widgets/property_card.dart';
import '../widgets/section_heading.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.api,
    required this.locale,
    required this.savedIds,
    required this.onSave,
    required this.onOpenProperty,
    this.initialSearch = '',
    this.initialCategory = '',
  });

  final DreamlandApi api;
  final String locale;
  final Set<int> savedIds;
  final ValueChanged<int> onSave;
  final ValueChanged<PropertyListing> onOpenProperty;
  final String initialSearch;
  final String initialCategory;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _search = TextEditingController();
  late String _category;
  String _district = '';
  late Future<List<PropertyListing>> _future;

  static const _categories = ['', 'sea_view', 'highway', 'agricultural', 'residential', 'village_home', 'commercial'];
  static const _districts = ['', 'Ratnagiri', 'Sindhudurg', 'Raigad'];

  String t(String key) => AppStrings.get(widget.locale, key);

  @override
  void initState() {
    super.initState();
    _search.text = widget.initialSearch;
    _category = widget.initialCategory;
    _future = _load();
  }

  @override
  void didUpdateWidget(covariant ExploreScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.api.baseUrl != widget.api.baseUrl) _future = _load();
    if (oldWidget.initialSearch != widget.initialSearch) {
      _search.text = widget.initialSearch;
    }
    if (oldWidget.initialCategory != widget.initialCategory) {
      _category = widget.initialCategory;
      _future = _load();
    }
  }

  Future<List<PropertyListing>> _load() => widget.api.fetchProperties(
        category: _category.isEmpty ? null : _category,
        district: _district.isEmpty ? null : _district,
      );

  Future<void> _refresh() async {
    final updated = _load();
    setState(() => _future = updated);
    try { await updated; } catch (_) {}
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
        color: DreamlandColors.gold,
        onRefresh: _refresh,
        child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(19, 22, 19, 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t('explore'), style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w900, color: DreamlandColors.navy, letterSpacing: -0.8)),
                const SizedBox(height: 5),
                Text(t('curated'), style: const TextStyle(color: DreamlandColors.muted, fontSize: 12)),
                const SizedBox(height: 17),
                _searchBox(),
                const SizedBox(height: 18),
                Text(t('category'), style: const TextStyle(color: DreamlandColors.navy, fontWeight: FontWeight.w800, fontSize: 12)),
                const SizedBox(height: 9),
                _categoryChips(),
                const SizedBox(height: 17),
                Text(t('district'), style: const TextStyle(color: DreamlandColors.navy, fontWeight: FontWeight.w800, fontSize: 12)),
                const SizedBox(height: 9),
                _districtChips(),
                Align(alignment: Alignment.centerRight, child: TextButton.icon(onPressed: () { setState(() { _category = ''; _district = ''; _search.clear(); _future = _load(); }); }, icon: const Icon(Icons.filter_alt_off_rounded, size: 16), label: Text(t('clear_filters')))),
                const SizedBox(height: 2),
                SectionHeading(title: t('featured')),
              ]),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 26),
            sliver: SliverToBoxAdapter(child: _propertyResults()),
          ),
        ],
        ),
      );

  Widget _searchBox() => GlassPanel(
        padding: const EdgeInsets.fromLTRB(14, 3, 8, 3),
        radius: 18,
        child: Row(children: [
          const Icon(Icons.search_rounded, color: DreamlandColors.gold),
          const SizedBox(width: 8),
          Expanded(child: TextField(controller: _search, decoration: InputDecoration(hintText: t('search_hint'), filled: false, border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none), onChanged: (_) => setState(() {}))),
          IconButton(onPressed: () => setState(() => _search.clear()), icon: const Icon(Icons.close_rounded, size: 18, color: DreamlandColors.muted)),
        ]),
      );

  Widget _categoryChips() => SizedBox(
        height: 38,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: _categories.length,
          separatorBuilder: (_, _) => const SizedBox(width: 7),
          itemBuilder: (context, index) {
            final item = _categories[index];
            final selected = _category == item;
            return ChoiceChip(
              selected: selected,
              label: Text(item.isEmpty ? t('all') : t(item)),
              onSelected: (_) => setState(() { _category = item; _future = _load(); }),
              selectedColor: DreamlandColors.navy,
              backgroundColor: Colors.white,
              labelStyle: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: selected ? Colors.white : DreamlandColors.navy),
              side: BorderSide(color: selected ? DreamlandColors.navy : DreamlandColors.gold.withValues(alpha: 0.28)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
              showCheckmark: false,
              padding: const EdgeInsets.symmetric(horizontal: 7),
            );
          },
        ),
      );

  Widget _districtChips() => SizedBox(
        height: 36,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: _districts.length,
          separatorBuilder: (_, _) => const SizedBox(width: 7),
          itemBuilder: (context, index) {
            final item = _districts[index];
            final selected = _district == item;
            final label = item.isEmpty ? t('all') : t(item.toLowerCase());
            return ChoiceChip(
              selected: selected,
              label: Text(label),
              onSelected: (_) => setState(() { _district = item; _future = _load(); }),
              selectedColor: DreamlandColors.goldLight,
              backgroundColor: Colors.white,
              labelStyle: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: DreamlandColors.navy),
              side: BorderSide(color: selected ? DreamlandColors.gold : DreamlandColors.navy.withValues(alpha: 0.08)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
              showCheckmark: false,
              padding: const EdgeInsets.symmetric(horizontal: 7),
            );
          },
        ),
      );

  Widget _propertyResults() => FutureBuilder<List<PropertyListing>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Padding(padding: EdgeInsets.all(52), child: Center(child: CircularProgressIndicator(color: DreamlandColors.gold)));
          }
          if (snapshot.hasError) {
            return GlassPanel(child: Column(children: [const Icon(Icons.cloud_off_rounded, color: DreamlandColors.coral, size: 32), const SizedBox(height: 8), Text(t('connection_error'), textAlign: TextAlign.center), TextButton(onPressed: _refresh, child: Text(t('retry')))]));
          }
          final query = _search.text.trim().toLowerCase();
          final items = (snapshot.data ?? []).where((p) {
            if (query.isEmpty) return true;
            return '${p.title} ${p.location} ${p.categoryLabel}'.toLowerCase().contains(query);
          }).toList();
          if (items.isEmpty) {
            return GlassPanel(child: Column(children: [const Icon(Icons.search_off_rounded, color: DreamlandColors.gold, size: 34), const SizedBox(height: 9), Text(t('no_results'), style: const TextStyle(fontWeight: FontWeight.w800, color: DreamlandColors.navy)), const SizedBox(height: 5), Text(t('no_properties_sub'), textAlign: TextAlign.center, style: const TextStyle(color: DreamlandColors.muted, fontSize: 11))]));
          }
          return Column(
            children: [
              for (final item in items) ...[
                PropertyCard(
                  property: item,
                  locale: widget.locale,
                  isSaved: widget.savedIds.contains(item.id),
                  onSave: () => widget.onSave(item.id),
                  onTap: () => widget.onOpenProperty(item),
                ),
                const SizedBox(height: 15),
              ],
            ],
          );
        },
      );
}
