import 'package:flutter/material.dart';

import '../../controllers/announcements_controller.dart';
import '../../controllers/assistant_controller.dart';
import '../../models/app_user.dart';
import '../../theme/app_theme.dart';
import 'inbox_screen.dart';
import 'profile_screen.dart';
import 'tarl_screen.dart';
import 'volunteer_home_screen.dart';

/// The volunteer's main frame: four tabs and a bottom navigation bar.
class VolunteerShell extends StatefulWidget {
  const VolunteerShell({super.key, required this.user});

  final AppUser user;

  @override
  State<VolunteerShell> createState() => _VolunteerShellState();
}

class _VolunteerShellState extends State<VolunteerShell> {
  static const int _inboxTab = 2;

  late final AnnouncementsController _announcements =
  AnnouncementsController(widget.user.id);
  late final AssistantController _assistant =
  AssistantController(widget.user);

  int _index = 0;

  @override
  void initState() {
    super.initState();
    _announcements.load();
  }

  @override
  void dispose() {
    _announcements.dispose();
    _assistant.dispose();
    super.dispose();
  }

  void _selectTab(int i) {
    if (_index == _inboxTab && i != _inboxTab) _announcements.leaveInbox();
    setState(() => _index = i);
    if (i == _inboxTab) _announcements.openInbox();
  }

  /// The Inbox icon, with the unread count on it when there is one.
  Widget _inboxIcon(IconData icon, {Color? color}) {
    final count = _announcements.unreadCount;
    return Badge(
      isLabelVisible: count > 0,
      label: Text(count > 9 ? '9+' : '$count'),
      backgroundColor: AppColors.red,
      textColor: Colors.white,
      child: Icon(icon, color: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack keeps each tab's state when switching tabs.
      body: IndexedStack(
        index: _index,
        children: [
          VolunteerHomeScreen(user: widget.user, assistant: _assistant),
          TarlScreen(user: widget.user),
          InboxScreen(controller: _announcements),
          ProfileScreen(user: widget.user),
        ],
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: _announcements,
        builder: (context, _) => NavigationBar(
          selectedIndex: _index,
          backgroundColor: Colors.white,
          indicatorColor: AppColors.yellow,
          onDestinationSelected: _selectTab,
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded, color: AppColors.red),
              label: 'Home',
            ),
            const NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon:
              Icon(Icons.menu_book_rounded, color: AppColors.red),
              label: 'TaRL',
            ),
            NavigationDestination(
              icon: _inboxIcon(Icons.campaign_outlined),
              selectedIcon:
              _inboxIcon(Icons.campaign_rounded, color: AppColors.red),
              label: 'Inbox',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person_rounded, color: AppColors.red),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}