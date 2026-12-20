import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'pages/phone_auth_page.dart';
import 'pages/phone_lock_page.dart';
import 'pages/planner_page.dart';
import 'services/alarm_service.dart';
import 'services/auth_helpers.dart';
import 'services/phone_lock_service.dart';
import 'services/sound_settings.dart';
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
  await SoundSettings.instance.load();
  await AlarmService.instance.init();
  runApp(StudyFlowApp(firebaseReady: firebaseReady));
}

class StudyFlowApp extends StatefulWidget {
  const StudyFlowApp({required this.firebaseReady, super.key});
  final bool firebaseReady;

  @override
  State<StudyFlowApp> createState() => _StudyFlowAppState();
}

class _StudyFlowAppState extends State<StudyFlowApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _resumePhoneLock());
  }

  /// If Studyflow was closed during a locked focus session (iOS keeps other
  /// apps blocked meanwhile), bring the lock screen back on relaunch.
  Future<void> _resumePhoneLock() async {
    final session = await PhoneLockService.activeSession();
    final navigator = _navigatorKey.currentState;
    if (session == null || navigator == null) return;
    await showPhoneLock(
      navigator,
      startedAt: session.startedAt,
      endsAt: session.endsAt,
      isNewSession: false,
    );
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    navigatorKey: _navigatorKey,
    title: 'studyflow by SP',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    home: ValueListenableBuilder<bool>(
      valueListenable: guestMode,
      builder: (context, isGuest, _) {
        if (isGuest) return const PlannerPage();
        return widget.firebaseReady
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
