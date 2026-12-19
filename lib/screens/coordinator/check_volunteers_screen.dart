import 'package:flutter/material.dart';

import '../../data/services.dart';
import '../../models/day_attendance.dart';
import '../../models/volunteer.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/fade_route.dart';
import 'hours_breakdown_screen.dart';

/// Every volunteer, with a summary on top, a search box and a cohort filter.
/// Tap a volunteer to open their details.
class CheckVolunteersScreen extends StatefulWidget {
  const CheckVolunteersScreen({super.key});

  @override
  State<CheckVolunteersScreen> createState() => _CheckVolunteersScreenState();
}

class _CheckVolunteersScreenState extends State<CheckVolunteersScreen> {
  final _search = TextEditingController();

  List<Volunteer> _all = [];
  bool _loading = true;
  String? _error;
  int? _cohort;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final volunteers = await volunteerRepository.getVolunteers();
      if (!mounted) return;
      setState(() => _all = volunteers);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = "Couldn't load volunteers.");
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<Volunteer> get _visible {
    final query = _search.text.trim().toLowerCase();
    return [
      for (final v in _all)
        if ((_cohort == null || v.cohort == _cohort) &&
            (query.isEmpty || v.name.toLowerCase().contains(query)))
          v,
    ];
  }

  String _summary() {
    if (_all.isEmpty) return 'No volunteers have been registered yet.';

    final cohorts = _all.map((v) => v.cohort).toSet().toList()..sort();
    final schools = _all.map((v) => v.schoolName).toSet().length;
    final count = _all.length;

    final cohortText = cohorts.length >= 2
        ? ' both in Cohort ${cohorts.join(' and ')}'
        : ' in Cohort ${cohorts.first}';

    return 'We have a total of $count volunteer${count == 1 ? '' : 's'}'
        '$cohortText distributed over $schools school${schools == 1 ? '' : 's'}';
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null) ...[
              Text(_error!, style: text.bodyMedium),
              TextButton(onPressed: _load, child: const Text('Try again')),
            ] else ...[
              _summaryCard(),
              const SizedBox(height: 20),
              TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: 'find volunteer',
                  suffixIcon: Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: SizedBox(width: 180, child: _cohortFilter()),
              ),
              const SizedBox(height: 12),
              ..._list(text),
            ],
          ],
        ),
      ),
    );
  }

  Widget _summaryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.red,
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Text(
        _summary(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          height: 1.25,
        ),
      ),
    );
  }

  Widget _cohortFilter() {
    final cohorts = _all.map((v) => v.cohort).toSet().toList()..sort();
    return DropdownButtonFormField<int?>(
      value: _cohort,
      isExpanded: true,
      decoration: const InputDecoration(isDense: true),
      items: [
        const DropdownMenuItem<int?>(value: null, child: Text('All cohorts')),
        for (final c in cohorts)
          DropdownMenuItem<int?>(value: c, child: Text('Cohort $c')),
      ],
      onChanged: (c) => setState(() => _cohort = c),
    );
  }

  List<Widget> _list(TextTheme text) {
    final visible = _visible;
    if (visible.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Text(
            'No volunteers match your search.',
            style: text.bodyMedium?.copyWith(color: AppColors.muted),
          ),
        ),
      ];
    }
    return [
      for (final v in visible) _VolunteerTile(key: ValueKey(v.id), volunteer: v),
    ];
  }
}

/// One volunteer in the list. Opens to show their details, and loads their
/// hours for this week each time it opens.
class _VolunteerTile extends StatefulWidget {
  const _VolunteerTile({super.key, required this.volunteer});

  final Volunteer volunteer;

  @override
  State<_VolunteerTile> createState() => _VolunteerTileState();
}

class _VolunteerTileState extends State<_VolunteerTile> {
  List<DayAttendance>? _week;
  bool _failed = false;

  Future<void> _loadHours() async {
    setState(() => _failed = false);
    try {
      final week = await volunteerRepository.getWeekHours(
        widget.volunteer.id,
        mondayOf(DateTime.now()),
      );
      if (!mounted) return;
      setState(() => _week = week);
    } catch (_) {
      if (!mounted) return;
      setState(() => _failed = true);
    }
  }

  String get _hoursText {
    final week = _week;
    if (week != null) return formatTotalHours(totalWorked(week)).toUpperCase();
    return _failed ? "Couldn't load" : 'Loading...';
  }

  String _orNotAdded(String value) =>
      value.trim().isEmpty ? 'Not added yet' : value;

  @override
  Widget build(BuildContext context) {
    final v = widget.volunteer;
    final initial = v.name.isEmpty ? '?' : v.name[0].toUpperCase();
    const bold = TextStyle(fontWeight: FontWeight.w700);

    return ExpansionTile(
      shape: const Border(),
      collapsedShape: const Border(),
      tilePadding: const EdgeInsets.symmetric(horizontal: 4),
      childrenPadding: const EdgeInsets.only(bottom: 12),
      onExpansionChanged: (open) {
        if (open) _loadHours();
      },
      leading: CircleAvatar(
        radius: 15,
        backgroundColor: AppColors.yellow,
        child: Text(
          initial,
          style: const TextStyle(
            color: AppColors.red,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      title: Text(v.name, style: const TextStyle(fontSize: 16)),
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.field,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Cohort ${v.cohort}', style: bold),
              const SizedBox(height: 2),
              Text(v.schoolName),
              const SizedBox(height: 2),
              Text(_orNotAdded(v.phone)),
              const SizedBox(height: 10),
              Text.rich(TextSpan(children: [
                const TextSpan(text: 'Classes supported: ', style: bold),
                TextSpan(text: _orNotAdded(v.classes)),
              ])),
              const SizedBox(height: 4),
              Text.rich(TextSpan(children: [
                const TextSpan(text: 'Subjects supported: ', style: bold),
                TextSpan(text: _orNotAdded(v.subjects)),
              ])),
              const SizedBox(height: 10),
              const Text('Hours done this week:', style: bold),
              Row(
                children: [
                  Text(
                    _hoursText,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.red,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                      fadeRoute(HoursBreakdownScreen(volunteer: v)),
                    ),
                    child: const Text('View Breakdown'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}