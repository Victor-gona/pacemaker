import 'learner.dart';
import 'tarl_session.dart';

/// A learner as a coordinator sees them: with the volunteer who enrolled
/// them, because a school can have several volunteers each with their own
/// group of learners.
class SchoolLearner {
  const SchoolLearner({
    required this.learner,
    required this.volunteerId,
    required this.volunteerName,
  });

  final Learner learner;
  final String volunteerId;
  final String volunteerName;
}

/// One learner's result in one session.
class LearnerSession {
  const LearnerSession({
    required this.number,
    required this.date,
    this.present,
    this.progress,
    this.note = '',
  });

  final int number;
  final DateTime date;

  /// true = present, false = absent, null = not marked.
  final bool? present;
  final Progress? progress;
  final String note;
}