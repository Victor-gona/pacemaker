
import 'package:flutter/material.dart';

import '../../data/services.dart';
import '../../models/app_user.dart';
import '../../models/learner.dart';
import '../../theme/app_theme.dart';

class RegisterLearnersScreen extends StatefulWidget {
  const RegisterLearnersScreen({super.key, required this.user});

  final AppUser user;

  @override
  State<RegisterLearnersScreen> createState() =>
      _RegisterLearnersScreenState();
}

class _LearnerRow {
  final TextEditingController name = TextEditingController();
  ReadingLevel? level;
  Gender? gender;
}

class _RegisterLearnersScreenState
    extends State<RegisterLearnersScreen> {
  final List<_LearnerRow> _rows =
  List.generate(3, (_) => _LearnerRow());

  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    for (final row in _rows) {
      row.name.dispose();
    }
    super.dispose();
  }

  void _addRow() {
    setState(() {
      _rows.add(_LearnerRow());
    });
  }

  void _removeRow(_LearnerRow row) {
    setState(() {
      _rows.remove(row);
      row.name.dispose();

      if (_rows.isEmpty) {
        _rows.add(_LearnerRow());
      }
    });
  }

  Future<void> _save() async {
    final learners = <NewLearner>[];

    for (final row in _rows) {
      final name = row.name.text.trim();

      if (name.isEmpty &&
          row.level == null &&
          row.gender == null) {
        continue;
      }

      if (name.isEmpty ||
          row.level == null ||
          row.gender == null) {
        setState(() {
          _error =
          'Each learner needs a name, Boy or Girl, and a baseline level.';
        });
        return;
      }

      learners.add(
        NewLearner(
          name: name,
          gender: row.gender!,
          level: row.level!,
        ),
      );
    }

    if (learners.isEmpty) {
      setState(() {
        _error = 'Add at least one learner.';
      });
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await learnerRepository.enrollLearners(
        widget.user.id,
        learners,
      );

      if (!mounted) return;

      final count = learners.length;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            count == 1
                ? '1 learner saved'
                : '$count learners saved',
          ),
        ),
      );

      Navigator.of(context).pop();
    } catch (e) {
      debugPrint('LEARNER SAVE ERROR: $e');

      if (!mounted) return;

      setState(() {
        _error = 'Could not save: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    const headerStyle = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w700,
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.edit_document,
                        size: 36,
                        color: AppColors.red,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Register Learners',
                        style: text.titleLarge,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  const Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: Text('Name', style: headerStyle),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        flex: 5,
                        child: Text(
                          'Baseline Assessment',
                          style: headerStyle,
                        ),
                      ),
                      SizedBox(width: 40),
                    ],
                  ),

                  const Divider(
                    color: AppColors.ink,
                    thickness: 1.5,
                  ),
                  const SizedBox(height: 8),

                  for (final row in _rows)
                    Padding(
                      key: ObjectKey(row),
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                flex: 5,
                                child: TextField(
                                  controller: row.name,
                                  textCapitalization:
                                  TextCapitalization.words,
                                  decoration: const InputDecoration(
                                    hintText: 'Learner name',
                                    isDense: true,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                flex: 5,
                                child:
                                DropdownButtonFormField<ReadingLevel>(
                                  value: row.level,
                                  isExpanded: true,
                                  hint: const Text('Level'),
                                  decoration: const InputDecoration(
                                    isDense: true,
                                  ),
                                  items: [
                                    for (final level
                                    in ReadingLevel.values)
                                      DropdownMenuItem(
                                        value: level,
                                        child: Text(level.label),
                                      ),
                                  ],
                                  onChanged: (level) {
                                    setState(() {
                                      row.level = level;
                                    });
                                  },
                                ),
                              ),
                              SizedBox(
                                width: 40,
                                child: IconButton(
                                  tooltip: 'Remove',
                                  icon: const Icon(
                                    Icons.close,
                                    size: 20,
                                  ),
                                  onPressed: () => _removeRow(row),
                                ),
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Wrap(
                              spacing: 8,
                              children: [
                                for (final gender in Gender.values)
                                  ChoiceChip(
                                    label: Text(gender.label),
                                    selected: row.gender == gender,
                                    showCheckmark: false,
                                    visualDensity:
                                    VisualDensity.compact,
                                    selectedColor: AppColors.yellow,
                                    labelStyle: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.ink,
                                    ),
                                    onSelected: (_) {
                                      setState(() {
                                        row.gender = gender;
                                      });
                                    },
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: _addRow,
                      icon: const Icon(Icons.add),
                      label: const Text('Add learner'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.red,
                      ),
                    ),
                  ),

                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _error!,
                      style: text.bodyMedium?.copyWith(
                        color: AppColors.red,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Text('SAVE'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
