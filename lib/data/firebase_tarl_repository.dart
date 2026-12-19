import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/tarl_camp.dart';
import 'tarl_repository.dart';

/// The TaRL camp a volunteer belongs to: the school the coordinator
/// assigned when the account was created (users/{id}.schoolName).
class FirebaseTarlRepository implements TarlRepository {
  FirebaseTarlRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  @override
  Future<TarlCamp> getCamp(String userId) async {
    final snapshot = await _db.collection('users').doc(userId).get();
    return TarlCamp(
      schoolName: (snapshot.data()?['schoolName'] as String?) ?? '',
    );
  }
}
