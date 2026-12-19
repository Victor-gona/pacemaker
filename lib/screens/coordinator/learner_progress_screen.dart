import 'package:flutter/material.dart';

import '../../data/services.dart';
import '../../models/learner.dart';
import '../../models/school_learner.dart';
import '../../models/tarl_session.dart';
import '../../theme/app_theme.dart';
import '../../utils/progress_style.dart';

/// One learner: their baseline reading level, then session by session
/// whether they came, how they are doing, and any note the volunteer made.
class LearnerProgressScreen extends StatefulWidget {
  const LearnerProgressScreen({super.key, required this.schoolLearner});

  final SchoolLearner schoolLearner;

  @override
  State<LearnerProgressScreen> createState() => _LearnerProgressScreenState();
}

class _LearnerProgressScreenState extends State<LearnerProgressScreen> {
  static const Color _green = Color(0xFF34C759);

  List<LearnerSession> _rows = [];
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
      final rows = await tarlProgressRepository.getLearnerSessions(
        volunteerId: widget.schoolLearner.volunteerId,
        learnerId: widget.schoolLearner.learner.id,
      );
      if (!mounted) return;
      setState(() => _rows = rows);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = "Couldn't load this learner's progress.");
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final learner = widget.schoolLearner.learner;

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
              child: Column(
                children: [
                  Text(
                    learner.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Baseline Assessment',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    learner.level.label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Center(
              child: Text(
                'Volunteer: ${widget.schoolLearner.volunteerName}',
                style: text.bodySmall?.copyWith(color: AppColors.muted),
              ),
            ),
            const SizedBox(height: 16),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null) ...[
              Text(_error!, style: text.bodyMedium),
              TextButton(onPressed: _load, child: const Text('Try again')),
            ] else if (_rows.isEmpty)
              Text(
                'No sessions have been recorded yet.',
                style: text.bodyMedium?.copyWith(color: AppColors.muted),
              )
            else
              ..._table(),
          ],
        ),
      ),
    );
  }

  List<Widget> _table() {
    const head = TextStyle(fontSize: 15, fontWeight: FontWeight.w700);

    return [
      Container(
        padding: const EdgeInsets.only(bottom: 8),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.ink, width: 1.5)),
        ),
        child: const Row(
          children: [
            Expanded(
              flex: 2,
              child: Text('Session', textAlign: TextAlign.center, style: head),
            ),
            Expanded(
              flex: 3,
              child:
              Text('Attendance', textAlign: TextAlign.center, style: head),
            ),
            Expanded(flex: 6, child: Text('Notes', style: head)),
          ],
        ),
      ),
      for (final row in _rows) _row(row),
    ];
  }

  Widget _row(LearnerSession r) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.field)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              '${r.number}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            flex: 3,
            child: Center(child: _attendance(r.present)),
          ),
          Expanded(flex: 6, child: _notes(r)),
        ],
      ),
    );
  }

  Widget _attendance(bool? present) {
    if (present == null) {
      return const Text('-', style: TextStyle(color: AppColors.muted));
    }
    return present
        ? const Icon(Icons.check_rounded, color: _green, size: 26)
        : const Icon(Icons.close_rounded, color: AppColors.red, size: 24);
  }

  Widget _notes(LearnerSession r) {
    final progress = r.progress;
    if (progress == null && r.note.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (progress != null)
          Row(
            children: [
              Icon(progressIcon(progress), size: 18, color: progressColor(progress)),
              const SizedBox(width: 4),
              Text(
                progress.label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: progressColor(progress),
                ),
              ),
            ],
          ),
        if (r.note.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(top: progress != null ? 2 : 0),
            child: Text(r.note, style: const TextStyle(fontSize: 13)),
          ),
      ],
    );
  }
}