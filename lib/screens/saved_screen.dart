import 'package:material_ui/material_ui.dart';

import '../api/dreamland_api.dart';
import '../app_strings.dart';
import '../models/property_listing.dart';
import '../theme/dreamland_theme.dart';
import '../widgets/glass_panel.dart';
import '../widgets/property_card.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key, required this.api, required this.locale, required this.savedIds, required this.onSave, required this.onOpenProperty});
  final DreamlandApi api;
  final String locale;
  final Set<int> savedIds;
  final ValueChanged<int> onSave;
  final ValueChanged<PropertyListing> onOpenProperty;

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  late Future<List<PropertyListing>> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.api.fetchProperties();
  }

  @override
  void didUpdateWidget(covariant SavedScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.api.baseUrl != widget.api.baseUrl) _future = widget.api.fetchProperties();
  }

  String t(String key) => AppStrings.get(widget.locale, key);

  Future<void> _refresh() async {
    final updated = widget.api.fetchProperties();
    setState(() => _future = updated);
    try { await updated; } catch (_) {}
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
              padding: const EdgeInsets.fromLTRB(19, 25, 19, 18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t('saved_title'), style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w900, color: DreamlandColors.navy, letterSpacing: -0.8)),
                const SizedBox(height: 5),
                Text(t('saved_sub'), style: const TextStyle(color: DreamlandColors.muted, fontSize: 12)),
              ]),
            ),
          ),
          SliverPadding(padding: const EdgeInsets.fromLTRB(18, 0, 18, 26), sliver: SliverToBoxAdapter(child: _items())),
        ],
        ),
      );

  Widget _items() => FutureBuilder<List<PropertyListing>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Padding(padding: EdgeInsets.all(50), child: Center(child: CircularProgressIndicator(color: DreamlandColors.gold)));
          if (snapshot.hasError) return GlassPanel(child: Column(children: [const Icon(Icons.cloud_off_rounded, color: DreamlandColors.coral, size: 32), const SizedBox(height: 8), Text(t('connection_error')), TextButton(onPressed: () => setState(() => _future = widget.api.fetchProperties()), child: Text(t('retry')))]));
          final items = (snapshot.data ?? []).where((item) => widget.savedIds.contains(item.id)).toList();
          if (items.isEmpty) return GlassPanel(child: Column(children: [const Icon(Icons.bookmark_border_rounded, size: 38, color: DreamlandColors.gold), const SizedBox(height: 10), Text(t('empty_saved'), style: const TextStyle(color: DreamlandColors.navy, fontWeight: FontWeight.w800)), const SizedBox(height: 6), Text(t('saved_sub'), textAlign: TextAlign.center, style: const TextStyle(color: DreamlandColors.muted, fontSize: 11))]));
          return Column(children: [for (final item in items) ...[PropertyCard(property: item, locale: widget.locale, isSaved: true, onSave: () => widget.onSave(item.id), onTap: () => widget.onOpenProperty(item)), const SizedBox(height: 15)]]);
        },
      );
}
