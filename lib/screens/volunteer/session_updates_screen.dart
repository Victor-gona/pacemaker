import 'package:flutter/material.dart';

import '../../data/services.dart';
import '../../models/app_user.dart';
import '../../models/learner.dart';
import '../../models/tarl_session.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';

/// Attendance grid: learners down the side, one column per session.
/// Columns are added as sessions happen.
class SessionUpdatesScreen extends StatefulWidget {
  const SessionUpdatesScreen({super.key, required this.user});

  final AppUser user;

  @override
  State<SessionUpdatesScreen> createState() => _SessionUpdatesScreenState();
}

class _SessionUpdatesScreenState extends State<SessionUpdatesScreen> {
  static const double _headerH = 56;
  static const double _rowH = 52;
  static const double _nameW = 120;
  static const double _colW = 64;
  static const Color _green = Color(0xFF34C759);

  final ScrollController _hScroll = ScrollController();

  List<Learner> _learners = [];
  List<TarlSession> _sessions = [];
  bool _loading = true;
  bool _saving = false;
  bool _justSaved = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _hScroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        learnerRepository.getLearners(widget.user.id),
        sessionRepository.getSessions(widget.user.id),
      ]);
      if (!mounted) return;
      setState(() {
        _learners = results[0] as List<Learner>;
        _sessions = results[1] as List<TarlSession>;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = "Couldn't load session data.");
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _addSession() {
    setState(() {
      _sessions.add(TarlSession(
        number: _sessions.length + 1,
        date: DateTime.now(),
      ));
      _justSaved = false;
    });
    // Scroll across to the new column.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_hScroll.hasClients) {
        _hScroll.animateTo(
          _hScroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  /// Blank -> present -> absent -> present ...
  void _toggle(TarlSession session, String learnerId) {
    setState(() {
      final current = session.attendance[learnerId];
      session.attendance[learnerId] = current == null ? true : !current;
      _justSaved = false;
    });
  }

  bool _hasNote(Learner learner) =>
      _sessions.any((s) => (s.notes[learner.id] ?? '').isNotEmpty);

  /// The learner's most recent progress rating, if any.
  Progress? _latestProgress(Learner learner) {
    for (final s in _sessions.reversed) {
      final p = s.progress[learner.id];
      if (p != null) return p;
    }
    return null;
  }

  /// Small marker beside a name: a trend arrow once progress has been
  /// rated, otherwise a note icon if there is only a note.
  List<Widget> _indicator(Learner learner) {
    final progress = _latestProgress(learner);
    if (progress != null) {
      return [
        Icon(_progressIcon(progress), size: 18, color: _progressColor(progress)),
      ];
    }
    if (_hasNote(learner)) {
      return const [
        Icon(Icons.sticky_note_2_outlined, size: 16, color: AppColors.red),
      ];
    }
    return const [];
  }

  /// Opens the progress note for this learner, for the latest session.
  Future<void> _openNote(Learner learner) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => _NoteSheet(learner: learner, sessions: _sessions),
    );
    // The note lives on screen until SAVE, so SAVE is needed again.
    if (mounted) setState(() => _justSaved = false);
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await sessionRepository.saveSessions(widget.user.id, _sessions);
      if (!mounted) return;
      setState(() => _justSaved = true);
      Future<void>.delayed(const Duration(milliseconds: 1800), () {
        if (mounted) setState(() => _justSaved = false);
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save. Try again.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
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
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            Row(
              children: [
                const Icon(Icons.edit_note_rounded,
                    size: 40, color: AppColors.red),
                const SizedBox(width: 12),
                Text('Session Updates', style: text.titleLarge),
              ],
            ),
            const SizedBox(height: 20),
            ..._content(text),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(TextTheme text) {
    if (_loading) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 32),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }

    if (_error != null) {
      return [
        Text(_error!, style: text.bodyMedium),
        TextButton(onPressed: _load, child: const Text('Try again')),
      ];
    }

    if (_learners.isEmpty) {
      return [
        Text(
          'No learners yet. Enroll learners first, then come back to '
              'record attendance.',
          style: text.bodyMedium?.copyWith(color: AppColors.muted),
        ),
      ];
    }

    return [
      if (_sessions.isNotEmpty) ...[
        Text(
          'Tap a box to mark present and double tap to mark absent. Tap a name to add a progress note.',
          style: text.bodySmall?.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: 12),
        _table(),
        const SizedBox(height: 16),
      ] else ...[
        Text(
          'No sessions yet. Start Session 1 when your first session begins.',
          style: text.bodyMedium?.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: 16),
      ],
      OutlinedButton.icon(
        onPressed: _addSession,
        icon: const Icon(Icons.add),
        label: Text('Start Session ${_sessions.length + 1}'),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.red,
          side: const BorderSide(color: AppColors.red),
          minimumSize: const Size.fromHeight(44),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
      ),
      if (_sessions.isNotEmpty) ...[
        const SizedBox(height: 20),
        _saveButton(),
      ],
    ];
  }

  Widget _table() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Names stay in place while the sessions scroll sideways.
        SizedBox(
          width: _nameW,
          child: Column(
            children: [
              _headerCell(
                width: _nameW,
                child: const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Name',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              for (final learner in _learners)
                _bodyCell(
                  width: _nameW,
                  alignment: Alignment.centerLeft,
                  onTap: () => _openNote(learner),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          learner.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                      ..._indicator(learner),
                    ],
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            controller: _hScroll,
            scrollDirection: Axis.horizontal,
            child: Column(
              children: [
                Row(
                  children: [
                    for (final s in _sessions)
                      _headerCell(
                        width: _colW,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Sess ${s.number}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              formatShortDate(s.date),
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                for (final learner in _learners)
                  Row(
                    children: [
                      for (final s in _sessions)
                        _bodyCell(
                          width: _colW,
                          alignment: Alignment.center,
                          onTap: () => _toggle(s, learner.id),
                          child: _mark(s.attendance[learner.id]),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _headerCell({required double width, required Widget child}) {
    return Container(
      width: width,
      height: _headerH,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.ink, width: 1.5)),
      ),
      child: child,
    );
  }

  Widget _bodyCell({
    required double width,
    required Alignment alignment,
    required Widget child,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: width,
        height: _rowH,
        alignment: alignment,
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.field)),
        ),
        child: child,
      ),
    );
  }

  Widget _mark(bool? present) {
    if (present == null) {
      return Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.field, width: 1.5),
          borderRadius: BorderRadius.circular(4),
        ),
      );
    }
    return present
        ? const Icon(Icons.check_rounded, color: _green, size: 30)
        : const Icon(Icons.close_rounded, color: AppColors.red, size: 28);
  }

  Widget _saveButton() {
    return FilledButton(
      onPressed: _saving ? null : _save,
      style: _justSaved
          ? FilledButton.styleFrom(
        backgroundColor: _green,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
        textStyle:
        const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      )
          : null,
      child: _saving
          ? const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: Colors.white,
        ),
      )
          : _justSaved
          ? const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_rounded),
          SizedBox(width: 8),
          Text('SAVED'),
        ],
      )
          : const Text('SAVE'),
    );
  }
}


