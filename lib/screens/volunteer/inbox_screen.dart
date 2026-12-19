import 'package:flutter/material.dart';

import '../../controllers/announcements_controller.dart';
import '../../models/announcement.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';

/// The Inbox tab: announcements from coordinators, newest first.
/// Volunteers can read them but not send any.
class InboxScreen extends StatelessWidget {
  const InboxScreen({super.key, required this.controller});

  final AnnouncementsController controller;

  Future<void> _refresh() async {
    await controller.load(quiet: true);
    // If the volunteer is looking at the Inbox, new arrivals count as seen.
    await controller.openInbox();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return SafeArea(
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              children: [
                Row(
                  children: [
                    const Icon(Icons.campaign_rounded,
                        size: 44, color: AppColors.red),
                    const SizedBox(width: 12),
                    Text('ANNOUNCEMENTS', style: text.titleLarge),
                  ],
                ),
                const SizedBox(height: 20),
                ..._content(text),
              ],
            ),
          );
        },
      ),
    );
  }

  List<Widget> _content(TextTheme text) {
    if (controller.loading) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 32),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }

    if (controller.error != null) {
      return [
        Text(controller.error!, style: text.bodyMedium),
        TextButton(onPressed: controller.load, child: const Text('Try again')),
      ];
    }

    if (controller.items.isEmpty) {
      return [
        Text(
          'No announcements yet.',
          style: text.bodyMedium?.copyWith(color: AppColors.muted),
        ),
      ];
    }

    return [
      for (final a in controller.items)
        _AnnouncementTile(
          announcement: a,
          isNew: controller.isNewThisVisit(a.id),
        ),
    ];
  }
}

class _AnnouncementTile extends StatelessWidget {
  const _AnnouncementTile({required this.announcement, required this.isNew});

  final Announcement announcement;
  final bool isNew;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                formatDate(announcement.sentAt),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (isNew) ...[
                const SizedBox(width: 8),
                Container(
                  width: 9,
                  height: 9,
                  decoration: const BoxDecoration(
                    color: AppColors.red,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 2),
          Text(
            formatTime(announcement.sentAt),
            style: text.bodySmall?.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.field,
              borderRadius: BorderRadius.circular(4),
              border: isNew
                  ? const Border(
                left: BorderSide(color: AppColors.red, width: 3),
              )
                  : null,
            ),
            child: Text(
              announcement.message,
              style: text.bodyMedium?.copyWith(
                fontWeight: isNew ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}