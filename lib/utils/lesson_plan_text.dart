import '../models/lesson_plan.dart';
import 'formatters.dart';

/// A weekly plan as plain text for the chat. Classroom plans show an
/// overview; the full lesson is shown with [formatCbcLesson].
String formatLessonPlan(LessonPlan plan) {
  final end = plan.weekStart.add(Duration(days: plan.days.length - 1));
  final dates = '${formatShortDate(plan.weekStart)} to ${formatShortDate(end)}';

  if (plan.type == PlanType.tarl) {
    final b = StringBuffer("This week's TaRL plan ($dates)");
    for (final day in plan.days) {
      b.write('\n\n${day.label}: ${day.title}');
      for (final activity in day.activities) {
        b.write('\n• $activity');
      }
    }
    return b.toString();
  }

  final b = StringBuffer(
    "This week's classroom plan ($dates)\n"
        'Grade ${plan.grade} · ${plan.learningArea}\n'
        'Topics: ${plan.topics}\n',
  );
  for (final day in plan.days) {
    final topics = day.lessons.map((l) => l.subStrand).join(', ');
    b.write('\n${day.label}: $topics');
  }
  b.write('\n\nTap "Today\'s lesson" for the full lesson plan.');
  return b.toString();
}

/// One classroom lesson in CBC lesson-plan order.
String formatCbcLesson(CbcLesson l) {
  final b = StringBuffer()
    ..write('${l.grade} · ${l.learningArea}')
    ..write('\nTopic: ${l.subStrand}');
  if (l.strand.isNotEmpty) b.write('\nStrand: ${l.strand}');

  b
    ..write('\n\nSpecific learning outcomes')
    ..write('\nBy the end of the lesson, the learner should be able to:');
  for (final outcome in l.outcomes) {
    b.write('\n• $outcome');
  }

  b
    ..write('\n\nKey inquiry question\n${l.inquiryQuestion}')
    ..write('\n\nLearning resources');
  for (final resource in l.resources) {
    b.write('\n• $resource');
  }

  b
    ..write('\n\nIntroduction\n${l.introduction}')
    ..write('\n\nLesson development');
  for (var i = 0; i < l.development.length; i++) {
    b.write('\n${i + 1}. ${l.development[i]}');
  }

  b
    ..write('\n\nConclusion\n${l.conclusion}')
    ..write('\n\nAssessment\n${l.assessment}')
    ..write('\n\nCore competencies: ${l.competencies.join(', ')}')
    ..write('\nValues: ${l.values.join(', ')}');
  return b.toString();
}