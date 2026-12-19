/// The two kinds of weekly plan the assistant makes.
enum PlanType { tarl, classroom }

extension PlanTypeLabel on PlanType {
  String get label => switch (this) {
    PlanType.tarl => 'TaRL',
    PlanType.classroom => 'Classroom (CBC)',
  };
}

/// What the volunteer tells the assistant before it makes a classroom plan.
class ClassroomRequest {
  const ClassroomRequest({
    required this.grade,
    required this.learningArea,
    required this.topics,
  });

  final int grade;
  final String learningArea;

  /// The topics they plan to cover this week, as they typed them.
  final String topics;
}

/// One classroom lesson, laid out the way a CBC lesson plan is.
class CbcLesson {
  const CbcLesson({
    required this.grade,
    required this.learningArea,
    required this.strand,
    required this.subStrand,
    required this.outcomes,
    required this.inquiryQuestion,
    required this.resources,
    required this.introduction,
    required this.development,
    required this.conclusion,
    required this.assessment,
    required this.competencies,
    required this.values,
  });

  final String grade;
  final String learningArea;

  /// May be empty when the curriculum strand isn't known.
  final String strand;

  /// The topic of the lesson (from the volunteer's weekly topics).
  final String subStrand;

  /// "By the end of the lesson, the learner should be able to..."
  final List<String> outcomes;
  final String inquiryQuestion;
  final List<String> resources;
  final String introduction;

  /// The learning experiences, in order.
  final List<String> development;
  final String conclusion;
  final String assessment;
  final List<String> competencies;
  final List<String> values;
}

/// One day of a weekly plan. A TaRL day uses [title] and [activities];
/// a classroom day uses [lessons].
class LessonDay {
  const LessonDay({
    required this.label,
    required this.title,
    this.activities = const [],
    this.lessons = const [],
  });

  /// "Monday", "Tuesday"...
  final String label;

  /// The day's focus, e.g. "Letters and sounds".
  final String title;

  final List<String> activities;
  final List<CbcLesson> lessons;
}

/// A week of lessons, Monday first. A TaRL plan is one per week. A
/// classroom plan is one per grade and learning area, so a volunteer can
/// have several in the same week.
class LessonPlan {
  const LessonPlan({
    required this.type,
    required this.weekStart,
    required this.days,
    this.grade,
    this.learningArea,
    this.topics,
  });

  final PlanType type;

  /// The Monday this plan starts on.
  final DateTime weekStart;
  final List<LessonDay> days;

  /// Classroom plans only.
  final int? grade;
  final String? learningArea;
  final String? topics;

  /// Identifies the plan, so saving it again replaces the old one.
  String get key =>
      type == PlanType.tarl ? 'tarl' : 'classroom|$grade|$learningArea';

  /// Today's lesson, or null at weekends or outside this plan's week.
  LessonDay? dayFor(DateTime date) {
    final index = DateTime.utc(date.year, date.month, date.day)
        .difference(DateTime.utc(weekStart.year, weekStart.month, weekStart.day))
        .inDays;
    if (index < 0 || index >= days.length) return null;
    return days[index];
  }
}