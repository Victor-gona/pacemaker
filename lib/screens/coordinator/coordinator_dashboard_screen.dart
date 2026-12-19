import 'package:flutter/material.dart';

import '../../data/services.dart';
import '../../models/app_user.dart';
import '../../theme/app_theme.dart';
import '../../widgets/fade_route.dart';
import '../../widgets/red_action_button.dart';
import '../role_select_screen.dart';
import 'announcements_menu_screen.dart';
import 'check_volunteers_screen.dart';
import 'new_volunteer_screen.dart';
import 'schools_screen.dart';
import 'tarl_progress_screen.dart';
import 'coordinator_reports_screen.dart';

/// The coordinator's home: five things they can do.
class CoordinatorDashboardScreen extends StatelessWidget {
  const CoordinatorDashboardScreen({super.key, required this.user});

  final AppUser user;

  Future<void> _backToRole(BuildContext context) async {
    await authRepository.signOut();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      fadeRoute(const RoleSelectScreen()),
          (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'HELLO ${user.name.toUpperCase()},',
                        style: text.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "Let's see what our fellows are up today",
                        style:
                        text.bodyMedium?.copyWith(color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.field,
                    foregroundColor: AppColors.ink,
                    shape: const StadiumBorder(),
                    padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onPressed: () => _backToRole(context),
                  child: const Text('Back To Role'),
                ),
              ],
            ),
            const SizedBox(height: 32),
            RedActionButton(
              label: 'Check Volunteers',
              icon: Icons.groups_rounded,
              onTap: () => Navigator.of(context)
                  .push(fadeRoute(const CheckVolunteersScreen())),
            ),
            const SizedBox(height: 20),
            RedActionButton(
              label: 'TaRL Progress',
              icon: Icons.trending_up_rounded,
              onTap: () => Navigator.of(context)
                  .push(fadeRoute(const TarlProgressScreen())),
            ),

            const SizedBox(height: 20),
            RedActionButton(
              label: 'Reports',
              icon: Icons.bar_chart_rounded,
              onTap: () => Navigator.of(context).push(
                fadeRoute(const CoordinatorReportsScreen()),
              ),
            ),
            const SizedBox(height: 20),
            RedActionButton(
              label: 'Announcements',
              icon: Icons.campaign_rounded,
              onTap: () => Navigator.of(context)
                  .push(fadeRoute(const AnnouncementsMenuScreen())),
            ),
            const SizedBox(height: 20),
            RedActionButton(
              label: 'New Volunteer',
              icon: Icons.person_add_alt_1_rounded,
              onTap: () => Navigator.of(context)
                  .push(fadeRoute(const NewVolunteerScreen())),
            ),
            const SizedBox(height: 20),
            RedActionButton(
              label: 'Schools',
              icon: Icons.school_rounded,
              onTap: () =>
                  Navigator.of(context).push(fadeRoute(const SchoolsScreen())),
            ),
          ],
        ),
      ),
    );
  }
}