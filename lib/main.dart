import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'models/models.dart' as app_models;
import 'screens/screens.dart';
import 'services/services.dart';
import 'theme/chat_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Muster',
      debugShowCheckedModeBanner: false,
      theme: buildChatAppTheme(),
      home: const _AuthGate(),
    );
  }
}

/// Listens to Firebase Auth state and routes to [HomeScreen] or [AuthScreen].
class _AuthGate extends StatefulWidget {
  const _AuthGate();

  @override
  State<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<_AuthGate> {
  final UserService _userService = UserService();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final firebaseUser = snapshot.data;

        if (firebaseUser == null) {
          return const AuthScreen();
        }

        return FutureBuilder<app_models.User?>(
          future: _userService.getUserById(firebaseUser.uid),
          builder: (context, userSnap) {
            if (userSnap.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            final user = userSnap.data;

            if (user == null) {
              _userService.setOffline(firebaseUser.uid).then((_) {
                FirebaseAuth.instance.signOut();
              });
              return const AuthScreen();
            }

            return HomeScreen(currentUser: user);
          },
        );
      },
    );
  }
}

