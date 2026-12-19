import '../models/announcement.dart';
import 'volunteer_repository.dart';

/// Volunteers read announcements. Coordinators write them.
abstract class AnnouncementRepository {
  // --- volunteers ---

  /// Announcements this volunteer should see: already delivered, and meant
  /// for their cohort. Newest first, each marked read or unread.
  Future<List<Announcement>> getAnnouncements(String userId);

  Future<void> markAllRead(String userId);

  // --- coordinators ---

  /// Sends an announcement now, or schedules it for [sendAt].
  Future<Announcement> createAnnouncement({
    required String message,
    required Audience audience,
    DateTime? sendAt,
  });

  /// Every announcement, including scheduled ones. Newest first.
  Future<List<Announcement>> getAllAnnouncements();
}

/// Fake data for the prototype. Resets when the app restarts.
class MockAnnouncementRepository implements AnnouncementRepository {
  MockAnnouncementRepository({required this.volunteers});

  /// Used to find out which cohort a volunteer is in.
  final VolunteerRepository volunteers;

  final Map<String, Set<String>> _readBy = {};
  int _nextId = 3;

  final List<Announcement> _all = [
    Announcement(
      id: 'a2',
      message: "Bi-Weekly Training this Friday 9:00 AM at Memorial Park. "
          "Don't be late",
      sentAt: DateTime(2026, 7, 27, 7, 30),
      audience: Audience.everyone,
      isRead: false,
    ),
    Announcement(
      id: 'a1',
      message: 'Share pictures of you in your TaRL camps',
      sentAt: DateTime(2026, 7, 25, 13, 30),
      audience: Audience.everyone,
      isRead: false,
    ),
  ];

  Future<int?> _cohortOf(String userId) async {
    final all = await volunteers.getVolunteers();
    for (final v in all) {
      if (v.id == userId) return v.cohort;
    }
    return null;
  }

  Future<List<Announcement>> _deliveredTo(String userId) async {
    final cohort = await _cohortOf(userId);
    final now = DateTime.now();
    return [
      for (final a in _all)
        if (!a.sentAt.isAfter(now) &&
            (cohort == null
                ? a.audience == Audience.everyone
                : a.audience.includes(cohort)))
          a,
    ];
  }

  @override
  Future<List<Announcement>> getAnnouncements(String userId) async {
    final read = _readBy[userId] ?? <String>{};
    final list = [
      for (final a in await _deliveredTo(userId))
        a.copyWith(isRead: read.contains(a.id)),
    ];
    list.sort((a, b) => b.sentAt.compareTo(a.sentAt));
    return list;
  }

  @override
  Future<void> markAllRead(String userId) async {
    final delivered = await _deliveredTo(userId);
    _readBy
        .putIfAbsent(userId, () => <String>{})
        .addAll(delivered.map((a) => a.id));
  }

  @override
  Future<Announcement> createAnnouncement({
    required String message,
    required Audience audience,
    DateTime? sendAt,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final announcement = Announcement(
      id: 'a${_nextId++}',
      message: message,
      sentAt: sendAt ?? DateTime.now(),
      audience: audience,
      isRead: false,
    );
    _all.add(announcement);
    return announcement;
  }

  @override
  Future<List<Announcement>> getAllAnnouncements() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final list = List<Announcement>.of(_all);
    list.sort((a, b) => b.sentAt.compareTo(a.sentAt));
    return list;
  }
}