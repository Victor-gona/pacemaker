
import '../models/school.dart';

abstract class SchoolRepository {
  Future<List<School>> getSchools();

  Future<void> addSchool({
    required String name,
    String? location,
  });
}

class MockSchoolRepository implements SchoolRepository {
  @override
  Future<List<School>> getSchools() async {
    return const [
      School(id: 'sc1', name: "St. Paul's Gachororo"),
      School(id: 'sc2', name: 'Maua Primary'),
      School(id: 'sc3', name: 'KU Primary'),
      School(id: 'sc4', name: 'Kiwanja Primary'),
      School(id: 'sc5', name: 'Mathare Primary'),
      School(id: 'sc6', name: 'Githurai Primary'),
    ];
  }

  @override
  Future<void> addSchool({
    required String name,
    String? location,
  }) async {
    throw UnimplementedError(
      'Use FirebaseSchoolRepository instead.',
    );
  }
}
