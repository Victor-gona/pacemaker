import 'package:flutter/foundation.dart';

import '../data/services.dart';
import '../models/app_user.dart';
import '../models/assistant_context.dart';
import '../models/attendance_record.dart';
import '../models/chat_message.dart';
import '../models/learner.dart';
import '../models/lesson_plan.dart';
import '../models/profile_details.dart';
import '../models/tarl_camp.dart';
import '../models/tarl_session.dart';
import '../utils/formatters.dart';
import '../utils/lesson_plan_text.dart';

/// Runs the AI teaching assistant's conversation. It lives in the volunteer
/// shell, so the chat is kept while the app stays open.
class AssistantController extends ChangeNotifier {
  AssistantController(this.user);

  static const String _noClassroomPlan =
      'You have no classroom plan for this week yet. Tap "Classroom plan" '
      'to make one.';

  final AppUser user;

  final List<ChatMessage> _messages = [];
  LessonPlan? _tarlPlan;
  List<LessonPlan> _classroomPlans = [];
  AssistantContext? _context;
  bool _loadedSaved = false;
  bool _busy = false;
  String? _greetedKey;
  int _nextId = 1;

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get busy => _busy;

  List<LessonPlan> get _allPlans => [
    if (_tarlPlan != null) _tarlPlan!,
    ..._classroomPlans,
  ];

  /// Called each time the chat screen opens: refreshes what the assistant
  /// knows, makes this week's TaRL plan if there isn't one, and greets the
  /// volunteer by name once per day (again if they check in afterwards).
  /// Classroom plans are made on request, with [makeClassroomPlan].
  Future<void> open() async {
    if (_busy) return;
    _setBusy(true);
    try {
      final context = await _buildContext();
      _context = context;
      final weekStart = mondayOf(DateTime.now());

      if (!_loadedSaved) {
        final saved = await assistantRepository.getSavedPlans(user.id);
        _tarlPlan = saved
            .where((p) => p.type == PlanType.tarl)
            .firstOrNull;
        _classroomPlans =
            saved.where((p) => p.type == PlanType.classroom).toList();
        _loadedSaved = true;
      }

      // Only this week's plans count: a new week starts with a clean slate.
      if (_tarlPlan?.weekStart != weekStart) _tarlPlan = null;
      _classroomPlans =
          _classroomPlans.where((p) => p.weekStart == weekStart).toList();

      var madeNewPlan = false;
      if (_tarlPlan == null) {
        final plan = await assistantRepository.generateTarlPlan(context);
        await assistantRepository.savePlan(user.id, plan);
        _tarlPlan = plan;
        madeNewPlan = true;
      }

      final key = '${formatDate(DateTime.now())}|${context.checkedInToday}';
      if (key != _greetedKey) {
        _greetedKey = key;
        if (madeNewPlan) {
          _addAssistant("It's a new week, so I have made your TaRL plan.");
        }
        _addAssistant(_greeting(context));
      }
    } catch (_) {
      _addAssistant("Sorry, I couldn't get ready just now. Please try again.");
    } finally {
      _setBusy(false);
    }
  }

  Future<void> send(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _busy) return;

