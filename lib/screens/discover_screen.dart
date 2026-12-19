import 'package:material_ui/material_ui.dart';

import '../api/dreamland_api.dart';
import '../app_strings.dart';
import '../models/property_listing.dart';
import '../theme/dreamland_theme.dart';
import '../widgets/brand_mark.dart';
import '../widgets/glass_panel.dart';
import '../widgets/property_card.dart';
import '../widgets/section_heading.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({
    super.key,
    required this.api,
    required this.locale,
    required this.savedIds,
    required this.onSave,
    required this.onOpenProperty,
    required this.onExplore,
    required this.onSettings,
    required this.onLocaleChanged,
  });

  final DreamlandApi api;
  final String locale;
  final Set<int> savedIds;
  final ValueChanged<int> onSave;
  final ValueChanged<PropertyListing> onOpenProperty;
  final void Function({String? query, String? category}) onExplore;
  final VoidCallback onSettings;
  final ValueChanged<String> onLocaleChanged;

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  late Future<List<PropertyListing>> _properties;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _properties = widget.api.fetchProperties();
  }

  @override
  void didUpdateWidget(covariant DiscoverScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.api.baseUrl != widget.api.baseUrl) {
      _properties = widget.api.fetchProperties();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String t(String key) => AppStrings.get(widget.locale, key);

  Future<void> _refresh() async {
    final updated = widget.api.fetchProperties();
    setState(() => _properties = updated);
    try { await updated; } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: DreamlandColors.gold,
      onRefresh: _refresh,
      child: CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(child: _topBar()),
        SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(18, 10, 18, 18), child: _hero())),
        SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 18), child: _searchBar())),
        SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(18, 24, 18, 11), child: SectionHeading(title: t('categories')))),
        SliverToBoxAdapter(child: _categoryGrid()),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 24, 18, 10),
            child: SectionHeading(title: t('featured'), action: t('see_all'), onAction: () => widget.onExplore()),
          ),
        ),
        SliverToBoxAdapter(child: _featuredProperties()),
        SliverToBoxAdapter(child: _trustPanel()),
        const SliverToBoxAdapter(child: SizedBox(height: 26)),
      ],
      ),
    );
  }

  Widget _topBar() => Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
        child: Row(
          children: [
            const BrandMark(),
            const Spacer(),
            _languageButton('EN', 'en'),
            const SizedBox(width: 4),
            _languageButton('मराठी', 'mr'),
            const SizedBox(width: 4),
            _languageButton('हिन्दी', 'hi'),
            const SizedBox(width: 3),
            IconButton(
              onPressed: widget.onSettings,
              tooltip: t('settings'),
              icon: const Icon(Icons.tune_rounded, color: DreamlandColors.navy),
            ),
          ],
        ),
      );

  Widget _languageButton(String label, String code) {
    final selected = widget.locale == code;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => widget.onLocaleChanged(code),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? DreamlandColors.navy : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? DreamlandColors.navy : DreamlandColors.gold.withValues(alpha: 0.25)),
        ),
        child: Text(label, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: selected ? Colors.white : DreamlandColors.navy)),
      ),
    );
  }

  Widget _hero() => Container(
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [DreamlandColors.navy, Color(0xFF103A59), DreamlandColors.blue],
          ),
          boxShadow: [BoxShadow(color: DreamlandColors.navy.withValues(alpha: 0.22), blurRadius: 30, offset: const Offset(0, 16))],
        ),
        child: Stack(
          children: [
            Positioned(right: -72, top: -82, child: _halo(250, DreamlandColors.gold.withValues(alpha: 0.13))),
            Positioned(right: 8, bottom: -105, child: _halo(230, DreamlandColors.cyan.withValues(alpha: 0.13))),
            Positioned(right: 24, top: 34, child: Opacity(opacity: 0.16, child: Image.asset('assets/images/dreamland-emblem.webp', width: 155, height: 155, fit: BoxFit.contain))),
            Padding(
              padding: const EdgeInsets.fromLTRB(23, 25, 23, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: DreamlandColors.gold.withValues(alpha: 0.48)),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.waves_rounded, size: 13, color: DreamlandColors.goldLight), const SizedBox(width: 6), Text(t('collection').toUpperCase(), style: const TextStyle(color: DreamlandColors.cream, fontSize: 9, letterSpacing: 1.6, fontWeight: FontWeight.w900))]),
                  ),
                  const SizedBox(height: 22),
                  Text(t('welcome'), style: const TextStyle(color: Colors.white, fontSize: 29, height: 1.08, fontWeight: FontWeight.w800, letterSpacing: -0.9)),
                  Text(t('welcome2'), style: const TextStyle(color: DreamlandColors.goldLight, fontSize: 31, height: 1.08, fontWeight: FontWeight.w900, letterSpacing: -0.9)),
                  const SizedBox(height: 12),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 255),
                    child: Text(t('hero_subtitle'), style: TextStyle(color: Colors.white.withValues(alpha: 0.78), fontSize: 12.5, height: 1.6, fontWeight: FontWeight.w500)),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: () => widget.onExplore(),
                    icon: const Icon(Icons.arrow_outward_rounded, size: 17),
                    label: Text(t('explore_properties')),
                    style: FilledButton.styleFrom(
                      backgroundColor: DreamlandColors.goldLight,
                      foregroundColor: DreamlandColors.navy,
                      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 19),
                  Row(
                    children: [
                      _heroPoint(Icons.verified_user_outlined, t('verified')),
                      const SizedBox(width: 14),
                      _heroPoint(Icons.lock_outline_rounded, t('private_documents')),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _halo(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color, border: Border.all(color: Colors.white.withValues(alpha: 0.08), width: 1.5)),
      );

  Widget _heroPoint(IconData icon, String text) => Flexible(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: DreamlandColors.goldLight),
            const SizedBox(width: 5),
            Flexible(child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.white.withValues(alpha: 0.72), fontSize: 8.5, fontWeight: FontWeight.w700))),
          ],
        ),
      );

  Widget _searchBar() => GlassPanel(
        radius: 20,
        padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
        child: Row(
          children: [
            const Icon(Icons.search_rounded, color: DreamlandColors.gold, size: 22),
            const SizedBox(width: 9),
            Expanded(
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => widget.onExplore(query: _searchController.text),
                decoration: InputDecoration(
                  hintText: t('search_hint'),
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
            IconButton.filled(
              onPressed: () => widget.onExplore(query: _searchController.text),
              style: IconButton.styleFrom(backgroundColor: DreamlandColors.navy, foregroundColor: DreamlandColors.goldLight),
              icon: const Icon(Icons.arrow_forward_rounded, size: 19),
            ),
          ],
        ),
      );

  Widget _categoryGrid() {
    const entries = [
      ('sea_view', Icons.waves_rounded, Color(0xFF48CAE4)),
      ('highway', Icons.route_rounded, Color(0xFFFCA311)),
      ('agricultural', Icons.energy_savings_leaf_rounded, Color(0xFF7BAE7F)),
      ('residential', Icons.home_work_outlined, Color(0xFFFF758F)),
      ('village_home', Icons.cottage_outlined, Color(0xFFD4A373)),
      ('commercial', Icons.storefront_outlined, Color(0xFF006BA6)),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: GridView.builder(
        itemCount: entries.length,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 11, mainAxisSpacing: 11, childAspectRatio: 2.2),
        itemBuilder: (context, index) {
          final entry = entries[index];
          return InkWell(
            borderRadius: BorderRadius.circular(19),
            onTap: () => widget.onExplore(category: entry.$1),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(19),
                border: Border.all(color: DreamlandColors.navy.withValues(alpha: 0.06)),
                boxShadow: [BoxShadow(color: DreamlandColors.navy.withValues(alpha: 0.035), blurRadius: 14, offset: const Offset(0, 6))],
              ),
              child: Row(
                children: [
                  Container(width: 38, height: 38, decoration: BoxDecoration(color: entry.$3.withValues(alpha: 0.17), borderRadius: BorderRadius.circular(13)), child: Icon(entry.$2, color: entry.$3, size: 20)),
                  const SizedBox(width: 9),
                  Expanded(child: Text(t(entry.$1), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: DreamlandColors.navy, fontSize: 11, fontWeight: FontWeight.w800, height: 1.25))),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _featuredProperties() => SizedBox(
        height: 375,
        child: FutureBuilder<List<PropertyListing>>(
          future: _properties,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator(color: DreamlandColors.gold)));
            }
            if (snapshot.hasError) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: GlassPanel(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.cloud_off_rounded, color: DreamlandColors.coral, size: 29),
                    const SizedBox(height: 8),
                    Text(t('connection_error'), textAlign: TextAlign.center, style: const TextStyle(color: DreamlandColors.navy, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    TextButton(onPressed: () => setState(() => _properties = widget.api.fetchProperties()), child: Text(t('try_again'))),
                  ]),
                ),
              );
            }
            final items = (snapshot.data ?? []).take(4).toList();
            if (items.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: GlassPanel(
                  child: Column(children: [
                    const Icon(Icons.landscape_outlined, color: DreamlandColors.gold, size: 35),
                    const SizedBox(height: 8),
                    Text(t('no_properties'), style: const TextStyle(fontWeight: FontWeight.w900, color: DreamlandColors.navy)),
                    const SizedBox(height: 5),
                    Text(t('no_properties_sub'), textAlign: TextAlign.center, style: const TextStyle(color: DreamlandColors.muted, fontSize: 12, height: 1.5)),
                  ]),
                ),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(width: 13),
              itemBuilder: (context, index) {
                final item = items[index];
                return SizedBox(
                  width: 286,
                  child: PropertyCard(
                    property: item,
                    locale: widget.locale,
                    isSaved: widget.savedIds.contains(item.id),
                    onSave: () => widget.onSave(item.id),
                    onTap: () => widget.onOpenProperty(item),
                    compact: true,
                  ),
                );
              },
            );
          },
        ),
      );

  Widget _trustPanel() => Padding(
        padding: const EdgeInsets.fromLTRB(18, 25, 18, 0),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: DreamlandColors.cream,
            border: Border.all(color: DreamlandColors.gold.withValues(alpha: 0.38)),
          ),
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(width: 48, height: 48, decoration: BoxDecoration(color: DreamlandColors.navy, borderRadius: BorderRadius.circular(15)), child: const Icon(Icons.shield_moon_outlined, color: DreamlandColors.goldLight, size: 24)),
              const SizedBox(width: 13),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t('curated'), style: const TextStyle(color: DreamlandColors.navy, fontSize: 13, fontWeight: FontWeight.w900)), const SizedBox(height: 4), Text(t('account_sub'), style: const TextStyle(color: DreamlandColors.muted, fontSize: 10.5, height: 1.4))])),
            ],
          ),
        ),
      );
}
