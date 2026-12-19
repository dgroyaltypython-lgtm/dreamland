import 'package:material_ui/material_ui.dart';

import '../api/dreamland_api.dart';
import '../app_strings.dart';
import '../models/property_listing.dart';
import '../theme/dreamland_theme.dart';
import '../widgets/glass_panel.dart';
import 'portal_webview_screen.dart';

class PropertyDetailScreen extends StatefulWidget {
  const PropertyDetailScreen({
    super.key,
    required this.api,
    required this.baseUrl,
    required this.property,
    required this.locale,
    required this.isSaved,
    required this.onSave,
  });

  final DreamlandApi api;
  final String baseUrl;
  final PropertyListing property;
  final String locale;
  final bool isSaved;
  final VoidCallback onSave;

  @override
  State<PropertyDetailScreen> createState() => _PropertyDetailScreenState();
}

class _PropertyDetailScreenState extends State<PropertyDetailScreen> {
  late Future<PropertyListing> _future;
  late bool _savedLocal;
  String t(String key) => AppStrings.get(widget.locale, key);

  @override
  void initState() {
    super.initState();
    _savedLocal = widget.isSaved;
    _future = widget.api.fetchProperty(widget.property.slug);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: DreamlandColors.paper,
        body: FutureBuilder<PropertyListing>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: DreamlandColors.gold));
            if (snapshot.hasError || !snapshot.hasData) {
              return SafeArea(child: Column(children: [AppBar(), const Spacer(), const Icon(Icons.cloud_off_rounded, size: 42, color: DreamlandColors.coral), const SizedBox(height: 12), Text(t('connection_error')), TextButton(onPressed: () => setState(() => _future = widget.api.fetchProperty(widget.property.slug)), child: Text(t('retry'))), const Spacer()]));
            }
            final property = snapshot.data!;
            return _content(property);
          },
        ),
      );

  Widget _content(PropertyListing property) => CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 270,
            pinned: true,
            backgroundColor: DreamlandColors.navy,
            foregroundColor: Colors.white,
            actions: [
              IconButton(onPressed: () { setState(() => _savedLocal = !_savedLocal); widget.onSave(); }, icon: Icon(_savedLocal ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: _savedLocal ? DreamlandColors.rose : Colors.white)),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(fit: StackFit.expand, children: [
                if (property.image != null && property.image!.isNotEmpty)
                  Image.network(property.image!, fit: BoxFit.cover, errorBuilder: (_, _, _) => _imageFallback())
                else
                  _imageFallback(),
                const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x33000000), Color(0xDD081A30)], stops: [0.2, 1]))),
                Positioned(left: 20, right: 20, bottom: 24, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7), decoration: BoxDecoration(color: DreamlandColors.goldLight, borderRadius: BorderRadius.circular(20)), child: Text(AppStrings.category(widget.locale, property.category), style: const TextStyle(color: DreamlandColors.navy, fontSize: 10, fontWeight: FontWeight.w900))),
                  const SizedBox(height: 10),
                  Text(property.title, style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w900, height: 1.13)),
                  const SizedBox(height: 7),
                  Row(children: [const Icon(Icons.location_on_outlined, color: DreamlandColors.goldLight, size: 16), const SizedBox(width: 4), Expanded(child: Text(property.location, style: const TextStyle(color: Colors.white70, fontSize: 12)))]),
                ])),
              ]),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _priceArea(property),
                const SizedBox(height: 19),
                Text(t('details'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: DreamlandColors.navy)),
                const SizedBox(height: 11),
                if (property.description.isNotEmpty) Text(property.description, style: const TextStyle(fontSize: 13, color: DreamlandColors.muted, height: 1.65)),
                const SizedBox(height: 18),
                if (property.highlights.isNotEmpty) ...[
                  Text(
                    t('highlights'),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: DreamlandColors.navy),
                  ),
                  const SizedBox(height: 10),
                  ...property.highlights.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 9),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.check_circle_rounded, color: DreamlandColors.gold, size: 17),
                          const SizedBox(width: 9),
                          Expanded(child: Text(item, style: const TextStyle(color: DreamlandColors.ink, fontSize: 12, height: 1.4))),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 15),
                _amenities(property),
                const SizedBox(height: 19),
                if (property.documents.isNotEmpty) ...[
                  Text(
                    t('documents'),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: DreamlandColors.navy),
                  ),
                  const SizedBox(height: 10),
                  ...property.documents.map(
                    (doc) => Padding(
                      padding: const EdgeInsets.only(bottom: 9),
                      child: GlassPanel(
                        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
                        radius: 16,
                        child: Row(
                          children: [
                            const Icon(Icons.description_outlined, color: DreamlandColors.gold, size: 20),
                            const SizedBox(width: 10),
                            Expanded(child: Text(doc.name, style: const TextStyle(color: DreamlandColors.navy, fontSize: 12, fontWeight: FontWeight.w700))),
                            Text(formatRupees(doc.accessPrice), style: const TextStyle(color: DreamlandColors.navy, fontWeight: FontWeight.w900, fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                ],
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(color: DreamlandColors.cream, borderRadius: BorderRadius.circular(19), border: Border.all(color: DreamlandColors.gold.withValues(alpha: 0.4))),
                  child: Row(children: [const Icon(Icons.lock_outline_rounded, color: DreamlandColors.navy, size: 21), const SizedBox(width: 10), Expanded(child: Text(t('private_documents'), style: const TextStyle(color: DreamlandColors.navy, fontSize: 11, fontWeight: FontWeight.w800)))]),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PortalWebViewScreen(baseUrl: widget.baseUrl, route: '/properties/${property.slug}/', locale: widget.locale, title: t('view_on_portal')))),
                    icon: const Icon(Icons.open_in_new_rounded, size: 18),
                    label: Text(t('view_on_portal')),
                    style: FilledButton.styleFrom(backgroundColor: DreamlandColors.navy, foregroundColor: DreamlandColors.goldLight, padding: const EdgeInsets.symmetric(vertical: 17), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
                  ),
                ),
                const SizedBox(height: 8),
                Center(child: Text(t('verified'), style: const TextStyle(color: DreamlandColors.muted, fontSize: 10, fontWeight: FontWeight.w600))),
              ]),
            ),
          ),
        ],
      );

  Widget _imageFallback() => Container(decoration: const BoxDecoration(gradient: LinearGradient(colors: [DreamlandColors.navySoft, DreamlandColors.blue])), child: const Center(child: Icon(Icons.waves_rounded, size: 70, color: Colors.white70)));

  Widget _priceArea(PropertyListing property) => GlassPanel(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t('price'), style: const TextStyle(color: DreamlandColors.muted, fontSize: 10)), const SizedBox(height: 4), Text(formatRupees(property.price), style: const TextStyle(color: DreamlandColors.navy, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: -0.8)), const SizedBox(height: 3), Text(t(property.negotiable ? 'negotiable' : 'not_negotiable'), style: const TextStyle(color: DreamlandColors.blue, fontSize: 10, fontWeight: FontWeight.w800))])),
          Container(width: 1, height: 56, color: DreamlandColors.gold.withValues(alpha: 0.3)),
          const SizedBox(width: 15),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t('area'), style: const TextStyle(color: DreamlandColors.muted, fontSize: 10)), const SizedBox(height: 5), Text('${property.area} ${areaUnitLabel(widget.locale, property.areaUnit)}', style: const TextStyle(color: DreamlandColors.navy, fontSize: 16, fontWeight: FontWeight.w900)), const SizedBox(height: 3), Text(property.district, style: const TextStyle(color: DreamlandColors.blue, fontSize: 10, fontWeight: FontWeight.w800))])),
        ]),
      );

  Widget _amenities(PropertyListing property) => Wrap(spacing: 8, runSpacing: 8, children: [
        if (property.roadAccess.isNotEmpty) _amenity(Icons.add_road_rounded, property.roadAccess),
        if (property.waterAvailable) _amenity(Icons.water_drop_outlined, t('water')),
        if (property.electricityAvailable) _amenity(Icons.bolt_rounded, t('electricity')),
      ]);

  Widget _amenity(IconData icon, String label) => Container(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: DreamlandColors.navy.withValues(alpha: 0.08))), child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 15, color: DreamlandColors.gold), const SizedBox(width: 6), Text(label, style: const TextStyle(color: DreamlandColors.navy, fontSize: 10, fontWeight: FontWeight.w700))]));
}
