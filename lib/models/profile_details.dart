/// The details a volunteer fills in about themselves.
/// (Their name and school come from the system, not from here.)
///
/// [boys] and [girls] are whole-school numbers (not just the TaRL camp).
/// They belong to the school, so if two volunteers at the same school save
/// them, the latest save is kept.
class ProfileDetails {
  const ProfileDetails({
    this.phone = '',
    this.email = '',
    this.classes = '',
    this.subjects = '',
    this.boys,
    this.girls,
  });

  final String phone;
  final String email;
  final String classes;
  final String subjects;
  final int? boys;
  final int? girls;
}
