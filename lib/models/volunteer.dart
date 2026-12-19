
/// A volunteer as seen by a coordinator or super coordinator.
class Volunteer {
  const Volunteer({
    required this.id,
    required this.name,
    required this.cohort,
    required this.schoolName,
    this.phone = '',
    this.classes = '',
    this.subjects = '',
    this.active = true,
  });

  final String id;
  final String name;

  /// 1 or 2.
  final int cohort;

  final String schoolName;
  final String phone;
  final String classes;
  final String subjects;

  /// Whether the volunteer account is active.
  final bool active;
}

/// What a coordinator fills in on the New Volunteer screen.
class NewVolunteer {
  const NewVolunteer({
    required this.name,
    required this.email,
    required this.phone,
    required this.schoolName,
    required this.cohort,
    required this.temporaryPassword,
  });

  final String name;
  final String email;
  final String phone;
  final String schoolName;
  final int cohort;
  final String temporaryPassword;
}
