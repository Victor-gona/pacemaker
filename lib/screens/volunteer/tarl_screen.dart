import 'package:flutter/material.dart';

import '../../data/services.dart';
import '../../models/app_user.dart';
import '../../models/tarl_camp.dart';
import '../../theme/app_theme.dart';
import '../../widgets/fade_route.dart';
import 'register_learners_screen.dart';
import 'session_updates_screen.dart';

/// The TaRL tab: camp name plus the two things a volunteer does here.
class TarlScreen extends StatefulWidget {
  const TarlScreen({super.key, required this.user});

  final AppUser user;

  @override
  State<TarlScreen> createState() => _TarlScreenState();
}

class _TarlScreenState extends State<TarlScreen> {
  TarlCamp? _camp;

  @override
  void initState() {
    super.initState();
    _loadCamp();
  }

  Future<void> _loadCamp() async {
    try {
      final camp = await tarlRepository.getCamp(widget.user.id);
      if (!mounted) return;
      setState(() => _camp = camp);
    } catch (_) {
      // Leave the school name blank if it fails to load.
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
        children: [
          Row(
            children: [
              const Icon(Icons.menu_book_rounded,
                  size: 44, color: AppColors.red),
              const SizedBox(width: 12),
              Text('TARL CAMP', style: text.titleLarge),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _camp?.schoolName ?? '',
            style: text.bodyMedium?.copyWith(fontSize: 17),
          ),
          const SizedBox(height: 28),
          _TarlAction(
            icon: Icons.add,
            label: 'Enroll learners',
            caption: 'Add learners and record their baseline assessment',
            onTap: () => Navigator.of(context).push(
              fadeRoute(RegisterLearnersScreen(user: widget.user)),
            ),
          ),
          const SizedBox(height: 24),
          _TarlAction(
            icon: Icons.edit_note_rounded,
            label: 'Session Updates',
            caption: 'Update attendance and notes after each session',
            onTap: () => Navigator.of(context).push(
              fadeRoute(SessionUpdatesScreen(user: widget.user)),
            ),
          ),
        ],
      ),
    );
  }
}

class _TarlAction extends StatelessWidget {
  const _TarlAction({
    required this.icon,
    required this.label,
    required this.caption,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String caption;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Material(
          color: AppColors.red,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
            side: const BorderSide(color: AppColors.yellow, width: 1.5),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(4),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Icon(icon, color: Colors.white, size: 26),
                  const SizedBox(width: 10),
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(caption, style: text.bodySmall),
      ],
    );
  }
}