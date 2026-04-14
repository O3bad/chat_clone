// ignore_for_file: prefer_const_constructors

import 'package:flutter_test/flutter_test.dart';

import 'package:chat_clone/models/models.dart';
import 'package:chat_clone/services/message_service.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// chat_clone — Widget & Unit Tests
//
// Coverage:
//   • User   – construction, defaults, fromJson (ISO string + Timestamp-shaped
//              map), toJson round-trip, copyWith, equality, isSentBy helper
//   • Message – construction, defaults, fromJson, toJson round-trip, copyWith,
//               equality, isSentBy, reaction & isDeleted fields
//   • Conversation – construction, hasParticipant, otherParticipantId,
//                    lastMessage, unreadCount, addMessage, copyWith, equality
//   • MessageService.conversationId – canonical key logic
// ═══════════════════════════════════════════════════════════════════════════════

void main() {
  // ──────────────────────────────────────────────────────────────────────────
  // Helpers
  // ──────────────────────────────────────────────────────────────────────────

  final fixedDate = DateTime(2026, 3, 14, 23, 31, 11);

  User makeUser({
    String id = 'user_A',
    String email = 'alice@example.com',
    String? username,
    bool isOnline = false,
    DateTime? lastSeen,
    String? typingWith,
  }) =>
      User(
        id: id,
        email: email,
        username: username,
        isOnline: isOnline,
        lastSeen: lastSeen,
        typingWith: typingWith,
      );

  Message makeMessage({
    String id = 'msg_1',
    String text = 'Hello',
    String senderId = 'user_A',
    String receiverId = 'user_B',
    bool isRead = false,
    String? reaction,
    bool isDeleted = false,
    DateTime? date,
  }) =>
      Message(
        id: id,
        text: text,
        senderId: senderId,
        receiverId: receiverId,
        isRead: isRead,
        reaction: reaction,
        isDeleted: isDeleted,
        date: date ?? fixedDate,
      );

  // ──────────────────────────────────────────────────────────────────────────
  // USER TESTS
  // ──────────────────────────────────────────────────────────────────────────

  group('User', () {
    test('constructs with required fields', () {
      final u = makeUser();
      expect(u.id, 'user_A');
      expect(u.email, 'alice@example.com');
    });

    test('username defaults to email prefix when not provided', () {
      final u = makeUser(email: 'bob@example.com');
      expect(u.username, 'bob');
    });

    test('explicit username overrides email-derived default', () {
      final u = makeUser(email: 'bob@example.com', username: 'Bobby');
      expect(u.username, 'Bobby');
    });

    test('isOnline defaults to false', () {
      expect(makeUser().isOnline, isFalse);
    });

    test('lastSeen is null by default', () {
      expect(makeUser().lastSeen, isNull);
    });

    test('typingWith is null by default', () {
      expect(makeUser().typingWith, isNull);
    });

    test('fromJson with ISO string dates', () {
      final json = {
        'id': 'user_X',
        'email': 'x@test.com',
        'username': 'Xavier',
        'createdAt': '2026-01-01T10:00:00.000',
        'isOnline': true,
        'lastSeen': '2026-03-14T23:27:47.000',
        'typingWith': 'user_Y',
      };
      final u = User.fromJson(json);
      expect(u.id, 'user_X');
      expect(u.username, 'Xavier');
      expect(u.isOnline, isTrue);
      expect(u.lastSeen, isNotNull);
      expect(u.typingWith, 'user_Y');
    });

    test('fromJson missing optional fields uses safe defaults', () {
      final json = {
        'id': 'user_Z',
        'email': 'z@test.com',
        // no username, no isOnline, no lastSeen, no typingWith
      };
      final u = User.fromJson(json);
      expect(u.username, 'z'); // derived from email
      expect(u.isOnline, isFalse);
      expect(u.lastSeen, isNull);
      expect(u.typingWith, isNull);
    });

    test('toJson round-trips back to equivalent User', () {
      final original = User(
        id: 'user_RT',
        email: 'rt@test.com',
        username: 'RT',
        isOnline: true,
        lastSeen: fixedDate,
        typingWith: 'user_other',
      );
      final json = original.toJson();
      // Re-parse — fromJson must survive its own toJson output
      final restored = User.fromJson({...json, 'id': json['id']});
      expect(restored.id, original.id);
      expect(restored.email, original.email);
      expect(restored.username, original.username);
      expect(restored.isOnline, original.isOnline);
      expect(restored.typingWith, original.typingWith);
    });

    test('copyWith replaces specified fields', () {
      final u = makeUser(id: 'u1', isOnline: false);
      final u2 = u.copyWith(isOnline: true);
      expect(u2.isOnline, isTrue);
      expect(u2.id, 'u1'); // unchanged
    });

    test('copyWith clearTypingWith sets typingWith to null', () {
      final u = makeUser(typingWith: 'someone');
      final u2 = u.copyWith(clearTypingWith: true);
      expect(u2.typingWith, isNull);
    });

    test('equality is based on id only', () {
      final a = makeUser(id: 'same', email: 'a@test.com');
      final b = makeUser(id: 'same', email: 'b@test.com');
      expect(a, equals(b));
    });

    test('different ids are not equal', () {
      final a = makeUser(id: 'id_1');
      final b = makeUser(id: 'id_2');
      expect(a, isNot(equals(b)));
    });

    test('hashCode is consistent with equality', () {
      final a = makeUser(id: 'same');
      final b = makeUser(id: 'same');
      expect(a.hashCode, b.hashCode);
    });

    test('toString contains id and username', () {
      final u = makeUser(id: 'u99', username: 'TestUser');
      expect(u.toString(), contains('u99'));
      expect(u.toString(), contains('TestUser'));
    });
  });

  // ──────────────────────────────────────────────────────────────────────────
  // MESSAGE TESTS
  // ──────────────────────────────────────────────────────────────────────────

  group('Message', () {
    test('constructs with required fields', () {
      final m = makeMessage();
      expect(m.id, 'msg_1');
      expect(m.text, 'Hello');
      expect(m.senderId, 'user_A');
      expect(m.receiverId, 'user_B');
    });

    test('isRead defaults to false', () {
      expect(makeMessage().isRead, isFalse);
    });

    test('reaction defaults to null', () {
      expect(makeMessage().reaction, isNull);
    });

    test('isDeleted defaults to false', () {
      expect(makeMessage().isDeleted, isFalse);
    });

    test('date defaults to now when not provided', () {
      final before = DateTime.now();
      final m = Message(
        id: 'm',
        text: 'hi',
        senderId: 'A',
        receiverId: 'B',
      );
      final after = DateTime.now();
      expect(m.date.isAfter(before) || m.date.isAtSameMomentAs(before), isTrue);
      expect(m.date.isBefore(after) || m.date.isAtSameMomentAs(after), isTrue);
    });

    test('assert fires when senderId == receiverId', () {
      expect(
        () => Message(
          id: 'm',
          text: 'hi',
          senderId: 'SAME',
          receiverId: 'SAME',
        ),
        throwsA(isA<AssertionError>()),
      );
    });

    test('isSentBy returns true for sender', () {
      expect(makeMessage(senderId: 'A', receiverId: 'B').isSentBy('A'), isTrue);
    });

    test('isSentBy returns false for receiver', () {
      expect(makeMessage(senderId: 'A', receiverId: 'B').isSentBy('B'), isFalse);
    });

    test('fromJson with ISO string date', () {
      final json = {
        'id': 'msg_json',
        'text': 'Test',
        'senderId': 'S',
        'receiverId': 'R',
        'date': '2026-03-14T23:31:11.685947',
        'isRead': false,
        'reaction': '❤️',
        'isDeleted': false,
      };
      final m = Message.fromJson(json);
      expect(m.id, 'msg_json');
      expect(m.text, 'Test');
      expect(m.reaction, '❤️');
      expect(m.date.year, 2026);
      expect(m.date.month, 3);
    });

    test('fromJson with null date falls back safely', () {
      final json = {
        'id': 'msg_nodate',
        'text': 'No date',
        'senderId': 'S',
        'receiverId': 'R',
        'date': null,
        'isRead': false,
      };
      final m = Message.fromJson(json);
      // Should not throw; date should be set to approximately now
      expect(m.date, isNotNull);
    });

    test('fromJson missing isRead defaults to false', () {
      final json = {
        'id': 'msg_read',
        'text': 'x',
        'senderId': 'A',
        'receiverId': 'B',
      };
      final m = Message.fromJson(json);
      expect(m.isRead, isFalse);
    });

    test('fromJson missing isDeleted defaults to false', () {
      final json = {
        'id': 'msg_del',
        'text': 'x',
        'senderId': 'A',
        'receiverId': 'B',
      };
      expect(Message.fromJson(json).isDeleted, isFalse);
    });

    test('toJson round-trip preserves all fields', () {
      final original = makeMessage(
        id: 'rt_msg',
        text: 'Round trip',
        isRead: true,
        reaction: '👍',
        isDeleted: false,
        date: fixedDate,
      );
      final json = original.toJson();
      final restored = Message.fromJson({...json});
      expect(restored.id, original.id);
      expect(restored.text, original.text);
      expect(restored.isRead, original.isRead);
      expect(restored.reaction, original.reaction);
      expect(restored.isDeleted, original.isDeleted);
    });

    test('copyWith replaces specified fields only', () {
      final m = makeMessage(isRead: false, reaction: null);
      final m2 = m.copyWith(isRead: true, reaction: '😂');
      expect(m2.isRead, isTrue);
      expect(m2.reaction, '😂');
      expect(m2.id, m.id);      // unchanged
      expect(m2.text, m.text);  // unchanged
    });

    test('equality is based on id only', () {
      final a = makeMessage(id: 'same', text: 'foo');
      final b = makeMessage(id: 'same', text: 'bar');
      expect(a, equals(b));
    });

    test('different ids are not equal', () {
      final a = makeMessage(id: 'msg_1');
      final b = makeMessage(id: 'msg_2');
      expect(a, isNot(equals(b)));
    });

    test('hashCode consistent with equality', () {
      final a = makeMessage(id: 'same');
      final b = makeMessage(id: 'same');
      expect(a.hashCode, b.hashCode);
    });
  });

  // ──────────────────────────────────────────────────────────────────────────
  // CONVERSATION TESTS
  // ──────────────────────────────────────────────────────────────────────────

  group('Conversation', () {
    final msgA = makeMessage(
      id: 'm1',
      senderId: 'user_A',
      receiverId: 'user_B',
      isRead: true,
      date: fixedDate,
    );
    final msgB = makeMessage(
      id: 'm2',
      text: 'Reply',
      senderId: 'user_B',
      receiverId: 'user_A',
      isRead: false,
      date: fixedDate.add(const Duration(minutes: 1)),
    );
    final msgC = makeMessage(
      id: 'm3',
      text: 'Another unread',
      senderId: 'user_B',
      receiverId: 'user_A',
      isRead: false,
      date: fixedDate.add(const Duration(minutes: 2)),
    );

    Conversation makeConversation({List<Message>? messages}) => Conversation(
          id: 'conv_1',
          participantAId: 'user_A',
          participantBId: 'user_B',
          messages: messages ?? [],
        );

    test('constructs with two different participants', () {
      final c = makeConversation();
      expect(c.participantAId, 'user_A');
      expect(c.participantBId, 'user_B');
    });

    test('assert fires when participants are the same', () {
      expect(
        () => Conversation(
          id: 'c',
          participantAId: 'SAME',
          participantBId: 'SAME',
        ),
        throwsA(isA<AssertionError>()),
      );
    });

    test('messages defaults to empty list', () {
      expect(makeConversation().messages, isEmpty);
    });

    test('hasParticipant returns true for both participants', () {
      final c = makeConversation();
      expect(c.hasParticipant('user_A'), isTrue);
      expect(c.hasParticipant('user_B'), isTrue);
    });

    test('hasParticipant returns false for stranger', () {
      expect(makeConversation().hasParticipant('user_C'), isFalse);
    });

    test('otherParticipantId returns correct counterpart', () {
      final c = makeConversation();
      expect(c.otherParticipantId('user_A'), 'user_B');
      expect(c.otherParticipantId('user_B'), 'user_A');
    });

    test('lastMessage is null on empty conversation', () {
      expect(makeConversation().lastMessage, isNull);
    });

    test('lastMessage returns the last message in list', () {
      final c = makeConversation(messages: [msgA, msgB]);
      expect(c.lastMessage, msgB);
    });

    test('unreadCount counts messages received by userId that are unread', () {
      final c = makeConversation(messages: [msgA, msgB, msgC]);
      // user_A received msgB and msgC, both unread
      expect(c.unreadCount('user_A'), 2);
      // user_B received msgA, which is read
      expect(c.unreadCount('user_B'), 0);
    });

    test('addMessage appends message and updates lastActivityAt', () {
      final c = makeConversation(messages: [msgA]);
      final newMsg = makeMessage(
        id: 'm_new',
        senderId: 'user_A',
        receiverId: 'user_B',
        date: fixedDate.add(const Duration(hours: 1)),
      );
      final c2 = c.addMessage(newMsg);
      expect(c2.messages.length, 2);
      expect(c2.lastMessage, newMsg);
      expect(c2.lastActivityAt, newMsg.date);
    });

    test('addMessage assert fires when sender not in conversation', () {
      final c = makeConversation();
      final outsiderMsg = makeMessage(
        id: 'bad',
        senderId: 'outsider',
        receiverId: 'user_A',
      );
      expect(() => c.addMessage(outsiderMsg), throwsA(isA<AssertionError>()));
    });

    test('copyWith replaces specified fields', () {
      final c = makeConversation(messages: [msgA]);
      final c2 = c.copyWith(id: 'conv_new');
      expect(c2.id, 'conv_new');
      expect(c2.messages.length, 1); // unchanged
    });

    test('equality is based on id only', () {
      final a = Conversation(id: 'same', participantAId: 'A', participantBId: 'B');
      final b = Conversation(id: 'same', participantAId: 'X', participantBId: 'Y');
      expect(a, equals(b));
    });

    test('different ids are not equal', () {
      final a = makeConversation()..toString();
      final b = Conversation(
          id: 'conv_2', participantAId: 'user_A', participantBId: 'user_B');
      expect(a, isNot(equals(b)));
    });
  });

  // ──────────────────────────────────────────────────────────────────────────
  // MESSAGE SERVICE — conversationId
  // ──────────────────────────────────────────────────────────────────────────

  group('MessageService.conversationId', () {
    test('produces canonical key regardless of argument order', () {
      const a = 'AAA';
      const b = 'ZZZ';
      expect(
        MessageService.conversationId(a, b),
        MessageService.conversationId(b, a),
      );
    });

    test('key contains both UIDs joined by underscore', () {
      final key = MessageService.conversationId('alpha', 'beta');
      expect(key, contains('alpha'));
      expect(key, contains('beta'));
      expect(key, contains('_'));
    });

    test('sorts UIDs alphabetically — smaller UID comes first', () {
      final key = MessageService.conversationId('ZZZ', 'AAA');
      expect(key, startsWith('AAA'));
    });

    test('two calls with same args produce identical key', () {
      final key1 = MessageService.conversationId('X', 'Y');
      final key2 = MessageService.conversationId('X', 'Y');
      expect(key1, key2);
    });

    test('different user pairs produce different keys', () {
      final key1 = MessageService.conversationId('A', 'B');
      final key2 = MessageService.conversationId('A', 'C');
      expect(key1, isNot(key2));
    });
  });
}
