
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/school.dart';
import 'school_repository.dart';

class FirebaseSchoolRepository implements SchoolRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  void debugFirebaseConnection() {
    debugPrint('FIREBASE PROJECT: ${_db.app.options.projectId}');

    debugPrint(
      'SIGNED IN USER: ${FirebaseAuth.instance.currentUser?.uid}',
    );
  }

  @override
  Future<List<School>> getSchools() async {
    debugFirebaseConnection();

    final snapshot = await _db
        .collection('schools')
        .orderBy('name')
        .get();

    debugPrint('SCHOOLS FOUND: ${snapshot.docs.length}');

    return snapshot.docs.map((doc) {
      final data = doc.data();

      return School(
        id: doc.id,
        name: data['name'] ?? '',
        location: data['location'],
        totalStudents: (data['totalStudents'] as num?)?.toInt(),
        boys: (data['boys'] as num?)?.toInt(),
        girls: (data['girls'] as num?)?.toInt(),
      );
    }).toList();
  }

  @override
  Future<void> addSchool({
    required String name,
    String? location,
  }) async {
    final cleanName = name.trim();

    if (cleanName.isEmpty) {
      throw Exception('School name is required.');
    }

    final normalizedName = cleanName.toLowerCase();

    final existing = await _db
        .collection('schools')
        .where('nameLowercase', isEqualTo: normalizedName)
        .limit(1)
        .get();

    if (existing.docs.isNotEmpty) {
      throw Exception('This school is already registered.');
    }

    await _db.collection('schools').add({
      'name': cleanName,
      'nameLowercase': normalizedName,
      'location': location?.trim(),
      'createdAt': FieldValue.serverTimestamp(),
      'createdBy': FirebaseAuth.instance.currentUser?.uid,
    });
  }
}
