import '../models/learner.dart';

abstract class LearnerRepository {
  Future<List<Learner>> getLearners(String userId);
  Future<List<Learner>> enrollLearners(String userId, List<NewLearner> learners);
}

/// In-memory fake for the prototype. Resets when the app restarts.
class MockLearnerRepository implements LearnerRepository {
  MockLearnerRepository() {
    _seedDemoLearners();
  }

  final Map<String, List<Learner>> _byVolunteer = {};
  int _nextId = 1;

  /// Sample learners for two of the demo volunteers at St. Paul's, so the
  /// coordinator's TaRL Progress screens have something to show. (The ids
  /// are matched by the sample sessions in the session repository.)
  void _seedDemoLearners() {
    const demo = <String, List<(String, String, Gender, ReadingLevel)>>{
      'd1': [
        ('dl1', 'Maurice Kameme', Gender.boy, ReadingLevel.letter),
        ('dl2', 'David King', Gender.boy, ReadingLevel.word),
        ('dl3', 'Juliet Ajiema', Gender.girl, ReadingLevel.beginner),
        ('dl4', 'Daniel Otieno', Gender.boy, ReadingLevel.paragraph),
        ('dl5', 'Moses Chweya', Gender.boy, ReadingLevel.story),
      ],
      'd2': [
        ('dl6', 'Winrose Abigael', Gender.girl, ReadingLevel.letter),
        ('dl7', 'Martha Ojiro', Gender.girl, ReadingLevel.word),
        ('dl8', 'John Ndungu', Gender.boy, ReadingLevel.beginner),
        ('dl9', 'Margaret Simiyu', Gender.girl, ReadingLevel.paragraph),
      ],
    };

    demo.forEach((volunteerId, list) {
      _byVolunteer[volunteerId] = [
        for (final (id, name, gender, level) in list)
          Learner(id: id, name: name, gender: gender, level: level),
      ];
    });
  }

  @override
  Future<List<Learner>> getLearners(String userId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return List.unmodifiable(_byVolunteer[userId] ?? const []);
  }

  @override
  Future<List<Learner>> enrollLearners(
      String userId,
      List<NewLearner> learners,
      ) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final list = _byVolunteer.putIfAbsent(userId, () => []);
    for (final l in learners) {
      list.add(Learner(
        id: 'l${_nextId++}',
        name: l.name,
        gender: l.gender,
        level: l.level,
      ));
    }
    return List.unmodifiable(list);
  }
}