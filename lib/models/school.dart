/// A school where volunteers are posted.
class School {
  const School({
    required this.id,
    required this.name,
    this.location,
    this.totalStudents,
    this.boys,
    this.girls,
  });

  final String id;
  final String name;

  /// These are whole-school figures (not just the TaRL camp).
  /// They are null until someone has recorded them.
  final String? location;
  final int? totalStudents;
  final int? boys;
  final int? girls;
}