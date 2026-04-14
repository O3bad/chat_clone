import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';

class MessageService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _messagesRef =>
      _db.collection('messages');

  // ── Conversation ID ───────────────────────────────────────────────────────

  static String conversationId(String uidA, String uidB) {
    final ids = [uidA, uidB]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  // ── Get Messages (real-time) ──────────────────────────────────────────────

  Stream<List<Message>> getMessages({
    required String currentUserId,
    required String otherUserId,
  }) {
    final convId = conversationId(currentUserId, otherUserId);

    return _messagesRef
        .where('conversationId', isEqualTo: convId)
        .snapshots()
        .map((snapshot) {
      final messages = snapshot.docs
          .map((doc) => Message.fromJson({...doc.data(), 'id': doc.id}))
          .toList();
      // Sort client-side — avoids composite index requirement
      messages.sort((a, b) => a.date.compareTo(b.date));
      return messages;
    });
  }

  // ── Last Message for a conversation (used in HomeScreen tile) ─────────────

  /// Queries by conversationId only — works with both old docs (no participants
  /// field) and new docs.
  Stream<Message?> getLastMessage({
    required String userAId,
    required String userBId,
  }) {
    final convId = conversationId(userAId, userBId);

    return _messagesRef
        .where('conversationId', isEqualTo: convId)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) return null;
      final messages = snapshot.docs
          .map((doc) => Message.fromJson({...doc.data(), 'id': doc.id}))
          .toList();
      messages.sort((a, b) => b.date.compareTo(a.date)); // newest first
      return messages.first;
    });
  }

  // ── Unread count (used in HomeScreen badge) ───────────────────────────────

  /// Uses conversationId + receiverId + isRead — all fields that exist in the
  /// original schema. No composite index needed (client-side filter on isRead).
  Stream<int> getUnreadCount({
    required String currentUserId,
    required String otherUserId,
  }) {
    final convId = conversationId(currentUserId, otherUserId);

    return _messagesRef
        .where('conversationId', isEqualTo: convId)
        .where('receiverId', isEqualTo: currentUserId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .where((doc) => doc.data()['isRead'] == false)
            .length);
  }

  // ── Send Message ──────────────────────────────────────────────────────────

  Future<Message> sendMessage({
    required String text,
    required String senderId,
    required String receiverId,
  }) async {
    final docRef = _messagesRef.doc();
    final convId = conversationId(senderId, receiverId);

    final message = Message(
      id: docRef.id,
      text: text.trim(),
      senderId: senderId,
      receiverId: receiverId,
      date: DateTime.now(),
      isRead: false,
    );

    // Store date as ISO string for consistency.
    // 'participants' array is NOT added — not needed with conversationId queries
    // and avoids breaking existing queries on old documents.
    await docRef.set({
      ...message.toJson(),
      'conversationId': convId,
    });

    return message;
  }

  // ── Mark as read ──────────────────────────────────────────────────────────

  Future<void> markAsRead(String messageId) async {
    await _messagesRef.doc(messageId).update({'isRead': true});
  }

  Future<void> markAllAsRead({
    required String senderId,
    required String receiverId,
  }) async {
    final convId = conversationId(senderId, receiverId);

    final unread = await _messagesRef
        .where('conversationId', isEqualTo: convId)
        .where('receiverId', isEqualTo: receiverId)
        .where('isRead', isEqualTo: false)
        .get();

    if (unread.docs.isEmpty) return;

    final batch = _db.batch();
    for (final doc in unread.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }

  // ── Reactions ─────────────────────────────────────────────────────────────

  Future<void> reactToMessage({
    required String messageId,
    required String? reaction, // null = remove reaction
  }) async {
    await _messagesRef.doc(messageId).update({'reaction': reaction});
  }

  // ── Delete (soft) ─────────────────────────────────────────────────────────

  Future<void> deleteMessage(String messageId) async {
    await _messagesRef.doc(messageId).update({
      'isDeleted': true,
    });
  }
}
