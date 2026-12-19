import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/profile_details.dart';
import 'profile_repository.dart';

/// Saves a volunteer's profile details.
///
/// Phone, classes and subjects are saved on the volunteer's own record
/// (users/{id}), which is also what coordinators see on Check Volunteers.
/// The email typed on the Profile screen is saved as `contactEmail`, so the
/// login email is never overwritten.
///
/// The whole-school boys and girls numbers are saved on the school's record
/// (schools/{id}), once per school: the latest save replaces the earlier one.
class FirebaseProfileRepository implements ProfileRepository {
  FirebaseProfileRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _user(String userId) =>
      _db.collection('users').doc(userId);

  Future<QueryDocumentSnapshot<Map<String, dynamic>>?> _findSchool(
      String schoolName,
      ) async {
    if (schoolName.isEmpty) return null;
    final snapshot = await _db
        .collection('schools')
        .where('name', isEqualTo: schoolName)
        .limit(1)
        .get();
    return snapshot.docs.isEmpty ? null : snapshot.docs.first;
  }

  @override
  Future<ProfileDetails> getDetails(String userId) async {
    final data = (await _user(userId).get()).data() ?? <String, dynamic>{};
    final school = await _findSchool((data['schoolName'] as String?) ?? '');
    final schoolData = school?.data();

    return ProfileDetails(
      phone: (data['phone'] as String?) ?? '',
      // Show the contact email they saved, or the login email to start with.
      email: (data['contactEmail'] as String?) ??
          (data['email'] as String?) ??
          '',
      classes: (data['classes'] as String?) ?? '',
      subjects: (data['subjects'] as String?) ?? '',
      boys: (schoolData?['boys'] as num?)?.toInt(),
      girls: (schoolData?['girls'] as num?)?.toInt(),
    );
  }

  @override
  Future<void> saveDetails(String userId, ProfileDetails details) async {
    final userRef = _user(userId);
    final batch = _db.batch();

    batch.update(userRef, {
      'phone': details.phone,
      'contactEmail': details.email,
      'classes': details.classes,
      'subjects': details.subjects,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    if (details.boys != null && details.girls != null) {
      final data = (await userRef.get()).data() ?? <String, dynamic>{};
      final school = await _findSchool((data['schoolName'] as String?) ?? '');
      if (school != null) {
        batch.update(school.reference, {
          'boys': details.boys,
          'girls': details.girls,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    }

    // One batch: the profile and the school numbers are saved together.
    await batch.commit();
  }
}