// Colours and icons for each progress rating.
Color _progressColor(Progress p) => switch (p) {
  Progress.improving => const Color(0xFF34C759),
  Progress.noChange => AppColors.yellow,
  Progress.notImproving => AppColors.red,
};

Color _onProgressColor(Progress p) => switch (p) {
  Progress.improving => Colors.white,
  Progress.noChange => AppColors.ink,
  Progress.notImproving => Colors.white,
};

IconData _progressIcon(Progress p) => switch (p) {
  Progress.improving => Icons.trending_up_rounded,
  Progress.noChange => Icons.trending_flat_rounded,
  Progress.notImproving => Icons.trending_down_rounded,
};

/// Bottom sheet for a learner's progress on the latest session:
/// a quick rating plus a short note. Both are committed when the sheet
/// closes, however it is closed.
class _NoteSheet extends StatefulWidget {
  const _NoteSheet({required this.learner, required this.sessions});

  final Learner learner;
  final List<TarlSession> sessions;

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  late final TarlSession _current = widget.sessions.last;
  late Progress? _progress = _current.progress[widget.learner.id];
  late final TextEditingController _controller = TextEditingController(
    text: _current.notes[widget.learner.id] ?? '',
  );

  /// The most recent earlier rating or note, so today's can be compared.
  String? get _previous {
    final id = widget.learner.id;
    for (var i = widget.sessions.length - 2; i >= 0; i--) {
      final session = widget.sessions[i];
      final progress = session.progress[id];
      final note = session.notes[id] ?? '';
      if (progress != null || note.isNotEmpty) {
        final parts = [if (progress != null) progress.label, if (note.isNotEmpty) note];
        return 'Sess ${session.number}: ${parts.join(' · ')}';
      }
    }
    return null;
  }

  void _commit() {
    final id = widget.learner.id;

    final progress = _progress;
    if (progress == null) {
      _current.progress.remove(id);
    } else {
      _current.progress[id] = progress;
    }

    final note = _controller.text.trim();
    if (note.isEmpty) {
      _current.notes.remove(id);
    } else {
      _current.notes[id] = note;
    }
  }

  @override
  void dispose() {
    _commit();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final previous = _previous;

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
          Text(widget.learner.name, style: text.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Sess ${_current.number} · ${formatShortDate(_current.date)}',
            style: text.bodySmall?.copyWith(color: AppColors.muted),
          ),
          if (previous != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.field,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text('Last time: $previous', style: text.bodySmall),
            ),
          ],
          const SizedBox(height: 16),
          const Text(
            'How is the learner doing?',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in Progress.values)
                ChoiceChip(
                  label: Text(p.label),
                  avatar: Icon(
                    _progressIcon(p),
                    size: 18,
                    color: _progress == p ? _onProgressColor(p) : AppColors.ink,
                  ),
                  selected: _progress == p,
                  showCheckmark: false,
                  selectedColor: _progressColor(p),
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: _progress == p ? _onProgressColor(p) : AppColors.ink,
                  ),
                  // Tap again to clear the rating.
                  onSelected: (selected) =>
                      setState(() => _progress = selected ? p : null),
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            maxLines: 3,
            maxLength: 200,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'Add a short note. E.g. read 8 words today, '
                  'up from 5 last session.',
            ),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('DONE'),
          ),
        ],
      ),
    );
  }
}