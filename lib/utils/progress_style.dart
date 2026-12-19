import 'package:flutter/material.dart';

import '../models/tarl_session.dart';
import '../theme/app_theme.dart';

/// The colour and arrow used for each progress rating.
Color progressColor(Progress p) => switch (p) {
  Progress.improving => const Color(0xFF34C759),
  Progress.noChange => const Color(0xFFE0B400),
  Progress.notImproving => AppColors.red,
};

IconData progressIcon(Progress p) => switch (p) {
  Progress.improving => Icons.trending_up_rounded,
  Progress.noChange => Icons.trending_flat_rounded,
  Progress.notImproving => Icons.trending_down_rounded,
};