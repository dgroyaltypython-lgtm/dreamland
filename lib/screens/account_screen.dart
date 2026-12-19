import 'package:material_ui/material_ui.dart';

import '../app_strings.dart';
import '../theme/dreamland_theme.dart';
import '../widgets/brand_mark.dart';
import '../widgets/glass_panel.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key, required this.baseUrl, required this.locale, required this.onOpenPortal, required this.onSettings, required this.onLocaleChanged});

  final String baseUrl;
  final String locale;
  final void Function(String route, String title) onOpenPortal;
  final VoidCallback onSettings;
  final ValueChanged<String> onLocaleChanged;

  String t(String key) => AppStrings.get(locale, key);

  @override
  Widget build(BuildContext context) => CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(19, 24, 19, 10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t('account'), style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w900, color: DreamlandColors.navy, letterSpacing: -0.8)),
                const SizedBox(height: 5),
                Text(t('account_sub'), style: const TextStyle(color: DreamlandColors.muted, fontSize: 12, height: 1.45)),
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(26), gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [DreamlandColors.navy, DreamlandColors.navySoft, DreamlandColors.blue])),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const BrandMark(onDark: true),
                    const SizedBox(height: 18),
                    Text(t('logout'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
                    const SizedBox(height: 6),
                    Text(t('account_sub'), style: const TextStyle(color: Colors.white70, fontSize: 11, height: 1.45)),
                    const SizedBox(height: 17),
                    Row(children: [
                      Expanded(child: _heroButton(t('sign_in'), Icons.login_rounded, () => onOpenPortal('/accounts/login/', t('sign_in')), filled: true)),
                      const SizedBox(width: 9),
                      Expanded(child: _heroButton(t('create_account'), Icons.person_add_alt_1_rounded, () => onOpenPortal('/accounts/register/', t('create_account')))),
                    ]),
                  ]),
                ),
                const SizedBox(height: 22),
                Text(t('settings'), style: const TextStyle(color: DreamlandColors.navy, fontWeight: FontWeight.w900, fontSize: 16)),
                const SizedBox(height: 11),
                GlassPanel(
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                  child: Column(children: [
                    _action(Icons.landscape_outlined, t('sell_land'), t('list_property_hint'), () => onOpenPortal('/properties/new/', t('sell_land'))),
                    const Divider(height: 1, color: Color(0x1A081A30)),
                    _action(Icons.dashboard_outlined, t('dashboard'), t('dashboard_hint'), () => onOpenPortal('/dashboard/', t('dashboard'))),
                    const Divider(height: 1, color: Color(0x1A081A30)),
                    _action(Icons.lock_outline_rounded, t('manage_documents'), t('docs_hint'), () => onOpenPortal('/properties/my-access/', t('manage_documents'))),
                    const Divider(height: 1, color: Color(0x1A081A30)),
                    _action(Icons.tune_rounded, t('change_url'), baseUrl, onSettings),
                  ]),
                ),
                const SizedBox(height: 22),
                Text(t('select_language'), style: const TextStyle(color: DreamlandColors.navy, fontWeight: FontWeight.w900, fontSize: 16)),
                const SizedBox(height: 10),
                GlassPanel(
                  child: Row(children: [
                    Expanded(child: _language('English', 'en')),
                    Expanded(child: _language('मराठी', 'mr')),
                    Expanded(child: _language('हिन्दी', 'hi')),
                  ]),
                ),
                const SizedBox(height: 18),
                Center(child: Text('DREAM • INVEST • OWN', style: TextStyle(color: DreamlandColors.gold.withValues(alpha: 0.95), fontWeight: FontWeight.w900, letterSpacing: 3, fontSize: 10))),
                const SizedBox(height: 22),
              ]),
            ),
          ),
        ],
      );

  Widget _heroButton(String label, IconData icon, VoidCallback onTap, {bool filled = false}) => OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 16),
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        style: OutlinedButton.styleFrom(
          foregroundColor: filled ? DreamlandColors.navy : DreamlandColors.cream,
          backgroundColor: filled ? DreamlandColors.goldLight : Colors.white.withValues(alpha: 0.08),
          side: BorderSide(color: filled ? DreamlandColors.goldLight : Colors.white.withValues(alpha: 0.32)),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 10),
        ),
      );

  Widget _action(IconData icon, String title, String subtitle, VoidCallback onTap) => ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
        leading: Container(width: 39, height: 39, decoration: BoxDecoration(color: DreamlandColors.cream, borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: DreamlandColors.navy, size: 19)),
        title: Text(title, style: const TextStyle(color: DreamlandColors.navy, fontSize: 12, fontWeight: FontWeight.w900)),
        subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: DreamlandColors.muted, fontSize: 10)),
        trailing: const Icon(Icons.chevron_right_rounded, color: DreamlandColors.gold),
        onTap: onTap,
      );

  Widget _language(String label, String code) {
    final selected = locale == code;
    return InkWell(
      onTap: () => onLocaleChanged(code),
      borderRadius: BorderRadius.circular(13),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(color: selected ? DreamlandColors.navy : Colors.transparent, borderRadius: BorderRadius.circular(13)),
        child: Center(child: Text(label, style: TextStyle(color: selected ? Colors.white : DreamlandColors.navy, fontWeight: FontWeight.w900, fontSize: 11))),
      ),
    );
  }
}
