import 'package:firebase_auth/firebase_auth.dart';
import '../models/models.dart' as app_models;
import 'user_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final UserService _userService = UserService();

  User? get currentFirebaseUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<app_models.User> signUp({
    required String email,
    required String password,
    String? username,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final firebaseUser = credential.user!;

    final newUser = app_models.User(
      id: firebaseUser.uid,
      email: firebaseUser.email!,
      username: username?.trim().isEmpty == true ? null : username?.trim(),
    );

    await _userService.saveUser(newUser);
    await _userService.setOnline(newUser.id);

    return newUser;
  }

  Future<app_models.User> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final firebaseUser = credential.user!;

    final user = await _userService.getUserById(firebaseUser.uid);
    if (user == null) {
      throw Exception(
          'User authenticated but no Firestore record found for uid: ${firebaseUser.uid}');
    }

    await _userService.setOnline(user.id);

    return user;
  }

  Future<void> signOut({required String userId}) async {
    await _userService.setOffline(userId);
    await _auth.signOut();
  }
}
