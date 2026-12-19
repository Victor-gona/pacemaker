import 'package:flutter/material.dart';

import '../../controllers/assistant_controller.dart';
import '../../data/services.dart';
import '../../models/app_user.dart';
import '../../models/attendance_record.dart';
import '../../theme/app_theme.dart';
import '../../widgets/attendance_card.dart';
import '../../widgets/fade_route.dart';
import '../role_select_screen.dart';
import 'assistant_screen.dart';

class VolunteerHomeScreen extends StatefulWidget {
  const VolunteerHomeScreen({
    super.key,
    required this.user,
    required this.assistant,
  });

  final AppUser user;
  final AssistantController assistant;

  @override
  State<VolunteerHomeScreen> createState() => _VolunteerHomeScreenState();
}

class _VolunteerHomeScreenState extends State<VolunteerHomeScreen> {
  AttendanceRecord? _record;
  bool _loading = true;
  bool _busy = false;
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
      final record = await attendanceRepository.getToday(widget.user.id);
      if (!mounted) return;
      setState(() => _record = record);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = "Couldn't load today's attendance.");
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Runs a check-in or check-out, blocking double taps while it saves.
  Future<void> _run(Future<AttendanceRecord> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final record = await action();
      if (!mounted) return;
      setState(() => _record = record);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Something went wrong. Try again.')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _backToRole() async {
    await authRepository.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      fadeRoute(const RoleSelectScreen()),
          (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.ink,
        elevation: 3,
        shape: const CircleBorder(),
        onPressed: () => Navigator.of(context).push(
          fadeRoute(AssistantScreen(controller: widget.assistant)),
        ),
        child: const Icon(Icons.smart_toy_outlined, size: 30),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 96),
          children: [
            Text(
              'WELCOME ${widget.user.name.toUpperCase()},',
              style: text.titleMedium,
            ),
            Text(
              'Have a great day teaching',
              style: text.bodyMedium?.copyWith(color: AppColors.muted),
            ),
            const SizedBox(height: 28),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              Column(
                children: [
                  Text(_error!, style: text.bodyMedium),
                  TextButton(onPressed: _load, child: const Text('Try again')),
                ],
              )
            else
              AttendanceCard(
                record: _record!,
                busy: _busy,
                onCheckIn: () =>
                    _run(() => attendanceRepository.checkIn(widget.user.id)),
                onCheckOut: () =>
                    _run(() => attendanceRepository.checkOut(widget.user.id)),
              ),
            const SizedBox(height: 28),
            Center(
              child: TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.field,
                  foregroundColor: AppColors.ink,
                  shape: const StadiumBorder(),
                  padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
                  textStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onPressed: _backToRole,
                child: const Text('Back To Role'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}