import 'package:material_ui/material_ui.dart';

import '../theme/dreamland_theme.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.compact = false, this.onDark = false});
  final bool compact;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: compact ? 46 : 54,
          height: compact ? 46 : 54,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF9EC),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: DreamlandColors.gold.withValues(alpha: 0.7)),
            boxShadow: [
              BoxShadow(color: DreamlandColors.gold.withValues(alpha: 0.15), blurRadius: 18),
            ],
          ),
          child: Image.asset('assets/images/dreamland-emblem.webp', fit: BoxFit.contain),
        ),
        if (!compact) ...[
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'DREAMLAND',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2.4,
                  color: onDark ? Colors.white : DreamlandColors.navy,
                  height: 1.05,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'THE REAL PROPERTIES',
                style: TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2.1,
                  color: onDark ? DreamlandColors.goldLight : DreamlandColors.gold,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
