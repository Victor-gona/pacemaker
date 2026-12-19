import 'package:flutter/material.dart';

import '../../controllers/assistant_controller.dart';
import '../../models/chat_message.dart';
import '../../theme/app_theme.dart';
import 'classroom_plan_sheet.dart';

/// Chat with the AI teaching assistant.
class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key, required this.controller});

  final AssistantController controller;

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  int _shownCount = 0;

  @override
  void initState() {
    super.initState();
    widget.controller.open();
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  void _send() {
    final text = _input.text;
    if (text.trim().isEmpty || widget.controller.busy) return;
    _input.clear();
    widget.controller.send(text);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 0,
        title: const Row(
          children: [
            Icon(Icons.smart_toy_outlined, color: AppColors.red),
            SizedBox(width: 8),
            Text(
              'Teaching Assistant',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListenableBuilder(
                listenable: c,
                builder: (context, _) {
                  final messages = c.messages;
                  final count = messages.length + (c.busy ? 1 : 0);
                  if (count != _shownCount) {
                    _shownCount = count;
                    _scrollToEnd();
                  }
                  return ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    itemCount: count,
                    itemBuilder: (_, i) => i < messages.length
                        ? _Bubble(message: messages[i])
                        : const _TypingBubble(),
                  );
                },
              ),
            ),
            ListenableBuilder(
              listenable: c,
              builder: (context, _) => _QuickActions(controller: c),
            ),
            _InputBar(
              controller: _input,
              onSend: _send,
              listenable: c,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.controller});

  final AssistantController controller;

  /// Asks for grade, learning area and topics, then makes the plan.
  Future<void> _askClassroomPlan(BuildContext context) async {
    final request = await showClassroomPlanSheet(context);
    if (request != null) controller.makeClassroomPlan(request);
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final actions = <(String, IconData, VoidCallback)>[
      ('Classroom plan', Icons.school_outlined, () => _askClassroomPlan(context)),
      ("Today's lesson", Icons.today_outlined, c.todaysLesson),
      ('My classroom plans', Icons.list_alt_outlined, c.showClassroomPlans),
      ('TaRL plan', Icons.menu_book_outlined, c.showTarlPlan),
      ('New TaRL plan', Icons.autorenew_rounded, c.newTarlPlan),
      (
      'Teaching ideas',
      Icons.lightbulb_outline,
          () => c.send('Give me some teaching ideas for my learners today.'),
      ),
      (
      'Classroom games',
      Icons.sports_esports_outlined,
          () => c.send("Suggest fun classroom games for today's lesson."),
      ),
      (
      'Quiz',
      Icons.quiz_outlined,
          () => c.send("Make a short quiz for today's lesson."),
      ),
      (
      'Teaching advice',
      Icons.help_outline,
          () => c.send('I need some teaching advice.'),
      ),
    ];

    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        itemCount: actions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final (label, icon, onTap) = actions[i];
          return ActionChip(
            avatar: Icon(icon, size: 18, color: AppColors.red),
            label: Text(label),
            backgroundColor: Colors.white,
            side: const BorderSide(color: AppColors.red),
            labelStyle: const TextStyle(
              color: AppColors.ink,
              fontWeight: FontWeight.w600,
            ),
            onPressed: c.busy ? null : onTap,
          );
        },
      ),
    );
  }
}

class _InputBar extends StatelessWidget {
  const _InputBar({
    required this.controller,
    required this.onSend,
    required this.listenable,
  });

  final TextEditingController controller;
  final VoidCallback onSend;
  final AssistantController listenable;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 8, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              minLines: 1,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'What would you like to know?',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide:
                  const BorderSide(color: AppColors.red, width: 1.5),
                ),
                contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 4),
          ListenableBuilder(
            listenable: listenable,
            builder: (context, _) => IconButton.filled(
              style: IconButton.styleFrom(
                backgroundColor: AppColors.red,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.send_rounded),
              onPressed: listenable.busy ? null : onSend,
            ),
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar();

  @override
  Widget build(BuildContext context) {
    return const CircleAvatar(
      radius: 14,
      backgroundColor: AppColors.yellow,
      child: Icon(Icons.smart_toy_outlined, size: 18, color: AppColors.ink),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final maxWidth = MediaQuery.of(context).size.width * 0.8;

    final bubble = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isUser ? AppColors.red : AppColors.field,
          borderRadius: BorderRadius.circular(16),
        ),
        child: isUser
            ? Text(
          message.text,
          style: const TextStyle(color: Colors.white, fontSize: 15),
        )
            : SelectableText(
          message.text,
          style: const TextStyle(color: AppColors.ink, fontSize: 15),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
        isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[const _Avatar(), const SizedBox(width: 8)],
          Flexible(child: bubble),
        ],
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          _Avatar(),
          SizedBox(width: 8),
          Text(
            'Thinking…',
            style: TextStyle(
              color: AppColors.muted,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}