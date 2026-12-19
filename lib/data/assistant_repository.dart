import '../models/assistant_context.dart';
import '../models/chat_message.dart';
import '../models/learner.dart';
import '../models/lesson_plan.dart';
import '../utils/formatters.dart';
import '../utils/lesson_plan_text.dart';

/// The app never talks to the AI directly. The real version of this will
/// call your backend, and the backend calls the AI. That keeps the secret
/// API key on the server, where nobody can pull it out of the app.
abstract class AssistantRepository {
  /// This week's TaRL plan, built from the volunteer's learners.
  Future<LessonPlan> generateTarlPlan(AssistantContext context);

  /// This week's plan for one grade and learning area, built around the
  /// topics the volunteer typed.
  Future<LessonPlan> generateClassroomPlan(
      AssistantContext context,
      ClassroomRequest request,
      );

  Future<List<LessonPlan>> getSavedPlans(String userId);

  /// Saves a plan, replacing any earlier plan with the same key.
  Future<void> savePlan(String userId, LessonPlan plan);

  /// Answers the volunteer's latest message in [history].
  Future<String> reply({
    required AssistantContext context,
    required List<ChatMessage> history,
    required List<LessonPlan> plans,
  });
}

/// A stand-in with ready-made answers, so the chat screen can be tested.
/// It is not intelligent: it only looks for keywords, and its lessons are
/// generic templates around the topics the volunteer typed. Replace it with
/// the real backend version, which should work from the KICD curriculum
/// designs.
class MockAssistantRepository implements AssistantRepository {
  final Map<String, Map<String, LessonPlan>> _plans = {};

  @override
  Future<List<LessonPlan>> getSavedPlans(String userId) async =>
      (_plans[userId] ?? <String, LessonPlan>{}).values.toList();

  @override
  Future<void> savePlan(String userId, LessonPlan plan) async {
    _plans.putIfAbsent(userId, () => <String, LessonPlan>{})[plan.key] = plan;
  }

  // --- TaRL plan -----------------------------------------------------

  @override
  Future<LessonPlan> generateTarlPlan(AssistantContext context) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    final groups = _groupsLine(context);

