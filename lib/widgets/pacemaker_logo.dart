import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Shows assets/images/pacemaker_logo.png once you add it.
/// Until then, a placeholder icon appears so the app still runs.
class PacemakerLogo extends StatelessWidget {
  const PacemakerLogo({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/pacemaker_logo.jpg',
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => Icon(
        Icons.volunteer_activism,
        size: size,
        color: AppColors.red,
      ),
    );
  }
}