import '../models/tarl_session.dart';

abstract class SessionRepository {
  Future<List<TarlSession>> getSessions(String userId);
  Future<void> saveSessions(String userId, List<TarlSession> sessions);
}

/// In-memory fake for the prototype. Resets when the app restarts.
class MockSessionRepository implements SessionRepository {
  MockSessionRepository() {
    _seed('d1', const ['dl1', 'dl2', 'dl3', 'dl4', 'dl5'], 9);
    _seed('d2', const ['dl6', 'dl7', 'dl8', 'dl9'], 8);
  }

  final Map<String, List<TarlSession>> _byVolunteer = {};

  /// Sample sessions, one a week going back from today, for the sample
  /// learners. Maurice's attendance follows the example in your design.
  void _seed(String volunteerId, List<String> learnerIds, int count) {
    const mauriceAttendance = [
      false, true, true, true, true, false, true, true, false,
    ];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final sessions = <TarlSession>[];

    for (var n = 1; n <= count; n++) {
      final session = TarlSession(
        number: n,
        date: today.subtract(Duration(days: (count - n + 1) * 7)),
      );

      for (var i = 0; i < learnerIds.length; i++) {
        final id = learnerIds[i];
        final present =
        id == 'dl1' ? mauriceAttendance[n - 1] : (i * 3 + n * 5) % 7 != 0;
        session.attendance[id] = present;

        if (present && n >= 3) {
          final pick = (n + i) % 3;
          if (pick == 0) session.progress[id] = Progress.improving;
          if (pick == 1) session.progress[id] = Progress.noChange;
        }
      }

      if (volunteerId == 'd1' && n == 5) {
        session.progress['dl1'] = Progress.improving;
        session.notes['dl1'] = 'Knows 18 letters now';
      }
      if (volunteerId == 'd1' && n == 8) {
        session.progress['dl1'] = Progress.improving;
        session.notes['dl1'] = 'Read three simple words aloud';
      }
      sessions.add(session);
    }
    _byVolunteer[volunteerId] = sessions;
  }

  @override
  Future<List<TarlSession>> getSessions(String userId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    // Hand out copies so the screen's edits don't change stored data
    // until Save is pressed.
    return [for (final s in _byVolunteer[userId] ?? <TarlSession>[]) s.copy()];
  }

  @override
  Future<void> saveSessions(String userId, List<TarlSession> sessions) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    _byVolunteer[userId] = [for (final s in sessions) s.copy()];
  }
}