    return LessonPlan(
      type: PlanType.tarl,
      weekStart: mondayOf(DateTime.now()),
      days: [
        LessonDay(label: 'Monday', title: 'Letters and sounds', activities: [
          groups,
          'Match letters to their sounds with picture cards (10 min)',
          'Sing the alphabet song and point to each letter',
          'Trace letters in a sand tray or on the board',
        ]),
        LessonDay(label: 'Tuesday', title: 'Building words', activities: [
          groups,
          'Blend sounds into short words: cat, sun, pen',
          "Word hunt: find objects in the room that start with today's sound",
          'Each learner writes one new word on their slate',
        ]),
        LessonDay(label: 'Wednesday', title: 'Reading words aloud', activities: [
          groups,
          'Flash word cards fast, then use each word in a sentence',
          'Pair reading: stronger readers help their partners',
          'Note who is improving in Session Updates',
        ]),
        LessonDay(
          label: 'Thursday',
          title: 'Sentences and short paragraphs',
          activities: [
            groups,
            'Read a short sentence together, then one by one',
            'Build sentences with word cards',
            'Paragraph group: read 3 lines and answer one question',
          ],
        ),
        LessonDay(label: 'Friday', title: 'Stories and review', activities: [
          groups,
          'Read a short story aloud with expression; learners retell it',
          "Play a review game from the week's words",
          "Quick quiz on the week's words (ask me for one)",
        ]),
      ],
    );
  }

  String _groupsLine(AssistantContext context) {
    if (context.learnerCount == 0) {
      return 'Enroll your learners so I can tailor the groups to their levels';
    }
    final parts = [
      for (final level in ReadingLevel.values)
        if ((context.learnersByLevel[level] ?? 0) > 0)
          '${context.learnersByLevel[level]} ${level.label}',
    ];
    return 'Your groups: ${parts.join(', ')}';
  }

  // --- Classroom (CBC) plan ------------------------------------------

  @override
  Future<LessonPlan> generateClassroomPlan(
      AssistantContext context,
      ClassroomRequest request,
      ) async {
    await Future<void>.delayed(const Duration(milliseconds: 1200));

    final topics = request.topics
        .split(RegExp(r'[,;\n]'))
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();
    if (topics.isEmpty) topics.add("This week's topic");

    const labels = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];
    return LessonPlan(
      type: PlanType.classroom,
      weekStart: mondayOf(DateTime.now()),
      grade: request.grade,
      learningArea: request.learningArea,
      topics: request.topics.trim(),
      days: [
        for (var i = 0; i < labels.length; i++)
          LessonDay(
            label: labels[i],
            title: request.learningArea,
            lessons: [
              _lesson(
                grade: 'Grade ${request.grade}',
                area: request.learningArea,
                topic: topics.length == 1
                    ? '${topics.first} (part ${i + 1})'
                    : topics[i % topics.length],
              ),
            ],
          ),
      ],
    );
  }

  CbcLesson _lesson({
    required String grade,
    required String area,
    required String topic,
  }) {
    return CbcLesson(
      grade: grade,
      learningArea: area,
      strand: '', // the real backend fills this in from the KICD design
      subStrand: topic,
      outcomes: [
        'Explain the main idea of "$topic" in their own words',
        'Complete a short practical activity on "$topic"',
      ],
      inquiryQuestion: 'How does "$topic" help us in everyday life?',
      resources: [
        'Chalkboard or manila paper',
        'Real objects from the classroom or home',
        "Learners' exercise books",
      ],
      introduction: 'Recall the last lesson with two quick oral questions, '
          "then introduce today's topic using a real object or a picture.",
      development: [
        'Demonstrate one example on the board.',
        'Learners work in groups of four on a practical activity.',
        'Each group shares what they found with the class.',
      ],
      conclusion: 'Ask each group for one thing they learned, then '
          'summarise on the board.',
      assessment: 'Observe group work and ask oral questions.',
      competencies: [
        'Communication and collaboration',
        'Critical thinking and problem solving',
      ],
      values: ['Respect', 'Responsibility'],
    );
  }

  // --- Replies -------------------------------------------------------

  @override
  Future<String> reply({
    required AssistantContext context,
    required List<ChatMessage> history,
    required List<LessonPlan> plans,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));

    final now = DateTime.now();
    final last = history.lastWhere((m) => m.isUser).text.toLowerCase();

    final lessons = <CbcLesson>[
      for (final p in plans)
        if (p.type == PlanType.classroom)
          ...(p.dayFor(now)?.lessons ?? const <CbcLesson>[]),
    ];
    final tarlToday = [
      for (final p in plans)
        if (p.type == PlanType.tarl) p.dayFor(now)?.title,
    ].whereType<String>().firstOrNull;

    final theme = lessons.isNotEmpty
        ? '${lessons.first.grade} ${lessons.first.learningArea}: '
        '${lessons.first.subStrand}'
        : tarlToday ?? "this week's lessons";

    if (last.contains('quiz') || last.contains('test')) {
      if (lessons.isNotEmpty) {
        final topic = lessons.first.subStrand;
        return 'Quick quiz: $theme\n'
            '(Ask out loud or write on the board. 5 questions.)\n\n'
            '1. In your own words, what is "$topic"?\n'
            '2. Give one example of "$topic" from home or school.\n'
            '3. Show me how you would do the activity we did today.\n'
            '4. What is one thing you found difficult?\n'
            '5. How could you use "$topic" outside the classroom?\n\n'
            'Give 1 point per good answer and note who needs more help.';
      }
      return 'Quick quiz: $theme\n'
          '(Ask each question out loud, one learner at a time.)\n\n'
          '1. Beginner: Show a letter and ask for its sound.\n'
          '2. Letter level: Name three letters on the board.\n'
          '3. Word level: Read these words: cat, sun, pen.\n'
          '4. Paragraph: Read the sentence, then say who it is about.\n'
          '5. Story: Retell our story in your own words.\n\n'
          'Give 1 point per correct answer. Note who struggled in Session '
          'Updates so we can plan the next lesson.';
    }
    if (last.contains('game')) {
      return 'Three games for $theme:\n\n'
          '• Letter Hop: draw letters on the ground. Call a sound and '
          'learners hop to the right letter.\n'
          '• Word Bingo: learners make a grid of words. Call them out and '
          'the first full row wins.\n'
          '• Story Chain: each learner adds one sentence to a story.';
    }
    if (last.contains('idea')) {
      return 'Teaching ideas for $theme:\n\n'
          '• Use real objects, like a cup or a stone, when you teach a word.\n'
          '• Read aloud with lots of expression and let learners copy you.\n'
          '• Pair a stronger reader with a beginner.\n'
          '• Keep each activity under 10 minutes.';
    }
    if (last.contains('advice')) {
      return 'Some advice:\n\n'
          '• Start where the child is, not where the book says they should be.\n'
          '• Praise effort out loud, even for small wins.\n'
          '• Short, playful activities work better than long ones.';
    }
    if (last.contains('plan') || last.contains('lesson')) {
      return plans.isEmpty
          ? 'I do not have a plan for this week yet.'
          : plans.map(formatLessonPlan).join('\n\n———\n\n');
    }

    return 'I can help with your TaRL and classroom lesson plans, teaching '
        'ideas, classroom games, quizzes and advice. Tap one of the buttons '
        'below, or ask me something like "give me a game for word-level '
        'learners". (This is a test version with ready-made answers.)';
  }
}