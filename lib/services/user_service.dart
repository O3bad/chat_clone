import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';

class UserService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _db.collection('users');

  // ── Save User ─────────────────────────────────────────────────────────────

  Future<void> saveUser(User user) async {
    await _usersRef.doc(user.id).set(
      user.toJson(),
      SetOptions(merge: true),
    );
  }

  // ── Get All Users ─────────────────────────────────────────────────────────

  Stream<List<User>> getAllUsers({String? excludeId}) {
    return _usersRef.snapshots().map((snapshot) {
      final users = snapshot.docs
          .map((doc) => User.fromJson({...doc.data(), 'id': doc.id}))
          .where((user) => excludeId == null || user.id != excludeId)
          .toList();
      users.sort((a, b) =>
          a.username.toLowerCase().compareTo(b.username.toLowerCase()));
      return users;
    });
  }

  // ── Get User By ID ────────────────────────────────────────────────────────

  Future<User?> getUserById(String uid) async {
    final doc = await _usersRef.doc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    return User.fromJson({...doc.data()!, 'id': doc.id});
  }

  // ── Stream a single user (for real-time online/typing status) ────────────

  Stream<User?> streamUser(String uid) {
    return _usersRef.doc(uid).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return User.fromJson({...doc.data()!, 'id': doc.id});
    });
  }

  // ── Online Presence ───────────────────────────────────────────────────────

  /// Uses set(merge:true) so it works even if isOnline/lastSeen fields don't
  /// exist yet on old user documents created before this update.
  Future<void> setOnline(String uid) async {
    await _usersRef.doc(uid).set(
      {
        'isOnline': true,
        'lastSeen': DateTime.now().toIso8601String(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> setOffline(String uid) async {
    await _usersRef.doc(uid).set(
      {
        'isOnline': false,
        'lastSeen': DateTime.now().toIso8601String(),
        'typingWith': null,
      },
      SetOptions(merge: true),
    );
  }

  // ── Typing Status ─────────────────────────────────────────────────────────

  Future<void> setTyping({
    required String uid,
    required String? typingWith,
  }) async {
    await _usersRef.doc(uid).set(
      {'typingWith': typingWith},
      SetOptions(merge: true),
    );
  }

  // ── Profile Updates ───────────────────────────────────────────────────────

  Future<void> updateUsername(String uid, String newUsername) async {
    await _usersRef.doc(uid).set(
      {'username': newUsername},
      SetOptions(merge: true),
    );
  }
}
