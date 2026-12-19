import 'package:flutter/material.dart';

import '../../data/services.dart';
import '../../models/school.dart';
import '../../models/volunteer.dart';
import '../../theme/app_theme.dart';
import '../../widgets/fade_route.dart';
import '../../widgets/red_action_button.dart';
import 'school_details_screen.dart';

/// Every school, as red buttons. Tap one to see its details.
class SchoolsScreen extends StatefulWidget {
  const SchoolsScreen({super.key});

  @override
  State<SchoolsScreen> createState() => _SchoolsScreenState();
}

class _SchoolsScreenState extends State<SchoolsScreen> {
  List<School> _schools = [];
  List<Volunteer> _volunteers = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait<Object>([
        schoolRepository.getSchools(),
        volunteerRepository.getVolunteers(),
      ]);
      if (!mounted) return;
      setState(() {
        _schools = results[0] as List<School>;
        _volunteers = results[1] as List<Volunteer>;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = "Couldn't load the schools.");
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final withVolunteers = _volunteers.map((v) => v.schoolName).toSet().length;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            Row(
              children: [
                const Icon(Icons.school_rounded, size: 48, color: AppColors.red),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _loading
                        ? 'Our Volunteers'
                        : 'Our Volunteers are in $withVolunteers '
                        'school${withVolunteers == 1 ? '' : 's'}',
                    style: text.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null) ...[
              Text(_error!, style: text.bodyMedium),
              TextButton(onPressed: _load, child: const Text('Try again')),
            ] else
              for (final school in _schools)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: RedActionButton(
                    label: school.name,
                    onTap: () => Navigator.of(context).push(
                      fadeRoute(
                        SchoolDetailsScreen(
                          school: school,
                          volunteers: _volunteers
                              .where((v) => v.schoolName == school.name)
                              .toList(),
                        ),
                      ),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}