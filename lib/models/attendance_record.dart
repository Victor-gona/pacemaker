/// Today's attendance for one volunteer.
class AttendanceRecord {
  const AttendanceRecord({this.checkIn, this.checkOut});

  final DateTime? checkIn;
  final DateTime? checkOut;

  bool get isCheckedIn => checkIn != null && checkOut == null;
  bool get isCheckedOut => checkIn != null && checkOut != null;

  Duration? get total =>
      isCheckedOut ? checkOut!.difference(checkIn!) : null;
}