import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/utils/mock_visuals.dart';

class CommerceVisual extends StatelessWidget {
  const CommerceVisual({
    super.key,
    required this.visualKey,
    this.height = 120,
    this.width,
    this.borderRadius = AppSpacing.radiusLg,
    this.iconSize = 36,
  });

  final String visualKey;
  final double height;
  final double? width;
  final double borderRadius;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final visual = MockVisuals.of(visualKey);
    return Container(
      width: width ?? double.infinity,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: visual.gradient,
        ),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -6,
            bottom: -10,
            child: Icon(
              visual.icon,
              size: iconSize * 2.2,
              color: visual.foreground.withOpacity(0.16),
            ),
          ),
          Center(
            child: Icon(
              visual.icon,
              size: iconSize,
              color: visual.foreground,
            ),
          ),
        ],
      ),
    );
  }
}
