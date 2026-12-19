import '../models/attendance_record.dart';
import '../models/day_attendance.dart';
import '../utils/formatters.dart';

/// Screens only talk to this interface. The check-in and check-out
/// times are taken inside the repository, so when the real backend
/// arrives it can stamp them with the server's clock instead.
abstract class AttendanceRepository {
  Future<AttendanceRecord> getToday(String userId);
  Future<AttendanceRecord> checkIn(String userId);
  Future<AttendanceRecord> checkOut(String userId);

  /// Monday to Friday of the week that starts on [weekStart] (a Monday).
  /// Days with no attendance come back with an empty record.
  Future<List<DayAttendance>> getWeek(String userId, DateTime weekStart);
}

/// In-memory fake for the prototype. Resets when the app restarts.
/// It also invents earlier days of this week for a few volunteers, so the
/// coordinator screens have something to show.
class MockAttendanceRepository implements AttendanceRepository {
  MockAttendanceRepository() {
    _seedDemoWeek();
  }

  /// userId -> day key -> that day's attendance.
  final Map<String, Map<String, AttendanceRecord>> _records = {};

  static String _key(DateTime d) => '${d.year}-${d.month}-${d.day}';

  void _seedDemoWeek() {
    const demoIds = ['v1', 'd1', 'd2', 'd3', 'd4', 'd5', 'd6'];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final monday = mondayOf(now);

    for (var i = 0; i < demoIds.length; i++) {
      for (var day = 0; day < 5; day++) {
        final date = DateTime(monday.year, monday.month, monday.day + day);
        if (!date.isBefore(today)) continue; // only days already past
        if ((i + day) % 5 == 3) continue; // one absent day, for variety

        final inMinutes = (i * 7 + day * 11) % 40;
        final outMinutes = (i * 13 + day * 5) % 90;
        _records.putIfAbsent(demoIds[i], () => {})[_key(date)] =
            AttendanceRecord(
              checkIn: DateTime(date.year, date.month, date.day, 8, inMinutes),
              checkOut: DateTime(date.year, date.month, date.day, 15, outMinutes),
            );
      }
    }
  }

  @override
  Future<AttendanceRecord> getToday(String userId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return _records[userId]?[_key(DateTime.now())] ?? const AttendanceRecord();
  }

  @override
  Future<AttendanceRecord> checkIn(String userId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final now = DateTime.now();
    final record = AttendanceRecord(checkIn: now);
    _records.putIfAbsent(userId, () => {})[_key(now)] = record;
    return record;
  }

  @override
  Future<AttendanceRecord> checkOut(String userId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final now = DateTime.now();
    final current = _records[userId]?[_key(now)];
    if (current == null || !current.isCheckedIn) {
      throw StateError('Cannot check out before checking in.');
    }
    final record = AttendanceRecord(checkIn: current.checkIn, checkOut: now);
    _records[userId]![_key(now)] = record;
    return record;
  }

  @override
  Future<List<DayAttendance>> getWeek(String userId, DateTime weekStart) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return [
      for (var i = 0; i < 5; i++)
            () {
          final date =
          DateTime(weekStart.year, weekStart.month, weekStart.day + i);
          return DayAttendance(
            date: date,
            record: _records[userId]?[_key(date)] ?? const AttendanceRecord(),
          );
        }(),
    ];
  }
}