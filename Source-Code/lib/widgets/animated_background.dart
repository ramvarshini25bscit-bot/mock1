import 'package:material_ui/material_ui.dart';

class AnimatedGradientBackground extends StatefulWidget {
  const AnimatedGradientBackground({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  State<AnimatedGradientBackground> createState() =>
      _AnimatedGradientBackgroundState();
}

class _AnimatedGradientBackgroundState extends State<AnimatedGradientBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final startColors = isDark
        ? const [Color(0xFF1F1111), Color(0xFF100C0C)]
        : const [Color(0xFFFFF5F5), Color(0xFFF6ECEC)];
    final endColors = isDark
        ? const [Color(0xFF291414), Color(0xFF141016)]
        : const [Color(0xFFFFEBEB), Color(0xFFFCE4EC)];

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.lerp(
                Alignment.topLeft,
                Alignment.topRight,
                t,
              )!,
              end: Alignment.lerp(
                Alignment.bottomRight,
                Alignment.bottomLeft,
                t,
              )!,
              colors: [
                Color.lerp(startColors[0], endColors[0], t)!,
                Color.lerp(startColors[1], endColors[1], t)!,
              ],
            ),
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
