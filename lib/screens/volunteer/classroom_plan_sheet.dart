import 'package:flutter/material.dart';

import '../../models/curriculum.dart';
import '../../models/lesson_plan.dart';
import '../../theme/app_theme.dart';

/// Asks the volunteer for a grade, a learning area and this week's topics.
/// Returns null if they close it without making a plan.
Future<ClassroomRequest?> showClassroomPlanSheet(BuildContext context) {
  return showModalBottomSheet<ClassroomRequest>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) => const _ClassroomPlanSheet(),
  );
}

class _ClassroomPlanSheet extends StatefulWidget {
  const _ClassroomPlanSheet();

  @override
  State<_ClassroomPlanSheet> createState() => _ClassroomPlanSheetState();
}

class _ClassroomPlanSheetState extends State<_ClassroomPlanSheet> {
  final _topics = TextEditingController();
  int? _grade;
  String? _area;
  String? _error;

  @override
  void dispose() {
    _topics.dispose();
    super.dispose();
  }

  void _submit() {
    final topics = _topics.text.trim();
    if (_grade == null || _area == null || topics.isEmpty) {
      setState(() => _error = 'Pick a grade and a learning area, and type '
          "this week's topics.");
      return;
    }
    Navigator.of(context).pop(
      ClassroomRequest(grade: _grade!, learningArea: _area!, topics: topics),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        24,
        20,
        24,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Classroom lesson plan', style: text.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Tell me what you are teaching this week.',
            style: text.bodySmall?.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: 20),
          DropdownButtonFormField<int>(
            value: _grade,
            isExpanded: true,
            hint: const Text('Select grade'),
            decoration: const InputDecoration(labelText: 'GRADE'),
            items: [
              for (final g in kGrades)
                DropdownMenuItem(value: g, child: Text('Grade $g')),
            ],
            onChanged: (g) => setState(() {
              _grade = g;
              _area = null; // the learning areas change with the grade
              _error = null;
            }),
          ),
          const SizedBox(height: 20),
          DropdownButtonFormField<String>(
            // A new key rebuilds the field, clearing its old selection.
            key: ValueKey(_grade),
            value: _area,
            isExpanded: true,
            hint: Text(_grade == null ? 'Pick a grade first' : 'Select learning area'),
            decoration: const InputDecoration(labelText: 'LEARNING AREA'),
            items: _grade == null
                ? const []
                : [
              for (final area in learningAreasFor(_grade!))
                DropdownMenuItem(
                  value: area,
                  child: Text(area, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: _grade == null
                ? null
                : (a) => setState(() {
              _area = a;
              _error = null;
            }),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _topics,
            minLines: 2,
            maxLines: 4,
            maxLength: 200,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            decoration: const InputDecoration(
              labelText: 'TOPICS THIS WEEK',
              hintText: 'e.g. Fractions, adding fractions',
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              style: text.bodyMedium?.copyWith(color: AppColors.red),
            ),
          ],
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _submit,
            child: const Text('MAKE MY PLAN'),
          ),
        ],
      ),
    );
  }
}