import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'pages/phone_auth_page.dart';
import 'pages/planner_page.dart';
import 'services/auth_helpers.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var firebaseReady = false;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    firebaseReady = true;
  } catch (error) {
    // FirebaseException on misconfiguration, UnsupportedError on platforms
    // without generated options (macOS, Windows, Linux).
    debugPrint('Firebase unavailable: $error');
    firebaseReady = false;
  }
  runApp(StudyFlowApp(firebaseReady: firebaseReady));
}

class StudyFlowApp extends StatelessWidget {
  const StudyFlowApp({required this.firebaseReady, super.key});
  final bool firebaseReady;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Studyflow',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    home: ValueListenableBuilder<bool>(
      valueListenable: guestMode,
      builder: (context, isGuest, _) {
        if (isGuest) return const PlannerPage();
        return firebaseReady
            ? const AuthGate()
            : const PhoneAuthPage(firebaseReady: false);
      },
    ),
  );
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
    stream: FirebaseAuth.instance.authStateChanges(),
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (snapshot.data == null) {
        return const PhoneAuthPage(firebaseReady: true);
      }
      return const PlannerPage();
    },
  );
}
