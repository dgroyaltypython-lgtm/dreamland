import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/dreamland_api.dart';
import '../app_strings.dart';
import '../models/property_listing.dart';
import '../theme/dreamland_theme.dart';
import 'account_screen.dart';
import 'discover_screen.dart';
import 'explore_screen.dart';
import 'portal_webview_screen.dart';
import 'property_detail_screen.dart';
import 'saved_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.baseUrl, required this.locale, required this.onLocaleChanged, required this.onOpenSettings});
  final String baseUrl;
  final String locale;
  final ValueChanged<String> onLocaleChanged;
  final VoidCallback onOpenSettings;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;
  int _exploreRequestId = 0;
  String _searchPrefill = '';
  String _categoryPrefill = '';
  Set<int> _savedIds = {};
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final ids = await _preferences.getStringList('saved_property_ids') ?? [];
    if (mounted) setState(() => _savedIds = ids.map((item) => int.tryParse(item) ?? -1).where((id) => id > 0).toSet());
  }

  Future<void> _toggleSaved(int id) async {
    setState(() {
      if (_savedIds.contains(id)) {
        _savedIds.remove(id);
      } else {
        _savedIds.add(id);
      }
    });
    await _preferences.setStringList('saved_property_ids', _savedIds.map((id) => id.toString()).toList());
  }

  String t(String key) => AppStrings.get(widget.locale, key);

  void _goExplore({String? query, String? category}) {
    setState(() {
      _searchPrefill = query ?? '';
      _categoryPrefill = category ?? '';
      _exploreRequestId += 1;
      _tab = 1;
    });
  }

  void _openProperty(PropertyListing property) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => PropertyDetailScreen(
      api: DreamlandApi(widget.baseUrl),
      baseUrl: widget.baseUrl,
      property: property,
      locale: widget.locale,
      isSaved: _savedIds.contains(property.id),
      onSave: () => _toggleSaved(property.id),
    )));
  }

  void _openPortal(String route, String title) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => PortalWebViewScreen(baseUrl: widget.baseUrl, route: route, locale: widget.locale, title: title)));
  }

  @override
  Widget build(BuildContext context) {
    final api = DreamlandApi(widget.baseUrl);
    final pages = [
      DiscoverScreen(
        key: const ValueKey('discover'), api: api, locale: widget.locale, savedIds: _savedIds,
        onSave: _toggleSaved, onOpenProperty: _openProperty, onExplore: _goExplore, onSettings: widget.onOpenSettings, onLocaleChanged: widget.onLocaleChanged,
      ),
      ExploreScreen(
        key: ValueKey('explore-$_exploreRequestId'), api: api, locale: widget.locale, savedIds: _savedIds,
        onSave: _toggleSaved, onOpenProperty: _openProperty, initialSearch: _searchPrefill, initialCategory: _categoryPrefill,
      ),
      SavedScreen(
        key: const ValueKey('saved'), api: api, locale: widget.locale, savedIds: _savedIds,
        onSave: _toggleSaved, onOpenProperty: _openProperty,
      ),
      AccountScreen(
        key: const ValueKey('account'), baseUrl: widget.baseUrl, locale: widget.locale,
        onOpenPortal: _openPortal, onSettings: widget.onOpenSettings, onLocaleChanged: widget.onLocaleChanged,
      ),
    ];

    return Scaffold(
      backgroundColor: DreamlandColors.paper,
      body: SafeArea(bottom: false, child: IndexedStack(index: _tab, children: pages)),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.96),
          border: Border(top: BorderSide(color: DreamlandColors.navy.withValues(alpha: 0.07))),
          boxShadow: [BoxShadow(color: DreamlandColors.navy.withValues(alpha: 0.07), blurRadius: 18, offset: const Offset(0, -5))],
        ),
        child: NavigationBar(
          height: 70,
          selectedIndex: _tab,
          backgroundColor: Colors.transparent,
          indicatorColor: DreamlandColors.goldLight.withValues(alpha: 0.28),
          onDestinationSelected: (index) => setState(() => _tab = index),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: [
            NavigationDestination(icon: const Icon(Icons.explore_outlined), selectedIcon: const Icon(Icons.explore_rounded), label: t('discover')),
            NavigationDestination(icon: const Icon(Icons.search_rounded), selectedIcon: const Icon(Icons.travel_explore_rounded), label: t('explore')),
            NavigationDestination(icon: const Icon(Icons.favorite_border_rounded), selectedIcon: const Icon(Icons.favorite_rounded), label: t('saved')),
            NavigationDestination(icon: const Icon(Icons.person_outline_rounded), selectedIcon: const Icon(Icons.person_rounded), label: t('account')),
          ],
        ),
      ),
    );
  }
}
