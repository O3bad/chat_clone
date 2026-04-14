import 'package:cloud_firestore/cloud_firestore.dart';

class User {
  final String id;
  final String email;
  final String username;
  final DateTime createdAt;
  final bool isOnline;
  final DateTime? lastSeen;
  final String? typingWith;

  User({
    required this.id,
    required this.email,
    String? username,
    DateTime? createdAt,
    this.isOnline = false,
    this.lastSeen,
    this.typingWith,
  })  : username = username ?? email.split('@').first,
        createdAt = createdAt ?? DateTime.now();

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      email: json['email'] as String,
      username: json['username'] as String?,
      // Handle both Timestamp and ISO string for createdAt
      createdAt: _parseDate(json['createdAt']),
      isOnline: json['isOnline'] as bool? ?? false,
      // Handle both Timestamp and ISO string for lastSeen
      lastSeen: json['lastSeen'] != null ? _parseDate(json['lastSeen']) : null,
      typingWith: json['typingWith'] as String?,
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
      'email': email,
      'username': username,
      'createdAt': createdAt.toIso8601String(),
      'isOnline': isOnline,
      'lastSeen': lastSeen?.toIso8601String(),
      'typingWith': typingWith,
    };
  }

  User copyWith({
    String? id,
    String? email,
    String? username,
    DateTime? createdAt,
    bool? isOnline,
    DateTime? lastSeen,
    bool clearTypingWith = false,
    String? typingWith,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      username: username ?? this.username,
      createdAt: createdAt ?? this.createdAt,
      isOnline: isOnline ?? this.isOnline,
      lastSeen: lastSeen ?? this.lastSeen,
      typingWith: clearTypingWith ? null : (typingWith ?? this.typingWith),
    );
  }

  @override
  String toString() =>
      'User(id: $id, email: $email, username: $username, online: $isOnline)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is User && other.id == id);

  @override
  int get hashCode => id.hashCode;

  String get initials {
    if (username.isEmpty) return '?';
    final parts = username.trim().split(RegExp(r'\s+'));
    if (parts.length > 1) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }
}
