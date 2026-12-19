/// A volunteer's quick judgement of how a learner is doing in a session.
enum Progress { improving, noChange, notImproving }

extension ProgressLabel on Progress {
  String get label => switch (this) {
    Progress.improving => 'Improving',
    Progress.noChange => 'No change',
    Progress.notImproving => 'Not improving',
  };
}

/// One TaRL session: who attended, and how each learner is progressing.
///
/// [attendance] maps a learner's id to true (present) or false (absent).
/// [progress] maps a learner's id to a quick progress rating.
/// [notes] maps a learner's id to a short progress note.
/// A learner with no entry in a map hasn't been marked yet.
class TarlSession {
  TarlSession({
    required this.number,
    required this.date,
    Map<String, bool>? attendance,
    Map<String, Progress>? progress,
    Map<String, String>? notes,
  })  : attendance = attendance ?? {},
        progress = progress ?? {},
        notes = notes ?? {};

  final int number;
  final DateTime date;
  final Map<String, bool> attendance;
  final Map<String, Progress> progress;
  final Map<String, String> notes;

  TarlSession copy() => TarlSession(
    number: number,
    date: date,
    attendance: Map<String, bool>.of(attendance),
    progress: Map<String, Progress>.of(progress),
    notes: Map<String, String>.of(notes),
  );
}