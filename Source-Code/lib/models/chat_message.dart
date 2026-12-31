import 'user_role.dart';

/// Represents a single message in a volunteer-NGO conversation.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderName,
    required this.senderRole,
    required this.text,
    required this.timestampLabel,
    required this.isFromCurrentUser,
  });

  final String id;
  final String senderName;
  final UserRole senderRole;
  final String text;
  final String timestampLabel;
  final bool isFromCurrentUser;
}

/// Represents a conversation thread between a volunteer and an authorized NGO organizer.
class ChatThread {
  const ChatThread({
    required this.id,
    required this.organizerName,
    required this.organization,
    required this.opportunityTitle,
    required this.isAuthorizedNgo,
    required this.messages,
  });

  final String id;
  final String organizerName;
  final String organization;
  final String opportunityTitle;
  final bool isAuthorizedNgo;
  final List<ChatMessage> messages;

  ChatThread copyWith({List<ChatMessage>? messages}) {
    return ChatThread(
      id: id,
      organizerName: organizerName,
      organization: organization,
      opportunityTitle: opportunityTitle,
      isAuthorizedNgo: isAuthorizedNgo,
      messages: messages ?? this.messages,
    );
  }
}
