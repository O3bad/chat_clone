import 'message.dart';

class Conversation {
  final String id;
  final String participantAId;
  final String participantBId;
  final List<Message> messages;
  final DateTime lastActivityAt;

  Conversation({
    required this.id,
    required this.participantAId,
    required this.participantBId,
    List<Message>? messages,
    DateTime? lastActivityAt,
  })  : assert(participantAId != participantBId,
            'A conversation requires two different users'),
        messages = messages ?? [],
        lastActivityAt = lastActivityAt ?? DateTime.now();

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['id'] as String,
      participantAId: json['participantAId'] as String,
      participantBId: json['participantBId'] as String,
      messages: (json['messages'] as List<dynamic>?)
              ?.map((m) => Message.fromJson(m as Map<String, dynamic>))
              .toList() ??
          [],
      lastActivityAt: json['lastActivityAt'] != null
          ? DateTime.parse(json['lastActivityAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'participantAId': participantAId,
      'participantBId': participantBId,
      'messages': messages.map((m) => m.toJson()).toList(),
      'lastActivityAt': lastActivityAt.toIso8601String(),
    };
  }

  /// Returns the other participant's ID given [userId]
  String otherParticipantId(String userId) {
    return userId == participantAId ? participantBId : participantAId;
  }

  /// Whether [userId] is a participant in this conversation
  bool hasParticipant(String userId) =>
      userId == participantAId || userId == participantBId;

  /// Most recent message, or null if no messages yet
  Message? get lastMessage => messages.isNotEmpty ? messages.last : null;

  /// Count of unread messages for [userId]
  int unreadCount(String userId) =>
      messages.where((m) => m.receiverId == userId && !m.isRead).length;

  /// Returns a new Conversation with the given message appended
  Conversation addMessage(Message message) {
    assert(
      hasParticipant(message.senderId),
      'Message sender is not a participant in this conversation',
    );
    return copyWith(
      messages: [...messages, message],
      lastActivityAt: message.date,
    );
  }

  Conversation copyWith({
    String? id,
    String? participantAId,
    String? participantBId,
    List<Message>? messages,
    DateTime? lastActivityAt,
  }) {
    return Conversation(
      id: id ?? this.id,
      participantAId: participantAId ?? this.participantAId,
      participantBId: participantBId ?? this.participantBId,
      messages: messages ?? this.messages,
      lastActivityAt: lastActivityAt ?? this.lastActivityAt,
    );
  }

  @override
  String toString() =>
      'Conversation(id: $id, participants: [$participantAId, $participantBId], messages: ${messages.length})';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Conversation && other.id == id);

  @override
  int get hashCode => id.hashCode;
}
