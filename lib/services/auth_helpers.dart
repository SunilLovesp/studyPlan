import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// True while the user is browsing as a guest (no account, data stays on
/// this device for the current session).
final guestMode = ValueNotifier<bool>(false);

/// Returns the signed-in user, or `null` when Firebase is unavailable
/// (for example on an unconfigured platform or inside widget tests).
User? get currentUserOrNull {
  try {
    return FirebaseAuth.instance.currentUser;
  } catch (_) {
    return null;
  }
}

/// Leaves guest mode and signs out without throwing when Firebase is
/// unavailable.
Future<void> safeSignOut() async {
  guestMode.value = false;
  try {
    await FirebaseAuth.instance.signOut();
  } catch (_) {}
}
