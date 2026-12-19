import '../models/tarl_camp.dart';

abstract class TarlRepository {
  Future<TarlCamp> getCamp(String userId);
}

/// Fake data for the prototype.
class MockTarlRepository implements TarlRepository {
  @override
  Future<TarlCamp> getCamp(String userId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return const TarlCamp(schoolName: "St. Paul's Gachororo");
  }
}