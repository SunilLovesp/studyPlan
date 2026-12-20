import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// A locked focus session that is still running, e.g. after an app restart.
class ActivePhoneLock {
  const ActivePhoneLock({required this.startedAt, required this.endsAt});
  final DateTime startedAt;
  final DateTime endsAt;
}

/// Bridges to the native "phone lock" used during locked focus sessions.
///
/// * Android: screen pinning (`startLockTask`) — Home, Recents and other apps
///   are blocked until the session ends, and the screen stays on.
/// * iOS: Screen Time API — every other app and website is shielded until the
///   session ends, even if Studyflow is closed. Needs the Family Controls
///   entitlement (paid Apple Developer Program).
/// * Other platforms: no-op; the lock screen still blocks in-app navigation.
class PhoneLockService {
  static const _channel = MethodChannel('studyflow/phone_lock');

  static bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static bool get isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static bool get isIOS =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  /// Asks for any permission the lock needs (Screen Time on iOS) before the
  /// session starts. Returns an error message, or null when ready.
  static Future<String?> prepare() => _call('prepare');

  /// Turns the OS-level lock on. Returns an error message, or null on success.
  static Future<String?> start({
    required DateTime startedAt,
    required DateTime endsAt,
  }) => _call('start', {
    'startedAtMs': startedAt.millisecondsSinceEpoch,
    'endsAtMs': endsAt.millisecondsSinceEpoch,
  });

  static Future<void> stop() => _call('stop');

  /// Whether the OS lock (screen pinning / Screen Time shield) is active.
  static Future<bool> isLocked() async {
    if (!isSupported) return false;
    try {
      return await _channel.invokeMethod<bool>('isLocked') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  /// A session that survived an app restart (iOS only), if still running.
  static Future<ActivePhoneLock?> activeSession() async {
    if (!isSupported) return null;
    try {
      final data = await _channel.invokeMapMethod<String, Object?>(
        'activeSession',
      );
      if (data == null) return null;
      return ActivePhoneLock(
        startedAt: DateTime.fromMillisecondsSinceEpoch(
          data['startedAtMs']! as int,
        ),
        endsAt: DateTime.fromMillisecondsSinceEpoch(data['endsAtMs']! as int),
      );
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  static Future<String?> _call(String method, [Object? args]) async {
    if (!isSupported) return null;
    try {
      await _channel.invokeMethod<Object?>(method, args);
      return null;
    } on PlatformException catch (error) {
      return error.message ?? 'Could not lock the phone.';
    } on MissingPluginException {
      return null;
    }
  }
}
