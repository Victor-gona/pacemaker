
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/attendance_record.dart';
import '../models/day_attendance.dart';
import '../utils/formatters.dart';
import 'attendance_repository.dart';

class FirebaseAttendanceRepository implements AttendanceRepository {
  FirebaseAttendanceRepository({
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  // Each volunteer has their own attendance subcollection.
  DocumentReference<Map<String, dynamic>> _attendanceDoc(
      String userId,
      DateTime date,
      ) {
    final dateKey =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    return _firestore
        .collection('users')
        .doc(userId)
        .collection('attendance')
        .doc(dateKey);
  }

  DateTime? _toDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  AttendanceRecord _recordFrom(Map<String, dynamic>? data) {
    if (data == null) return const AttendanceRecord();

    return AttendanceRecord(
      checkIn: _toDateTime(data['checkIn']),
      checkOut: _toDateTime(data['checkOut']),
    );
  }

  @override
  Future<AttendanceRecord> getToday(String userId) async {
    final doc = await _attendanceDoc(userId, DateTime.now()).get();
    return _recordFrom(doc.data());
  }

  @override
  Future<AttendanceRecord> checkIn(String userId) async {
    final now = DateTime.now();
    final docRef = _attendanceDoc(userId, now);

    return _firestore.runTransaction<AttendanceRecord>((transaction) async {
      final snapshot = await transaction.get(docRef);
      final existing = _recordFrom(snapshot.data());

      if (existing.checkIn != null) {
        throw StateError('You have already checked in today.');
      }

      transaction.set(docRef, {
        'checkIn': FieldValue.serverTimestamp(),
        'checkOut': null,
      });

      // The database stores the server timestamp.
      // This local time is returned for immediate screen display.
      return AttendanceRecord(checkIn: now);
    });
  }

  @override
  Future<AttendanceRecord> checkOut(String userId) async {
    final now = DateTime.now();
    final docRef = _attendanceDoc(userId, now);

    return _firestore.runTransaction<AttendanceRecord>((transaction) async {
      final snapshot = await transaction.get(docRef);

      if (!snapshot.exists) {
        throw StateError('You must check in before checking out.');
      }

      final existing = _recordFrom(snapshot.data());

      if (!existing.isCheckedIn) {
        throw StateError('You must check in before checking out.');
      }

      transaction.update(docRef, {
        'checkOut': FieldValue.serverTimestamp(),
      });

      return AttendanceRecord(
        checkIn: existing.checkIn,
        checkOut: now,
      );
    });
  }

  @override
  Future<List<DayAttendance>> getWeek(
      String userId,
      DateTime weekStart,
      ) async {
    final days = <DayAttendance>[];

    for (var i = 0; i < 5; i++) {
      final date = DateTime(
        weekStart.year,
        weekStart.month,
        weekStart.day + i,
      );

      final snapshot = await _attendanceDoc(userId, date).get();

      days.add(
        DayAttendance(
          date: date,
          record: _recordFrom(snapshot.data()),
        ),
      );
    }

    return days;
  }
}
