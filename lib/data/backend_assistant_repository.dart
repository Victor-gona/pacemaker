
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;

import '../models/assistant_context.dart';
import '../models/chat_message.dart';
import '../models/learner.dart';
import '../models/lesson_plan.dart';
import '../utils/formatters.dart';
import 'assistant_repository.dart';

class BackendAssistantRepository implements AssistantRepository {
  BackendAssistantRepository({
    FirebaseFirestore? firestore,
    http.Client? client,
  })  : _db = firestore ?? FirebaseFirestore.instance,
        _client = client ?? http.Client();

  final FirebaseFirestore _db;
  final http.Client _client;

  // Android emulator address for the backend running on your computer.
  static const String baseUrl = 'http://10.0.2.2:3000';

  CollectionReference<Map<String, dynamic>> _plans(String userId) =>
      _db.collection('users').doc(userId).collection('assistant_plans');

  Future<Map<String, dynamic>> _post(
      String path,
      Map<String, dynamic> body,
      ) async {
    final response = await _client
        .post(
      Uri.parse('$baseUrl$path'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    )
        .timeout(const Duration(seconds: 90));

    final data = jsonDecode(response.body);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = data is Map
          ? data['error']?.toString() ?? 'AI request failed.'
          : 'AI request failed.';
      throw Exception(message);
    }

    if (data is! Map<String, dynamic>) {
      throw Exception('The AI server returned an invalid response.');
    }

    return data;
  }

  Map<String, dynamic> _contextToMap(AssistantContext context) => {
    'volunteerName': context.volunteerName,
    'schoolName': context.schoolName,
    'classes': context.classes,
    'subjects': context.subjects,
    'learnerCount': context.learnerCount,
    'learnersByLevel': {
      for (final level in ReadingLevel.values)
        level.name: context.learnersByLevel[level] ?? 0,
    },
    'readingLevelLabels': {
      for (final level in ReadingLevel.values)
        level.name: level.label,
    },
    'sessionsHeld': context.sessionsHeld,
    'checkedInToday': context.checkedInToday,
  };

  Map<String, dynamic> _lessonToMap(CbcLesson lesson) => {
    'grade': lesson.grade,
    'learningArea': lesson.learningArea,
    'strand': lesson.strand,
    'subStrand': lesson.subStrand,
    'outcomes': lesson.outcomes,
    'inquiryQuestion': lesson.inquiryQuestion,
    'resources': lesson.resources,
    'introduction': lesson.introduction,
    'development': lesson.development,
    'conclusion': lesson.conclusion,
    'assessment': lesson.assessment,
    'competencies': lesson.competencies,
    'values': lesson.values,
  };

  Map<String, dynamic> _planToMap(LessonPlan plan) => {
    'type': plan.type.name,
    'weekStart': Timestamp.fromDate(plan.weekStart),
    'grade': plan.grade,
    'learningArea': plan.learningArea,
    'topics': plan.topics,
    'days': plan.days
        .map((day) => {
      'label': day.label,
      'title': day.title,
      'activities': day.activities,
      'lessons': day.lessons.map(_lessonToMap).toList(),
    })
        .toList(),
  };

  LessonPlan _planFromMap(Map<String, dynamic> data) {
    final type = PlanType.values.firstWhere(
          (value) => value.name == data['type'],
      orElse: () => PlanType.tarl,
    );

    final rawDate = data['weekStart'];
    final weekStart = rawDate is Timestamp
        ? rawDate.toDate()
        : DateTime.tryParse(rawDate?.toString() ?? '') ?? DateTime.now();

    final rawDays = data['days'] as List? ?? [];

    return LessonPlan(
      type: type,
      weekStart: weekStart,
      grade: (data['grade'] as num?)?.toInt(),
      learningArea: data['learningArea']?.toString(),
      topics: data['topics']?.toString(),
      days: rawDays.map((rawDay) {
        final day = Map<String, dynamic>.from(rawDay as Map);

        final rawLessons = day['lessons'] as List? ?? [];

        return LessonDay(
          label: day['label']?.toString() ?? '',
          title: day['title']?.toString() ?? '',
          activities: _stringList(day['activities']),
          lessons: rawLessons.map((rawLesson) {
            final lesson = Map<String, dynamic>.from(rawLesson as Map);

            return CbcLesson(
              grade: lesson['grade']?.toString() ?? '',
              learningArea: lesson['learningArea']?.toString() ?? '',
              strand: lesson['strand']?.toString() ?? '',
              subStrand: lesson['subStrand']?.toString() ?? '',
              outcomes: _stringList(lesson['outcomes']),
              inquiryQuestion:
              lesson['inquiryQuestion']?.toString() ?? '',
              resources: _stringList(lesson['resources']),
              introduction: lesson['introduction']?.toString() ?? '',
              development: _stringList(lesson['development']),
              conclusion: lesson['conclusion']?.toString() ?? '',
              assessment: lesson['assessment']?.toString() ?? '',
              competencies: _stringList(lesson['competencies']),
              values: _stringList(lesson['values']),
            );
          }).toList(),
        );
      }).toList(),
    );
  }

