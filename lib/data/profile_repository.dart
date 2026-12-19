import '../models/profile_details.dart';

abstract class ProfileRepository {
  Future<ProfileDetails> getDetails(String userId);
  Future<void> saveDetails(String userId, ProfileDetails details);
}

/// In-memory fake for the prototype. Resets when the app restarts.
class MockProfileRepository implements ProfileRepository {
  final Map<String, ProfileDetails> _byVolunteer = {};

  @override
  Future<ProfileDetails> getDetails(String userId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return _byVolunteer[userId] ?? const ProfileDetails();
  }

  @override
  Future<void> saveDetails(String userId, ProfileDetails details) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    _byVolunteer[userId] = details;
  }
}