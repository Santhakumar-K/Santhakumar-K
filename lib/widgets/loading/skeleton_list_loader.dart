import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

class SkeletonListLoader extends StatefulWidget {
  const SkeletonListLoader({super.key, this.itemCount = 5});

  final int itemCount;

  @override
  State<SkeletonListLoader> createState() => _SkeletonListLoaderState();
}

class _SkeletonListLoaderState extends State<SkeletonListLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Column(
          children: List.generate(widget.itemCount, (index) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: _SkeletonTile(progress: (_controller.value + index * 0.1) % 1),
            );
          }),
        );
      },
    );
  }
}

class _SkeletonTile extends StatelessWidget {
  const _SkeletonTile({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final baseColor = Colors.white;
    final highlightColor = AppColors.teal.withOpacity(0.25);

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 92,
        decoration: const BoxDecoration(color: Colors.white),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [baseColor, baseColor, highlightColor, baseColor],
                    stops: [
                      (progress - 0.3).clamp(0.0, 1.0),
                      (progress - 0.1).clamp(0.0, 1.0),
                      progress,
                      (progress + 0.3).clamp(0.0, 1.0),
                    ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.teal.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          height: 16,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: AppColors.navy.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        Container(
                          height: 12,
                          width: MediaQuery.of(context).size.width * 0.4,
                          decoration: BoxDecoration(
                            color: AppColors.navy.withOpacity(0.06),
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: AppColors.green.withOpacity(0.2),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
