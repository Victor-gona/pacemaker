import 'package:flutter/material.dart';

import '../../data/services.dart';
import '../../models/announcement.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';

/// Write an announcement, choose who gets it, then send it now or
/// schedule it for later.
class NewAnnouncementScreen extends StatefulWidget {
  const NewAnnouncementScreen({super.key});

  @override
  State<NewAnnouncementScreen> createState() => _NewAnnouncementScreenState();
}

class _NewAnnouncementScreenState extends State<NewAnnouncementScreen> {
  final _message = TextEditingController();
  Audience? _audience;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  /// Checks the form. Returns the trimmed message, or null (and shows why).
  String? _validated() {
    final message = _message.text.trim();
    if (message.isEmpty) {
      setState(() => _error = 'Write your announcement first.');
      return null;
    }
    if (_audience == null) {
      setState(() => _error = 'Choose who should receive it.');
      return null;
    }
    setState(() => _error = null);
    return message;
  }

  Future<void> _sendNow() async {
    final message = _validated();
    if (message == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Send now?'),
        content: Text('This will go to ${_audience!.label} straight away.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('SEND'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    await _submit(message, sendAt: null);
  }

  Future<void> _schedule() async {
    final message = _validated();
    if (message == null) return;

    final when = await _pickWhen();
    if (when == null || !mounted) return;
    if (!when.isAfter(DateTime.now())) {
      setState(() => _error = 'Pick a time in the future.');
      return;
    }
    await _submit(message, sendAt: when);
  }

  Future<DateTime?> _pickWhen() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return null;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now.add(const Duration(hours: 1))),
    );
    if (time == null) return null;

    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  Future<void> _submit(String message, {required DateTime? sendAt}) async {
    final audience = _audience!;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await announcementRepository.createAnnouncement(
        message: message,
        audience: audience,
        sendAt: sendAt,
      );
      if (!mounted) return;

      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            sendAt == null
                ? 'Announcement sent to ${audience.label}.'
                : 'Scheduled for ${formatShortDate(sendAt)}, '
                '${formatTime(sendAt)}.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = "Couldn't send the announcement. Try again.");
    } finally {
      if (mounted) setState(() => _busy = false);
    }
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
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.campaign_rounded,
                      size: 56, color: AppColors.red),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text('Make Your Voice Heard', style: text.titleLarge),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _message,
                minLines: 5,
                maxLines: 8,
                maxLength: 500,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
                decoration: const InputDecoration(
                  labelText: 'YOUR ANNOUNCEMENT',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Who do you want to receive the announcement?',
                style: text.titleMedium?.copyWith(fontSize: 16),
              ),
              const SizedBox(height: 10),
              for (final audience in Audience.values)
                _AudienceOption(
                  label: audience.label,
                  selected: _audience == audience,
                  onTap: () => setState(() {
                    _audience = audience;
                    _error = null;
                  }),
                ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: text.bodyMedium?.copyWith(color: AppColors.red),
                ),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _busy ? null : _sendNow,
                child: _busy
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Text('SEND NOW'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _busy ? null : _schedule,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.red,
                  side: const BorderSide(color: AppColors.red, width: 1.5),
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Text('SCHEDULE FOR LATER'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One of the "Cohort 1 / Cohort 2 / Everyone" choices.
class _AudienceOption extends StatelessWidget {
  const _AudienceOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.field,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: selected ? AppColors.red : Colors.transparent,
            width: 2,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: selected ? AppColors.red : AppColors.muted,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}