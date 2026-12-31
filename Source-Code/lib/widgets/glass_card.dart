import 'dart:ui';

import 'package:material_ui/material_ui.dart';

class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 20,
    this.blur = 12,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double blur;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(borderRadius);

    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: radius,
            color: (isDark ? Colors.white : Colors.white)
                .withValues(alpha: isDark ? 0.08 : 0.65),
            border: Border.all(
              color: Colors.white.withValues(alpha: isDark ? 0.14 : 0.8),
              width: 1,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
