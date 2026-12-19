import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/learner.dart';
import '../models/school_learner.dart';
import 'tarl_mapping.dart';
import 'tarl_progress_repository.dart';

class FirebaseTarlProgressRepository implements TarlProgressRepository {
  FirebaseTarlProgressRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  @override
  Future<List<SchoolLearner>> getSchoolLearners(String schoolName) async {
    final volunteers = await _db
        .collection('users')
        .where('role', isEqualTo: 'volunteer')
        .where('schoolName', isEqualTo: schoolName)
        .get();

    final groups = await Future.wait(
      volunteers.docs.map((volunteer) async {
        final volunteerName = (volunteer.data()['name'] as String?) ?? '';
        final learners = await volunteer.reference.collection('learners').get();
        return [
          for (final doc in learners.docs)
            SchoolLearner(
              learner: Learner(
                id: doc.id,
                name: (doc.data()['name'] as String?) ?? '',
                gender: genderFromName(doc.data()['gender']),
                level: levelFromName(doc.data()['level']),
              ),
              volunteerId: volunteer.id,
              volunteerName: volunteerName,
            ),
        ];
      }),
    );

    final result = [for (final group in groups) ...group];
    result.sort((a, b) => a.learner.name
        .toLowerCase()
        .compareTo(b.learner.name.toLowerCase()));
    return result;
  }

  @override
  Future<List<LearnerSession>> getLearnerSessions({
    required String volunteerId,
    required String learnerId,
  }) async {
    final snapshot = await _db
        .collection('users')
        .doc(volunteerId)
        .collection('sessions')
        .orderBy('number')
        .get();

    return [
      for (final doc in snapshot.docs)
            () {
          final session = tarlSessionFromMap(doc.data());
          return LearnerSession(
            number: session.number,
            date: session.date,
            present: session.attendance[learnerId],
            progress: session.progress[learnerId],
            note: session.notes[learnerId] ?? '',
          );
        }(),
    ];
  }
}