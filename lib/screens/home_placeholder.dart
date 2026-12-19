import 'package:flutter/material.dart';

import '../data/services.dart';
import '../models/app_user.dart';
import '../theme/app_theme.dart';
import 'role_select_screen.dart';

/// Temporary landing screen. Next step: replace the volunteer version
/// with the real Home (attendance card, bottom navigation).
class HomePlaceholder extends StatelessWidget {
  const HomePlaceholder({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final subtitle = user.role == UserRole.volunteer
        ? 'Have a great day teaching'
        : '${user.role.label} section coming soon';

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('WELCOME ${user.name.toUpperCase()},',
                  style: text.titleMedium),
              Text(subtitle,
                  style: text.bodyMedium?.copyWith(color: AppColors.muted)),
              const Spacer(),
              TextButton(
                onPressed: () async {
                  await authRepository.signOut();
                  if (!context.mounted) return;
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                        builder: (_) => const RoleSelectScreen()),
                        (_) => false,
                  );
                },
                child: const Text('Log out'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}