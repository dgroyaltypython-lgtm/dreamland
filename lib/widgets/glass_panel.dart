import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../theme/dreamland_theme.dart';

class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 24,
    this.borderColor,
    this.tint = Colors.white,
    this.blur = 12,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? borderColor;
  final Color tint;
  final double blur;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.74),
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(color: borderColor ?? Colors.white.withValues(alpha: 0.78)),
              boxShadow: [
                BoxShadow(
                  color: DreamlandColors.navy.withValues(alpha: 0.07),
                  blurRadius: 26,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: child,
          ),
        ),
      );
}
