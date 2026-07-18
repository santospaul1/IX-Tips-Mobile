import 'package:flutter/material.dart';

/// Skeleton loading animation — card-shaped placeholders with a shimmer.
/// Renders 5 placeholder cards that match the real prediction card layout,
/// so the transition from loading → data feels seamless.
class ShimmerLoader extends StatefulWidget {
  final int itemCount;

  const ShimmerLoader({super.key, this.itemCount = 5});

  @override
  State<ShimmerLoader> createState() => _ShimmerLoaderState();
}

class _ShimmerLoaderState extends State<ShimmerLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, child) {
        final opacity = 0.3 + 0.3 * (_controller.value < 0.5
            ? _controller.value * 2
            : (1 - _controller.value) * 2);
        return ListView.separated(
          padding: const EdgeInsets.all(12),
          itemCount: widget.itemCount,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (_, i) => _skeletonCard(isDark, opacity),
        );
      },
    );
  }

  Widget _skeletonCard(bool isDark, double opacity) {
    final base = isDark ? Colors.white : Colors.black;
    return Container(
      height: 90,
      decoration: BoxDecoration(
        color: base.withValues(alpha: opacity * 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}

/// Lightweight [AnimatedBuilder] that only rebuilds when the animation ticks.
class AnimatedBuilder extends AnimatedWidget {
  final Widget Function(BuildContext, Widget?) builder;

  const AnimatedBuilder({
    super.key,
    required Animation<double> animation,
    required this.builder,
  }) : super(listenable: animation);

  @override
  Widget build(BuildContext context) => builder(context, null);
}
