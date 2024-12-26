import 'package:flutter/material.dart';
import 'package:jugad_junction/theme/theme.dart';

class PremiumCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final bool useGlassmorphism;

  const PremiumCard({
    Key? key,
    required this.child,
    this.padding,
    this.useGlassmorphism = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppTheme.mediumAnimationDuration,
      decoration: BoxDecoration(
        color: useGlassmorphism
            ? Colors.white
                .withOpacity(0.2) // Semi-transparent white for glassmorphism
            : AppTheme
                .cardTheme.color, // Use a solid color if glassmorphism is off
        borderRadius: BorderRadius.circular(20),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: padding ?? const EdgeInsets.all(AppTheme.mediumSpacing),
          child: child,
        ),
      ),
    );
  }
}
