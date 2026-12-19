
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/announcement.dart';
import 'announcement_repository.dart';

class FirebaseAnnouncementRepository implements AnnouncementRepository {
  FirebaseAnnouncementRepository({
    FirebaseFirestore? firestore,
  }) : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _announcements =>
      _db.collection('announcements');

  CollectionReference<Map<String, dynamic>> _readRecords(String userId) =>
      _db
          .collection('users')
          .doc(userId)
          .collection('announcementReads');

  Audience _audienceFromString(String? value) {
    return Audience.values.firstWhere(
          (audience) => audience.name == value,
      orElse: () => Audience.everyone,
    );
  }

  Announcement _announcementFromDocument(
      QueryDocumentSnapshot<Map<String, dynamic>> doc, {
        bool isRead = false,
      }) {
    final data = doc.data();
    final timestamp = data['sentAt'] as Timestamp?;

    return Announcement(
      id: doc.id,
      message: data['message'] as String? ?? '',
      sentAt: timestamp?.toDate() ?? DateTime.now(),
      audience: _audienceFromString(data['audience'] as String?),
      isRead: isRead,
    );
  }

  Future<int?> _cohortOf(String userId) async {
    final userDocument =
    await _db.collection('users').doc(userId).get();

    final data = userDocument.data();

    return (data?['cohort'] as num?)?.toInt();
  }

  @override
  Future<List<Announcement>> getAnnouncements(String userId) async {
    final cohort = await _cohortOf(userId);

    final allowedAudiences = cohort == 1
        ? ['everyone', 'cohort1']
        : cohort == 2
        ? ['everyone', 'cohort2']
        : ['everyone'];

    final announcementSnapshot = await _announcements
        .where('audience', whereIn: allowedAudiences)
        .get();

    final readSnapshot = await _readRecords(userId).get();

    final readIds = readSnapshot.docs.map((doc) => doc.id).toSet();

    final now = DateTime.now();
    final results = <Announcement>[];

    for (final doc in announcementSnapshot.docs) {
      final announcement = _announcementFromDocument(
        doc,
        isRead: readIds.contains(doc.id),
      );

      if (announcement.sentAt.isAfter(now)) {
        continue;
      }

      results.add(announcement);
    }
    results.sort(
          (a, b) => b.sentAt.compareTo(a.sentAt),
    );

    return results;
  }

  @override
  Future<void> markAllRead(String userId) async {
    final announcements = await getAnnouncements(userId);

    final unread = announcements.where((item) => !item.isRead).toList();

    for (var i = 0; i < unread.length; i += 450) {
      final batch = _db.batch();

      final end =
      (i + 450 < unread.length) ? i + 450 : unread.length;

      for (final announcement in unread.sublist(i, end)) {
        batch.set(
          _readRecords(userId).doc(announcement.id),
          {
            'read': true,
            'readAt': FieldValue.serverTimestamp(),
          },
        );
      }

      await batch.commit();
    }
  }

  @override
  Future<Announcement> createAnnouncement({
    required String message,
    required Audience audience,
    DateTime? sendAt,
  }) async {
    final cleanMessage = message.trim();

    if (cleanMessage.isEmpty) {
      throw Exception('Announcement message cannot be empty.');
    }

    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      throw Exception('You must be logged in to create an announcement.');
    }

    final deliveryTime = sendAt ?? DateTime.now();

    final document = await _announcements.add({
      'message': cleanMessage,
      'audience': audience.name,
      'sentAt': Timestamp.fromDate(deliveryTime),
      'createdAt': FieldValue.serverTimestamp(),
      'createdBy': currentUser.uid,
    });

    return Announcement(
      id: document.id,
      message: cleanMessage,
      sentAt: deliveryTime,
      audience: audience,
      isRead: false,
    );
  }

  @override
  Future<List<Announcement>> getAllAnnouncements() async {
    final snapshot = await _announcements
        .orderBy('sentAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => _announcementFromDocument(doc))
        .toList();
  }
}
