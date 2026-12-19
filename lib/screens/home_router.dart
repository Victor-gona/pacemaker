
import 'package:flutter/material.dart';

import '../models/app_user.dart';
import 'coordinator/coordinator_dashboard_screen.dart';
import 'volunteer/volunteer_shell.dart';
import 'super_coordinator/super_coordinator_dashboard.dart';

Widget homeFor(AppUser user) => switch (user.role) {
  UserRole.volunteer => VolunteerShell(user: user),
  UserRole.coordinator => CoordinatorDashboardScreen(user: user),
  UserRole.superCoordinator =>
      SuperCoordinatorDashboard(user: user),
};