  List<String> _stringList(dynamic value) {
    if (value is! List) return [];
    return value.map((item) => item.toString()).toList();
  }

  @override
  Future<LessonPlan> generateTarlPlan(AssistantContext context) async {
    final data = await _post('/api/tarl-plan', {
      'context': _contextToMap(context),
    });

    final rawDays = data['days'] as List? ?? [];

    if (rawDays.length != 5) {
      throw Exception('The AI did not return a complete five-day TaRL plan.');
    }

    return LessonPlan(
      type: PlanType.tarl,
      weekStart: mondayOf(DateTime.now()),
      days: rawDays.map((rawDay) {
        final day = Map<String, dynamic>.from(rawDay as Map);

        return LessonDay(
          label: day['label']?.toString() ?? '',
          title: day['title']?.toString() ?? '',
          activities: _stringList(day['activities']),
        );
      }).toList(),
    );
  }

  @override
  Future<LessonPlan> generateClassroomPlan(
      AssistantContext context,
      ClassroomRequest request,
      ) async {
    final data = await _post('/api/classroom-plan', {
      'context': _contextToMap(context),
      'request': {
        'grade': request.grade,
        'learningArea': request.learningArea,
        'topics': request.topics,
      },
    });

    final rawDays = data['days'] as List? ?? [];

    if (rawDays.length != 5) {
      throw Exception(
        'The AI did not return a complete five-day classroom plan.',
      );
    }

    final days = rawDays.map((rawDay) {
      final day = Map<String, dynamic>.from(rawDay as Map);
      final rawLessons = day['lessons'] as List? ?? [];

      return LessonDay(
        label: day['label']?.toString() ?? '',
        title: day['title']?.toString() ?? '',
        lessons: rawLessons.map((rawLesson) {
          final lesson = Map<String, dynamic>.from(rawLesson as Map);

          return CbcLesson(
            grade: lesson['grade']?.toString() ?? 'Grade ${request.grade}',
            learningArea:
            lesson['learningArea']?.toString() ?? request.learningArea,
            strand: lesson['strand']?.toString() ?? '',
            subStrand: lesson['subStrand']?.toString() ?? '',
            outcomes: _stringList(lesson['outcomes']),
            inquiryQuestion: lesson['inquiryQuestion']?.toString() ?? '',
            resources: _stringList(lesson['resources']),
            introduction: lesson['introduction']?.toString() ?? '',
            development: _stringList(lesson['development']),
            conclusion: lesson['conclusion']?.toString() ?? '',
            assessment: lesson['assessment']?.toString() ?? '',
            competencies: _stringList(lesson['competencies']),
            values: _stringList(lesson['values']),
          );
        }).toList(),
      );
    }).toList();

    return LessonPlan(
      type: PlanType.classroom,
      weekStart: mondayOf(DateTime.now()),
      grade: request.grade,
      learningArea: request.learningArea,
      topics: request.topics.trim(),
      days: days,
    );
  }

  @override
  Future<List<LessonPlan>> getSavedPlans(String userId) async {
    final snapshot = await _plans(userId).get();

    return snapshot.docs
        .map((doc) => _planFromMap(doc.data()))
        .toList();
  }

  @override
  Future<void> savePlan(String userId, LessonPlan plan) async {
    final documentId = plan.type == PlanType.tarl
        ? 'tarl'
        : 'classroom_${plan.grade}_${Uri.encodeComponent((plan.learningArea ?? '').toLowerCase())}';

    await _plans(userId).doc(documentId).set(_planToMap(plan));
  }

  @override
  Future<String> reply({
    required AssistantContext context,
    required List<ChatMessage> history,
    required List<LessonPlan> plans,
  }) async {
    final data = await _post('/api/chat', {
      'message': history.isEmpty ? '' : history.last.text,
      'context': _contextToMap(context),
      'history': history
          .map((message) => {
        'text': message.text,
        'isUser': message.isUser,
      })
          .toList(),
      'plans': plans.map(_planToMap).toList(),
    });

    return data['reply']?.toString() ?? 'No response received.';
  }
}
