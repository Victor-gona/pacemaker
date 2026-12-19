
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../firebase_options.dart';
import '../models/day_attendance.dart';
import '../models/attendance_record.dart';
import '../models/volunteer.dart';
import 'attendance_repository.dart';
import 'volunteer_repository.dart';
import 'auth_repository.dart';

class FirebaseVolunteerRepository implements VolunteerRepository {
  FirebaseVolunteerRepository({
    FirebaseFirestore? firestore,
    AttendanceRepository? attendance,
  }) : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  static const String _secondaryAppName = 'VolunteerAccountCreator';

  Future<FirebaseAuth> _getSecondaryAuth() async {
    FirebaseApp app;

    final existingApps = Firebase.apps.where(
          (app) => app.name == _secondaryAppName,
    );

    if (existingApps.isNotEmpty) {
      app = existingApps.first;
    } else {
      app = await Firebase.initializeApp(
        name: _secondaryAppName,
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }

    return FirebaseAuth.instanceFor(app: app);
  }

  @override
  Future<void> updateVolunteerStatus(
      String volunteerId,
      bool active,
      ) async {
    await _db.collection('users').doc(volunteerId).update({
      'active': active,
    });
  }

  @override
  Future<void> updateVolunteerSchool(
      String volunteerId,
      String schoolName,
      ) async {
    await _db.collection('users').doc(volunteerId).update({
      'schoolName': schoolName,
    });
  }

  @override
  Future<Volunteer> createVolunteer(NewVolunteer v) async {
    final secondaryAuth = await _getSecondaryAuth();

    User? createdUser;

    try {
      final credential =
      await secondaryAuth.createUserWithEmailAndPassword(
        email: v.email.trim(),
        password: v.temporaryPassword,
      );

      createdUser = credential.user;

      if (createdUser == null) {
        throw const AuthException(
          'Firebase could not create the volunteer account.',
        );
      }

      final uid = createdUser.uid;

      await _db.collection('users').doc(uid).set({
        'name': v.name.trim(),
        'email': v.email.trim(),
        'phone': v.phone.trim(),
        'schoolName': v.schoolName,
        'cohort': v.cohort,
        'role': 'volunteer',
        'active': true,
        'mustChangePassword': true,
        'createdBy': FirebaseAuth.instance.currentUser?.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });

      return Volunteer(
        id: uid,
        name: v.name.trim(),
        cohort: v.cohort,
        schoolName: v.schoolName,
        phone: v.phone.trim(),
        active: true,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(
        switch (e.code) {
          'email-already-in-use' =>
          'An account with this email already exists.',
          'invalid-email' => 'Please enter a valid email address.',
          'weak-password' => 'The temporary password is too weak.',
          'network-request-failed' =>
          'Check your internet connection and try again.',
          _ => 'Could not create the volunteer account: ${e.message}',
        },
      );
    } catch (e) {
      if (createdUser != null) {
        try {
          await createdUser.delete();
        } catch (_) {}
      }

      if (e is AuthException) rethrow;

      if (e is FirebaseException) {
        throw AuthException(
          'Could not save the volunteer profile: ${e.message}',
        );
      }

      rethrow;
    } finally {
      await secondaryAuth.signOut();
    }
  }

  @override
  Future<List<Volunteer>> getVolunteers() async {
    final snapshot = await _db
        .collection('users')
        .where('role', isEqualTo: 'volunteer')
        .get();

    final volunteers = snapshot.docs.map((doc) {
      final data = doc.data();

      return Volunteer(
        id: doc.id,
        name: data['name'] ?? '',
        cohort: (data['cohort'] as num?)?.toInt() ?? 1,
        schoolName: data['schoolName'] ?? '',
        phone: data['phone'] ?? '',
        classes: data['classes'] ?? '',
        subjects: data['subjects'] ?? '',
        active: data['active'] as bool? ?? true,
      );
    }).toList();

    volunteers.sort((a, b) => a.name.compareTo(b.name));

    return volunteers;
  }

  @override
  Future<List<DayAttendance>> getWeekHours(
      String volunteerId,
      DateTime weekStart,
      ) async {
    final days = <DayAttendance>[];

    for (var i = 0; i < 5; i++) {
      final date = DateTime(
        weekStart.year,
        weekStart.month,
        weekStart.day + i,
      );

      final dateKey =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

      final doc = await _db
          .collection('users')
          .doc(volunteerId)
          .collection('attendance')
          .doc(dateKey)
          .get();

      final data = doc.data();

      DateTime? toDate(dynamic value) {
        if (value is Timestamp) return value.toDate();
        if (value is DateTime) return value;
        return null;
      }

      final record = AttendanceRecord(
        checkIn: toDate(data?['checkIn']),
        checkOut: toDate(data?['checkOut']),
      );

      days.add(DayAttendance(date: date, record: record));
    }

    return days;
  }
}
