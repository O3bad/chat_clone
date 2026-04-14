import 'package:cloud_firestore/cloud_firestore.dart';

class Message {
  final String id;
  final String text;
  final String senderId;
  final String receiverId;
  final DateTime date;
  final bool isRead;
  final String? reaction;
  final bool isDeleted;

  Message({
    required this.id,
    required this.text,
    required this.senderId,
    required this.receiverId,
    DateTime? date,
    this.isRead = false,
    this.reaction,
    this.isDeleted = false,
  })  : assert(senderId != receiverId, 'Sender and receiver must be different'),
        date = date ?? DateTime.now();

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] as String,
      text: json['text'] as String? ?? '',
      senderId: json['senderId'] as String,
      receiverId: json['receiverId'] as String,
      // Handles both Firestore Timestamp and ISO string
      date: _parseDate(json['date']),
      isRead: json['isRead'] as bool? ?? false,
      reaction: json['reaction'] as String?,
      isDeleted: json['isDeleted'] as bool? ?? false,
    );
  }

  static DateTime _parseDate(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'senderId': senderId,
      'receiverId': receiverId,
      'date': date.toIso8601String(),
      'isRead': isRead,
      'reaction': reaction,
      'isDeleted': isDeleted,
    };
  }

  Message copyWith({
    String? id,
    String? text,
    String? senderId,
    String? receiverId,
    DateTime? date,
    bool? isRead,
    String? reaction,
    bool? isDeleted,
  }) {
    return Message(
      id: id ?? this.id,
      text: text ?? this.text,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      date: date ?? this.date,
      isRead: isRead ?? this.isRead,
      reaction: reaction ?? this.reaction,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  bool isSentBy(String userId) => senderId == userId;

  @override
  String toString() =>
      'Message(id: $id, from: $senderId, to: $receiverId, date: $date)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Message && other.id == id);

  @override
  int get hashCode => id.hashCode;
}
