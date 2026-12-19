/// Grades the volunteers' schools cover.
const List<int> kGrades = [1, 2, 3, 4, 5, 6, 7, 8, 9];

/// Learning areas for each grade, following KICD's rationalised CBC.
/// Lower primary (1-3): 7 areas. Upper primary (4-6): 8. Junior school
/// (7-9): 9. To fix a name, change it here: this is the only place.
List<String> learningAreasFor(int grade) {
  if (grade <= 3) {
    return const [
      'Indigenous Language Activities',
      'Kiswahili Language Activities',
      'English Language Activities',
      'Mathematical Activities',
      'Christian Religious Education Activities (CRE)',
      'Environmental Activities',
      'Creative Activities',
    ];
  }
  if (grade <= 6) {
    return const [
      'English',
      'Mathematics',
      'Kiswahili',
      'Science and Technology',
      'Social Studies',
      'Agriculture and Nutrition',
      'Christian Religious Education (CRE)',
      'Creative Arts',
    ];
  }
  return const [
    'English',
    'Mathematics',
    'Kiswahili',
    'Integrated Science',
    'Pre-Technical Studies',
    'Social Studies',
    'Agriculture and Nutrition',
    'Christian Religious Education (CRE)',
    'Creative Arts and Sports',
  ];
}