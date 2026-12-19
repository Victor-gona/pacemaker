/// The five reading levels from the TaRL baseline assessment.
enum ReadingLevel { beginner, letter, word, paragraph, story }

extension ReadingLevelLabel on ReadingLevel {
  String get label => switch (this) {
        ReadingLevel.beginner => 'Beginner',
        ReadingLevel.letter => 'Letter level',
        ReadingLevel.word => 'Word level',
        ReadingLevel.paragraph => 'Paragraph',
        ReadingLevel.story => 'Story',
      };
}

enum Gender { boy, girl }

extension GenderLabel on Gender {
  String get label => switch (this) {
        Gender.boy => 'Boy',
        Gender.girl => 'Girl',
      };
}

/// A learner who has been saved, so the backend has given them an id.
class Learner {
  const Learner({
    required this.id,
    required this.name,
    required this.gender,
    required this.level,
  });

  final String id;
  final String name;
  final Gender gender;
  final ReadingLevel level;
}

/// A learner being enrolled. No id yet, because it isn't saved.
class NewLearner {
  const NewLearner({
    required this.name,
    required this.gender,
    required this.level,
  });

  final String name;
  final Gender gender;
  final ReadingLevel level;
}
