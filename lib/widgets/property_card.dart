import 'package:material_ui/material_ui.dart';

import '../app_strings.dart';
import '../models/property_listing.dart';
import '../theme/dreamland_theme.dart';

class PropertyCard extends StatelessWidget {
  const PropertyCard({
    super.key,
    required this.property,
    required this.locale,
    required this.isSaved,
    required this.onTap,
    required this.onSave,
    this.compact = false,
  });

  final PropertyListing property;
  final String locale;
  final bool isSaved;
  final VoidCallback onTap;
  final VoidCallback onSave;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final imageHeight = compact ? 142.0 : 188.0;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: DreamlandColors.navy.withValues(alpha: 0.07)),
            boxShadow: [
              BoxShadow(color: DreamlandColors.navy.withValues(alpha: 0.06), blurRadius: 22, offset: const Offset(0, 10)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  SizedBox(
                    height: imageHeight,
                    width: double.infinity,
                    child: _PropertyImage(url: property.image),
                  ),
                  Positioned(
                    left: 12,
                    top: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                      decoration: BoxDecoration(
                        color: DreamlandColors.navy.withValues(alpha: 0.78),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
                      ),
                      child: Text(
                        property.categoryLabel.isEmpty ? AppStrings.category(locale, property.category) : property.categoryLabel,
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.3),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 11,
                    top: 11,
                    child: Material(
                      color: Colors.white.withValues(alpha: 0.91),
                      shape: const CircleBorder(),
                      child: IconButton(
                        constraints: const BoxConstraints.tightFor(width: 38, height: 38),
                        padding: EdgeInsets.zero,
                        onPressed: onSave,
                        icon: Icon(
                          isSaved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          color: isSaved ? DreamlandColors.coral : DreamlandColors.navy,
                          size: 19,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 11,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: DreamlandColors.cream.withValues(alpha: 0.96),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.verified_rounded, color: DreamlandColors.navy, size: 14),
                          const SizedBox(width: 5),
                          Text(AppStrings.get(locale, 'verified'), style: const TextStyle(color: DreamlandColors.navy, fontSize: 9, fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: EdgeInsets.all(compact ? 13 : 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(property.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: compact ? 15 : 17, fontWeight: FontWeight.w800, color: DreamlandColors.navy, height: 1.2)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, size: 15, color: DreamlandColors.gold),
                        const SizedBox(width: 4),
                        Expanded(child: Text(property.location, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: DreamlandColors.muted, fontWeight: FontWeight.w600))),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(AppStrings.get(locale, 'price'), style: const TextStyle(fontSize: 10, color: DreamlandColors.muted)),
                              const SizedBox(height: 3),
                              Text(formatRupees(property.price), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: DreamlandColors.navy, letterSpacing: -0.4)),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(color: DreamlandColors.cream.withValues(alpha: 0.72), borderRadius: BorderRadius.circular(12)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(AppStrings.get(locale, 'area'), style: const TextStyle(fontSize: 9, color: DreamlandColors.muted)),
                              const SizedBox(height: 2),
                              Text('${property.area} ${areaUnitLabel(locale, property.areaUnit)}', style: const TextStyle(fontSize: 11, color: DreamlandColors.navy, fontWeight: FontWeight.w800)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PropertyImage extends StatelessWidget {
  const _PropertyImage({this.url});
  final String? url;

  @override
  Widget build(BuildContext context) {
    if (url == null || url!.isEmpty) return _fallback();
    return Image.network(
      url!,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stack) => _fallback(),
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : Stack(
              fit: StackFit.expand,
              children: [
                _fallback(),
                Center(child: CircularProgressIndicator(value: progress.expectedTotalBytes == null ? null : progress.cumulativeBytesLoaded / progress.expectedTotalBytes!, color: DreamlandColors.gold, strokeWidth: 2)),
              ],
            ),
    );
  }

  Widget _fallback() => Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [DreamlandColors.navySoft, DreamlandColors.blue, DreamlandColors.cyan]),
        ),
        child: const Center(child: Icon(Icons.waves_rounded, color: Colors.white70, size: 48)),
      );
}
