import 'package:flutter/material.dart';

import '../../widgets/fade_route.dart';
import '../../widgets/pacemaker_logo.dart';
import '../../widgets/red_action_button.dart';
import 'new_announcement_screen.dart';
import 'recent_announcements_screen.dart';

/// Announcements: write a new one, or look at the ones already sent.
class AnnouncementsMenuScreen extends StatelessWidget {
  const AnnouncementsMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            const Center(child: PacemakerLogo(size: 150)),
            const SizedBox(height: 36),
            RedActionButton(
              label: 'Create New Announcement',
              icon: Icons.edit_note_rounded,
              onTap: () => Navigator.of(context)
                  .push(fadeRoute(const NewAnnouncementScreen())),
            ),
            const SizedBox(height: 24),
            RedActionButton(
              label: 'Recent Announcements',
              icon: Icons.history_rounded,
              onTap: () => Navigator.of(context)
                  .push(fadeRoute(const RecentAnnouncementsScreen())),
            ),
          ],
        ),
      ),
    );
  }
}