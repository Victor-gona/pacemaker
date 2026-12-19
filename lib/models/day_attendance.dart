import 'attendance_record.dart';

/// One weekday's attendance for one volunteer.
class DayAttendance {
  const DayAttendance({required this.date, required this.record});

  final DateTime date;
  final AttendanceRecord record;
}

/// Hours worked across the days that have both a check in and a check out.
/// A day still in progress is not counted until the volunteer checks out.
Duration totalWorked(List<DayAttendance> week) {
  var total = Duration.zero;
  for (final day in week) {
    final worked = day.record.total;
    if (worked != null) total += worked;
  }
  return total;
}