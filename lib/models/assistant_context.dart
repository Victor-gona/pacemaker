import 'learner.dart';

/// What the assistant knows about the volunteer, so its answers fit them.
class AssistantContext {
  const AssistantContext({
    required this.volunteerName,
    required this.schoolName,
    required this.classes,
    required this.subjects,
    required this.learnersByLevel,
    required this.sessionsHeld,
    required this.checkedInToday,
  });

  final String volunteerName;
  final String schoolName;

  /// From the volunteer's profile (free text, may be empty).
  final String classes;
  final String subjects;

  /// How many enrolled learners are at each reading level.
  final Map<ReadingLevel, int> learnersByLevel;

  final int sessionsHeld;
  final bool checkedInToday;

  int get learnerCount => learnersByLevel.values.fold(0, (a, b) => a + b);
}