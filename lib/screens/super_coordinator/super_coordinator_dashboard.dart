import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import 'add_school_screen.dart';
import 'schools_list_screen.dart';
import 'create_coordinator_screen.dart';
import 'manage_volunteers_screen.dart';
import 'change_volunteer_school_screen.dart';
import '../coordinator/announcements_menu_screen.dart';

class SuperCoordinatorDashboard extends StatelessWidget {
  const SuperCoordinatorDashboard({
    super.key,
    required this.user,
  });

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Super Coordinator'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () {
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/',
                    (route) => false,
              );
            },
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Text(
              'Welcome, ${user.name}!',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Manage Pacemaker Hub operations.',
              style: TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 24),

            const Text(
              'Management',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            _dashboardCard(
              icon: Icons.school,
              title: 'Register Schools',
              subtitle: 'Add and manage schools',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SchoolsListScreen(),
                  ),
                );
              },
            ),

            _dashboardCard(
              icon: Icons.person_add,
              title: 'Create Coordinator Accounts',
              subtitle: 'Register new coordinators',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CreateCoordinatorScreen(),
                  ),
                );
              },
            ),

            _dashboardCard(
              icon: Icons.people,
              title: 'Manage Volunteers',
              subtitle: 'View and manage volunteers',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ManageVolunteersScreen(),
                  ),
                );
              },
            ),

            _dashboardCard(
              icon: Icons.swap_horiz,
              title: 'Change Volunteer School',
              subtitle: 'Move volunteers between schools',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ChangeVolunteerSchoolScreen(),
                  ),
                );
              },
            ),

            _dashboardCard(
              icon: Icons.campaign,
              title: 'Send Announcements',
              subtitle: 'Send notices to all users',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AnnouncementsMenuScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _dashboardCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(
          icon,
          size: 30,
          color: Colors.blue,
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
