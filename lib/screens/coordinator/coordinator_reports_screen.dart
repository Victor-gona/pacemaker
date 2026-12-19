
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../data/services.dart';
import '../../models/volunteer.dart';
import '../../models/tarl_session.dart';

class CoordinatorReportsScreen extends StatefulWidget {
  const CoordinatorReportsScreen({super.key});

  @override
  State<CoordinatorReportsScreen> createState() =>
      _CoordinatorReportsScreenState();
}

class _CoordinatorReportsScreenState
    extends State<CoordinatorReportsScreen> {
  late Future<List<_VolunteerReport>> _reportsFuture;

  @override
  void initState() {
    super.initState();
    _reportsFuture = _loadReports();
  }

  Future<List<_VolunteerReport>> _loadReports() async {
    final volunteers = await volunteerRepository.getVolunteers();

    final reports = await Future.wait(
      volunteers.map((volunteer) async {
        final sessionsFuture =
        sessionRepository.getSessions(volunteer.id);

        final attendanceFuture = FirebaseFirestore.instance
            .collection('users')
            .doc(volunteer.id)
            .collection('attendance')
            .get();

        final sessions = await sessionsFuture;
        final attendanceSnapshot = await attendanceFuture;

        // Calculate completed attendance hours.
        double totalHours = 0;

        for (final doc in attendanceSnapshot.docs) {
          final data = doc.data();

          final checkIn = data['checkIn'];
          final checkOut = data['checkOut'];

          if (checkIn is Timestamp && checkOut is Timestamp) {
            final start = checkIn.toDate();
            final end = checkOut.toDate();

            if (end.isAfter(start)) {
              totalHours +=
                  end.difference(start).inSeconds / 3600;
            }
          }
        }

        // Calculate learner attendance.
        int present = 0;
        int attendanceMarks = 0;

        // Store each learner's latest recorded progress.
        final latestProgress = <String, Progress>{};

        final orderedSessions = [...sessions]
          ..sort((a, b) => a.date.compareTo(b.date));

        for (final session in orderedSessions) {
          for (final entry in session.attendance.entries) {
            attendanceMarks++;

            if (entry.value) {
              present++;
            }
          }

          for (final entry in session.progress.entries) {
            latestProgress[entry.key] = entry.value;
          }
        }

        final improving = latestProgress.values
            .where((progress) =>
        progress == Progress.improving)
            .length;

        return _VolunteerReport(
          volunteer: volunteer,
          hours: totalHours,
          sessions: sessions.length,
          present: present,
          attendanceMarks: attendanceMarks,
          improving: improving,
          learnersWithProgress: latestProgress.length,
        );
      }),
    );

    reports.sort(
          (a, b) => a.volunteer.name
          .toLowerCase()
          .compareTo(b.volunteer.name.toLowerCase()),
    );

    return reports;
  }

  String _percentage(int numerator, int denominator) {
    if (denominator == 0) return 'N/A';

    return '${(numerator / denominator * 100).toStringAsFixed(1)}%';
  }

  Widget _statCard(String title, String value, IconData icon) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Icon(icon, size: 25),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _volunteerCard(_VolunteerReport report) {
    final volunteer = report.volunteer;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              volunteer.name,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              volunteer.schoolName,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 13,
              ),
            ),
            const Divider(height: 24),
            Row(
              children: [
                _statCard(
                  'Teaching hours',
                  report.hours.toStringAsFixed(1),
                  Icons.access_time,
                ),
                _statCard(
                  'Sessions',
                  '${report.sessions}',
                  Icons.menu_book,
                ),
              ],
            ),
            Row(
              children: [
                _statCard(
                  'Attendance',
                  _percentage(
                    report.present,
                    report.attendanceMarks,
                  ),
                  Icons.fact_check,
                ),
                _statCard(
                  'Learners improving',
                  _percentage(
                    report.improving,
                    report.learnersWithProgress,
                  ),
                  Icons.trending_up,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${report.improving} of '
                  '${report.learnersWithProgress} learners '
                  'currently recorded as improving',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _schoolCard(
      String schoolName,
      List<_VolunteerReport> reports,
      ) {
    final hours = reports.fold<double>(
      0,
          (sum, report) => sum + report.hours,
    );

    final sessions = reports.fold<int>(
      0,
          (sum, report) => sum + report.sessions,
    );

    final present = reports.fold<int>(
      0,
          (sum, report) => sum + report.present,
    );

    final attendanceMarks = reports.fold<int>(
      0,
          (sum, report) => sum + report.attendanceMarks,
    );

    final improving = reports.fold<int>(
      0,
          (sum, report) => sum + report.improving,
    );

    final learners = reports.fold<int>(
      0,
          (sum, report) => sum + report.learnersWithProgress,
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              schoolName,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
            const SizedBox(height: 12),
            Text('Volunteers: ${reports.length}'),
            Text('Teaching hours: ${hours.toStringAsFixed(1)}'),
            Text('Sessions held: $sessions'),
            Text(
              'Attendance rate: '
                  '${_percentage(present, attendanceMarks)}',
            ),
            Text(
              'Learners improving: '
                  '${_percentage(improving, learners)}',
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _refresh() async {
    setState(() {
      _reportsFuture = _loadReports();
    });

    await _reportsFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Coordinator Reports'),
        actions: [
          IconButton(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh reports',
          ),
        ],
      ),
      body: FutureBuilder<List<_VolunteerReport>>(
        future: _reportsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 45,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Could not load reports.',
                      style: TextStyle(fontSize: 17),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _refresh,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final reports = snapshot.data ?? [];

          if (reports.isEmpty) {
            return const Center(
              child: Text(
                'No volunteer reports available yet.',
              ),
            );
          }

          final grouped = <String, List<_VolunteerReport>>{};

          for (final report in reports) {
            final school = report.volunteer.schoolName.trim();

            final schoolName =
            school.isEmpty ? 'Unassigned' : school;

            grouped.putIfAbsent(schoolName, () => []);
            grouped[schoolName]!.add(report);
          }

          final schoolNames = grouped.keys.toList()..sort();

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Volunteer Performance',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                ...reports.map(_volunteerCard),

                const SizedBox(height: 24),

                const Text(
                  'School Summaries',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                ...schoolNames.map(
                      (school) => _schoolCard(
                    school,
                    grouped[school]!,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _VolunteerReport {
  const _VolunteerReport({
    required this.volunteer,
    required this.hours,
    required this.sessions,
    required this.present,
    required this.attendanceMarks,
    required this.improving,
    required this.learnersWithProgress,
  });

  final Volunteer volunteer;
  final double hours;
  final int sessions;
  final int present;
  final int attendanceMarks;
  final int improving;
  final int learnersWithProgress;
}
