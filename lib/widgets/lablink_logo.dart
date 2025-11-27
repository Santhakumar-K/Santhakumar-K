import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_colors.dart';

class LabLinkLogo extends StatelessWidget {
  const LabLinkLogo({super.key, this.size = 180, this.showTitle = true});

  final double size;
  final bool showTitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppColors.heroGlowGradient,
            boxShadow: [
              BoxShadow(
                color: AppColors.teal.withOpacity(0.35),
                blurRadius: 32,
                spreadRadius: 2,
              ),
            ],
          ),
          padding: const EdgeInsets.all(18),
          child: DecoratedBox(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: SvgPicture.asset(
                'assets/logo/lablink_logo.svg',
                semanticsLabel: 'LabLink logo',
              ),
            ),
          ),
        ),
        if (showTitle) ...[
          const SizedBox(height: 24),
          Text(
            'LabLink',
            style: theme.textTheme.headlineMedium?.copyWith(
              color: AppColors.navy,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
          Text(
            'Bridging research teams everywhere',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.teal,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }
}
