class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
  });

  final int id;
  final String text;

  /// True for the volunteer's messages, false for the assistant's.
  final bool isUser;
}