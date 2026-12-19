
import 'package:flutter/material.dart';

import '../../data/services.dart';
import '../../models/school.dart';
import '../../widgets/fade_route.dart';
import '../../widgets/red_action_button.dart';
import 'school_tarl_screen.dart';

class TarlProgressScreen extends StatefulWidget {
  const TarlProgressScreen({super.key});

  @override
  State<TarlProgressScreen> createState() =>
      _TarlProgressScreenState();
}

class _TarlProgressScreenState extends State<TarlProgressScreen> {
  List<School> _schools = [];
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
      final schools = await schoolRepository.getSchools();

      if (!mounted) return;

      setState(() {
        _schools = schools;
      });
    } catch (e) {
      debugPrint('SCHOOLS LOADING ERROR: $e');

      if (!mounted) return;

      setState(() {
        _error = "Couldn't load the schools: $e";
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        title: const Text('TaRL Progress'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          children: [
            Text(
              'Select a school',
              style: text.titleLarge,
            ),
            const SizedBox(height: 16),

            if (_loading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_error != null) ...[
              Text(
                _error!,
                style: text.bodyMedium?.copyWith(
                  color: Colors.red,
                ),
              ),
              TextButton(
                onPressed: _load,
                child: const Text('Try again'),
              ),
            ] else if (_schools.isEmpty)
              const Text('No schools have been registered yet.')
            else
              for (final school in _schools)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: RedActionButton(
                    label: school.name,
                    onTap: () {
                      Navigator.of(context).push(
                        fadeRoute(
                          SchoolTarlScreen(school: school),
                        ),
                      );
                    },
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
