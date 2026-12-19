import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/tarl_session.dart';
import 'session_repository.dart';
import 'tarl_mapping.dart';

class FirebaseSessionRepository implements SessionRepository {
  FirebaseSessionRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _sessions(String userId) =>
      _db.collection('users').doc(userId).collection('sessions');

  @override
  Future<List<TarlSession>> getSessions(String userId) async {
    final snapshot = await _sessions(userId).orderBy('number').get();
    return [for (final doc in snapshot.docs) tarlSessionFromMap(doc.data())];
  }

  @override
  Future<void> saveSessions(String userId, List<TarlSession> sessions) async {
    final batch = _db.batch();
    for (final session in sessions) {
      batch.set(_sessions(userId).doc('${session.number}'),
          tarlSessionToMap(session));
    }
    await batch.commit();
  }
}