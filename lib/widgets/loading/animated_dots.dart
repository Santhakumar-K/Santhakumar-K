import 'package:flutter/material.dart';

class AnimatedDots extends StatefulWidget {
  const AnimatedDots({super.key, this.color, this.size = 8});

  final Color? color;
  final double size;

  @override
  State<AnimatedDots> createState() => _AnimatedDotsState();
}

class _AnimatedDotsState extends State<AnimatedDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? Theme.of(context).colorScheme.primary;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (index) {
            final progress = (_controller.value + (index * 0.2)) % 1.0;
            final opacity = 0.3 + (progress > 0.5 ? 1 - progress : progress);
            final normalizedOpacity = opacity.clamp(0.3, 1.0);
            return Container(
              width: widget.size,
              height: widget.size,
              margin: EdgeInsets.symmetric(horizontal: widget.size * 0.4),
              decoration: BoxDecoration(
                color: color.withOpacity(normalizedOpacity.toDouble()),
                shape: BoxShape.circle,
              ),
            );
          }),
        );
      },
    );
  }
}
