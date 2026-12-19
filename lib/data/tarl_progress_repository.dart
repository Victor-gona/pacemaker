
import 'package:flutter/foundation.dart';

import '../models/school_learner.dart';
import 'learner_repository.dart';
import 'session_repository.dart';
import 'volunteer_repository.dart';

abstract class TarlProgressRepository {
  Future<List<SchoolLearner>> getSchoolLearners(String schoolName);

  Future<List<LearnerSession>> getLearnerSessions({
    required String volunteerId,
    required String learnerId,
  });
}

class MockTarlProgressRepository implements TarlProgressRepository {
  MockTarlProgressRepository({
    required this.volunteers,
    required this.learners,
    required this.sessions,
  });

  final VolunteerRepository volunteers;
  final LearnerRepository learners;
  final SessionRepository sessions;

  @override
  Future<List<SchoolLearner>> getSchoolLearners(
      String schoolName,
      ) async {
    debugPrint('========== TARL LEARNER SEARCH ==========');
    debugPrint('SELECTED SCHOOL: $schoolName');

    // Get all volunteers from Firebase.
    final allVolunteers = await volunteers.getVolunteers();

    debugPrint('TOTAL VOLUNTEERS FOUND: ${allVolunteers.length}');

    // Match school names without case or extra-space differences.
    final selectedSchool = schoolName.trim().toLowerCase();

    final atSchool = allVolunteers.where((v) {
      final volunteerSchool = v.schoolName.trim().toLowerCase();

      debugPrint(
        'VOLUNTEER: ${v.name} | SCHOOL: ${v.schoolName}',
      );

      return volunteerSchool == selectedSchool;
    }).toList();

    debugPrint('VOLUNTEERS AT SELECTED SCHOOL: ${atSchool.length}');

    final result = <SchoolLearner>[];

    // Get learners registered by each volunteer.
    for (final volunteer in atSchool) {
      debugPrint('FETCHING LEARNERS FOR: ${volunteer.name}');
      debugPrint('VOLUNTEER ID: ${volunteer.id}');

      final volunteerLearners =
      await learners.getLearners(volunteer.id);

      debugPrint(
        'LEARNERS FOUND FOR ${volunteer.name}: '
            '${volunteerLearners.length}',
      );

      for (final learner in volunteerLearners) {
        result.add(
          SchoolLearner(
            learner: learner,
            volunteerId: volunteer.id,
            volunteerName: volunteer.name,
          ),
        );
      }
    }

    result.sort(
          (a, b) => a.learner.name.compareTo(b.learner.name),
    );

    debugPrint('TOTAL SCHOOL LEARNERS: ${result.length}');
    debugPrint('========== END TARL SEARCH ==========');

    return result;
  }

  @override
  Future<List<LearnerSession>> getLearnerSessions({
    required String volunteerId,
    required String learnerId,
  }) async {
    final all = await sessions.getSessions(volunteerId);

    return [
      for (final s in all)
        LearnerSession(
          number: s.number,
          date: s.date,
          present: s.attendance[learnerId],
          progress: s.progress[learnerId],
          note: s.notes[learnerId] ?? '',
        ),
    ];
  }
}
