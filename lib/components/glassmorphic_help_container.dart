import 'dart:ui';

import 'package:flutter/material.dart';

class GlassmorphicHelpContainer extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final double blur;

  const GlassmorphicHelpContainer({
    Key? key,
    required this.child,
    this.borderRadius = 0,
    this.blur = 0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            color: Colors.white, // Solid white color for the card
          ),
          child: child,
        ),
      ),
    );
  }
}
