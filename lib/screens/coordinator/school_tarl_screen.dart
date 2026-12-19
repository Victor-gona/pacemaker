
import 'package:flutter/material.dart';

import '../../data/services.dart';
import '../../models/learner.dart';
import '../../models/school.dart';
import '../../models/school_learner.dart';
import '../../theme/app_theme.dart';
import '../../widgets/fade_route.dart';
import 'learner_progress_screen.dart';

class SchoolTarlScreen extends StatefulWidget {
  const SchoolTarlScreen({
    super.key,
    required this.school,
  });

  final School school;

  @override
  State<SchoolTarlScreen> createState() => _SchoolTarlScreenState();
}

class _SchoolTarlScreenState extends State<SchoolTarlScreen> {
  List<SchoolLearner> _learners = [];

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
      final learners = await tarlProgressRepository
          .getSchoolLearners(widget.school.name);

      if (!mounted) return;

      setState(() {
        _learners = learners;
      });

      debugPrint('DISPLAYING LEARNERS: ${_learners.length}');
    } catch (e) {
      debugPrint('COORDINATOR LEARNERS ERROR: $e');

      if (!mounted) return;

      setState(() {
        _error = "Couldn't load the learners: $e";
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  String _part(int n, String one, String many) {
    return '$n ${n == 1 ? one : many}';
  }

  Widget _summaryCard() {
    final total = _learners.length;

    final boys = _learners
        .where((l) => l.learner.gender == Gender.boy)
        .length;

    final girls = _learners
        .where((l) => l.learner.gender == Gender.girl)
        .length;

    const white = TextStyle(color: Colors.white);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.red,
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: total == 0
          ? Text(
        'No learners have been enrolled at ${widget.school.name} yet.',
        style: white.copyWith(
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      )
          : Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${widget.school.name} has '
                '${_part(total, 'learner', 'learners')} '
                'in the TaRL Camp',
            style: white.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${_part(boys, 'boy', 'boys')} and '
                '${_part(girls, 'girl', 'girls')}',
            style: white.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap on their names to view progress',
            style: white.copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _learnerCard(SchoolLearner learner) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.field,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.of(context).push(
              fadeRoute(
                LearnerProgressScreen(
                  schoolLearner: learner,
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  child: Icon(Icons.person),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        learner.learner.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${learner.learner.gender.label} • '
                            '${learner.learner.level.label}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        title: Text(widget.school.name),
      ),
      body: SafeArea(
        child: _loading
            ? const Center(
          child: CircularProgressIndicator(),
        )
            : _error != null
            ? Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _load,
                  child: const Text('Try again'),
                ),
              ],
            ),
          ),
        )
            : RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              24, 16, 24, 32,
            ),
            children: [
              _summaryCard(),
              const SizedBox(height: 20),
              const Text(
                'Enrolled Learners',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              if (_learners.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'No learners found at this school.',
                    textAlign: TextAlign.center,
                  ),
                )
              else
                for (final learner in _learners)
                  _learnerCard(learner),
            ],
          ),
        ),
      ),
    );
  }
}