    _addUser(trimmed);
    _setBusy(true);
    try {
      final context = _context ?? await _buildContext();
      _context = context;
      final reply = await assistantRepository.reply(
        context: context,
        history: List.of(_messages),
        plans: _allPlans,
      );
      _addAssistant(reply);
    } catch (_) {
      _addAssistant("Sorry, I couldn't answer that just now. Please try again.");
    } finally {
      _setBusy(false);
    }
  }

  // --- TaRL plan -----------------------------------------------------

  /// Shows the plan we already have; no AI call needed.
  Future<void> showTarlPlan() async {
    if (_busy) return;
    _addUser("Show me this week's TaRL plan.");
    final plan = _tarlPlan;
    _addAssistant(
      plan == null
          ? 'I do not have a TaRL plan for this week yet.'
          : formatLessonPlan(plan),
    );
  }

  /// Replaces this week's TaRL plan with a fresh one.
  Future<void> newTarlPlan() async {
    if (_busy) return;
    _addUser('Make me a new TaRL plan for this week.');
    _setBusy(true);
    try {
      final context = _context ?? await _buildContext();
      _context = context;
      final plan = await assistantRepository.generateTarlPlan(context);
      await assistantRepository.savePlan(user.id, plan);
      _tarlPlan = plan;
      _addAssistant('Here is a fresh plan.\n\n${formatLessonPlan(plan)}');
    } catch (_) {
      _addAssistant("Sorry, I couldn't make a new plan. Please try again.");
    } finally {
      _setBusy(false);
    }
  }

  // --- Classroom plans -----------------------------------------------

  /// Makes a plan for one grade and learning area from the topics the
  /// volunteer typed. Making it again for the same grade and learning area
  /// replaces the earlier one.
  Future<void> makeClassroomPlan(ClassroomRequest request) async {
    if (_busy) return;
    _addUser('Make me a classroom lesson plan for Grade ${request.grade} '
        '${request.learningArea}.\nTopics: ${request.topics}');
    _setBusy(true);
    try {
      final context = _context ?? await _buildContext();
      _context = context;
      final plan =
      await assistantRepository.generateClassroomPlan(context, request);
      await assistantRepository.savePlan(user.id, plan);
      _classroomPlans = [
        for (final p in _classroomPlans)
          if (p.key != plan.key) p,
        plan,
      ];
      _addAssistant(formatLessonPlan(plan));
    } catch (_) {
      _addAssistant("Sorry, I couldn't make that plan. Please try again.");
    } finally {
      _setBusy(false);
    }
  }

  /// Shows this week's classroom plans; no AI call needed.
  Future<void> showClassroomPlans() async {
    if (_busy) return;
    _addUser('Show me my classroom plans for this week.');
    if (_classroomPlans.isEmpty) {
      _addAssistant(_noClassroomPlan);
      return;
    }
    for (final plan in _classroomPlans) {
      _addAssistant(formatLessonPlan(plan));
    }
  }

  /// Shows today's full classroom lesson plan(s); no AI call needed.
  Future<void> todaysLesson() async {
    if (_busy) return;
    _addUser("Show me today's lesson plan.");
    if (_classroomPlans.isEmpty) {
      _addAssistant(_noClassroomPlan);
      return;
    }

    final now = DateTime.now();
    final lessons = [
      for (final plan in _classroomPlans)
        ...(plan.dayFor(now)?.lessons ?? const <CbcLesson>[]),
    ];
    if (lessons.isEmpty) {
      _addAssistant('There is no classroom lesson planned for today.');
      return;
    }
    for (final lesson in lessons) {
      _addAssistant(formatCbcLesson(lesson));
    }
  }

  // --- helpers -------------------------------------------------------

  Future<AssistantContext> _buildContext() async {
    final id = user.id;
    final results = await Future.wait<Object>([
      profileRepository.getDetails(id),
      tarlRepository.getCamp(id),
      learnerRepository.getLearners(id),
      sessionRepository.getSessions(id),
      attendanceRepository.getToday(id),
    ]);

    final profile = results[0] as ProfileDetails;
    final camp = results[1] as TarlCamp;
    final learners = results[2] as List<Learner>;
    final sessions = results[3] as List<TarlSession>;
    final today = results[4] as AttendanceRecord;

    final byLevel = <ReadingLevel, int>{};
    for (final learner in learners) {
      byLevel[learner.level] = (byLevel[learner.level] ?? 0) + 1;
    }

    return AssistantContext(
      volunteerName: user.name,
      schoolName: camp.schoolName,
      classes: profile.classes,
      subjects: profile.subjects,
      learnersByLevel: byLevel,
      sessionsHeld: sessions.length,
      checkedInToday: today.checkIn != null,
    );
  }

  /// The greeting is written here, not by the AI, so it is instant.
  String _greeting(AssistantContext context) {
    final now = DateTime.now();
    final tarlDay = _tarlPlan?.dayFor(now);
    final lessons = [
      for (final plan in _classroomPlans)
        ...(plan.dayFor(now)?.lessons ?? const <CbcLesson>[]),
    ];

    final b = StringBuffer('Hello ${context.volunteerName}, welcome to today!');
    if (context.checkedInToday) {
      b.write(" You're checked in at ${context.schoolName}.");
    } else {
      b.write(" Don't forget to check in on the Home screen when you arrive.");
    }

    if (tarlDay == null && lessons.isEmpty) {
      b.write('\n\nThere is no lesson planned for today. I can still suggest '
          'a game or some ideas if you are meeting your learners.');
    } else {
      b.write('\n\nThis is what we are doing today:');
      if (tarlDay != null) {
        b.write('\n\nTaRL session: ${tarlDay.title}');
        for (final activity in tarlDay.activities) {
          b.write('\n• $activity');
        }
      }
      if (lessons.isNotEmpty) {
        b.write('\n\nClassroom lesson:');
        for (final lesson in lessons) {
          b.write('\n• ${lesson.grade} ${lesson.learningArea}: '
              '${lesson.subStrand}');
        }
        b.write('\n\nTap "Today\'s lesson" for the full classroom plan.');
      }
    }

    if (_classroomPlans.isEmpty) {
      b.write('\n\n$_noClassroomPlan');
    }
    return b.toString();
  }

  void _addUser(String text) {
    _messages.add(ChatMessage(id: _nextId++, text: text, isUser: true));
    notifyListeners();
  }

  void _addAssistant(String text) {
    _messages.add(ChatMessage(id: _nextId++, text: text, isUser: false));
    notifyListeners();
  }

  void _setBusy(bool value) {
    _busy = value;
    notifyListeners();
  }
}