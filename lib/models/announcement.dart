/// Who an announcement is for.
enum Audience { cohort1, cohort2, everyone }

extension AudienceInfo on Audience {
  String get label => switch (this) {
    Audience.cohort1 => 'Cohort 1',
    Audience.cohort2 => 'Cohort 2',
    Audience.everyone => 'Everyone',
  };

  /// Whether a volunteer in [cohort] should receive it.
  bool includes(int cohort) => switch (this) {
    Audience.cohort1 => cohort == 1,
    Audience.cohort2 => cohort == 2,
    Audience.everyone => true,
  };
}

/// A message sent by a coordinator to volunteers.
class Announcement {
  const Announcement({
    required this.id,
    required this.message,
    required this.sentAt,
    required this.audience,
    required this.isRead,
  });

  final String id;
  final String message;

  /// When it was (or will be) delivered. A time in the future means the
  /// announcement is scheduled and volunteers can't see it yet.
  final DateTime sentAt;
  final Audience audience;

  /// Whether this volunteer has already seen it.
  final bool isRead;

  bool get isScheduled => sentAt.isAfter(DateTime.now());

  Announcement copyWith({bool? isRead}) => Announcement(
    id: id,
    message: message,
    sentAt: sentAt,
    audience: audience,
    isRead: isRead ?? this.isRead,
  );
}