import 'package:flutter/material.dart';

import '../../data/services.dart';
import '../../models/announcement.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';

/// Every announcement, newest first: the ones already sent and the ones
/// still waiting for their scheduled time.
class RecentAnnouncementsScreen extends StatefulWidget {
  const RecentAnnouncementsScreen({super.key});

  @override
  State<RecentAnnouncementsScreen> createState() =>
      _RecentAnnouncementsScreenState();
}

class _RecentAnnouncementsScreenState extends State<RecentAnnouncementsScreen> {
  List<Announcement> _items = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool quiet = false}) async {
    if (!quiet) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final items = await announcementRepository.getAllAnnouncements();
      if (!mounted) return;
      setState(() => _items = items);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = "Couldn't load announcements.");
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _load(quiet: true),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            children: [
              Row(
                children: [
                  const Icon(Icons.history_rounded,
                      size: 44, color: AppColors.red),
                  const SizedBox(width: 12),
                  Text('Recent Announcements', style: text.titleLarge),
                ],
              ),
              const SizedBox(height: 20),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_error != null) ...[
                Text(_error!, style: text.bodyMedium),
                TextButton(onPressed: _load, child: const Text('Try again')),
              ] else if (_items.isEmpty)
                Text(
                  'No announcements yet.',
                  style: text.bodyMedium?.copyWith(color: AppColors.muted),
                )
              else
                for (final a in _items) _Tile(announcement: a),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.announcement});

  final Announcement announcement;

  @override
  Widget build(BuildContext context) {
    final a = announcement;
    final scheduled = a.isScheduled;
    final when = '${formatDate(a.sentAt)}, ${formatTime(a.sentAt)}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'To: ${a.audience.label}',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              if (scheduled)
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.yellow,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'Scheduled',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            scheduled ? 'Will be sent $when' : 'Sent $when',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.field,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(a.message),
          ),
        ],
      ),
    );
  }
}