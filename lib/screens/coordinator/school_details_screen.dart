import 'package:flutter/material.dart';

import '../../models/school.dart';
import '../../models/volunteer.dart';
import '../../theme/app_theme.dart';

/// One school: where it is, who volunteers there, and its student numbers.
class SchoolDetailsScreen extends StatelessWidget {
  const SchoolDetailsScreen({
    super.key,
    required this.school,
    required this.volunteers,
  });

  final School school;
  final List<Volunteer> volunteers;

  static const _label = TextStyle(fontSize: 16, fontWeight: FontWeight.w700);
  static const _value = TextStyle(fontSize: 16);

  @override
  Widget build(BuildContext context) {
    // Like your design, show first names only.
    final names = [for (final v in volunteers) v.name.split(' ').first];
    final hasNumbers = school.totalStudents != null;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.field,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                school.name,
                style:
                const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 24),
            Text.rich(TextSpan(children: [
              const TextSpan(text: 'Location: ', style: _label),
              TextSpan(text: school.location ?? 'Not added yet', style: _value),
            ])),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Volunteers: ', style: _label),
                Expanded(
                  child: names.isEmpty
                      ? const Text('None assigned yet', style: _value)
                      : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final name in names)
                        Text(name, style: _value),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (hasNumbers) ...[
              Text.rich(TextSpan(children: [
                const TextSpan(text: 'Total Students: ', style: _label),
                TextSpan(text: '${school.totalStudents}', style: _value),
              ])),
              const SizedBox(height: 4),
              Text.rich(TextSpan(children: [
                const TextSpan(text: 'Boys: ', style: _label),
                TextSpan(text: '${school.boys ?? '-'}', style: _value),
              ])),
              const SizedBox(height: 4),
              Text.rich(TextSpan(children: [
                const TextSpan(text: 'Girls: ', style: _label),
                TextSpan(text: '${school.girls ?? '-'}', style: _value),
              ])),
            ] else
              Text.rich(TextSpan(children: [
                const TextSpan(text: 'Student numbers: ', style: _label),
                TextSpan(
                  text: 'Not added yet',
                  style: _value.copyWith(color: AppColors.muted),
                ),
              ])),
          ],
        ),
      ),
    );
  }
}