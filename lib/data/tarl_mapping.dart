import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/learner.dart';
import '../models/tarl_session.dart';

Map<String, dynamic> tarlSessionToMap(TarlSession s) => {
  'number': s.number,
  'date': Timestamp.fromDate(s.date),
  'attendance': Map<String, bool>.of(s.attendance),
  'progress': {
    for (final e in s.progress.entries) e.key: e.value.name,
  },
  'notes': Map<String, String>.of(s.notes),
  'updatedAt': FieldValue.serverTimestamp(),
};

TarlSession tarlSessionFromMap(Map<String, dynamic> data) {
  final attendanceRaw = data['attendance'];
  final progressRaw = data['progress'];
  final notesRaw = data['notes'];

  return TarlSession(
    number: (data['number'] as num?)?.toInt() ?? 0,
    date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
    attendance: {
      if (attendanceRaw is Map)
        for (final e in attendanceRaw.entries) e.key.toString(): e.value == true,
    },
    progress: {
      if (progressRaw is Map)
        for (final e in progressRaw.entries)
          if (progressFromName(e.value) != null)
            e.key.toString(): progressFromName(e.value)!,
    },
    notes: {
      if (notesRaw is Map)
        for (final e in notesRaw.entries) e.key.toString(): e.value.toString(),
    },
  );
}

Progress? progressFromName(Object? name) {
  for (final p in Progress.values) {
    if (p.name == name) return p;
  }
  return null;
}

Gender genderFromName(Object? name) {
  for (final g in Gender.values) {
    if (g.name == name) return g;
  }
  return Gender.boy;
}

ReadingLevel levelFromName(Object? name) {
  for (final l in ReadingLevel.values) {
    if (l.name == name) return l;
  }
  return ReadingLevel.beginner;
}