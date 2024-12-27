import 'dart:ui';

import 'package:flutter/material.dart';

class GlassmorphicHelpContainer extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final double blur;
  final double border;

  const GlassmorphicHelpContainer({
    Key? key,
    required this.child,
    this.borderRadius = 20,
    this.blur = 20,
    this.border = 2,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 51),
            Colors.white.withValues(alpha: 13),
          ],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 51),
          width: border,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 25),
            blurRadius: blur,
            spreadRadius: 5,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: child,
        ),
      ),
    );
  }
}
