
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/learner.dart';
import 'learner_repository.dart';

class FirebaseLearnerRepository implements LearnerRepository {
  FirebaseLearnerRepository({
    FirebaseFirestore? firestore,
  }) : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _learners(
      String userId,
      ) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('learners');
  }

  @override
  Future<List<Learner>> getLearners(String userId) async {
    final snapshot = await _learners(userId).get();

    return snapshot.docs.map((doc) {
      final data = doc.data();

      return Learner(
        id: doc.id,
        name: data['name'] as String,
        gender: Gender.values.firstWhere(
              (g) => g.name == data['gender'],
        ),
        level: ReadingLevel.values.firstWhere(
              (level) => level.name == data['level'],
        ),
      );
    }).toList();
  }

  @override
  Future<List<Learner>> enrollLearners(
      String userId,
      List<NewLearner> learners,
      ) async {
    final batch = _db.batch();
    final collection = _learners(userId);

    for (final learner in learners) {
      final document = collection.doc();

      batch.set(document, {
        'name': learner.name.trim(),
        'gender': learner.gender.name,
        'level': learner.level.name,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();

    return getLearners(userId);
  }
}
