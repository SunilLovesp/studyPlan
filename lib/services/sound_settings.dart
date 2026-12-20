import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A sound the user picked. [uri] is an Android sound URI, or null for Silent.
@immutable
class AlarmTone {
  const AlarmTone({required this.uri, required this.title});

  static const silent = AlarmTone(uri: null, title: 'Silent');
  static const defaultAlarm = AlarmTone(
    uri: 'content://settings/system/alarm_alert',
    title: 'Default alarm sound',
  );
  static const defaultNotification = AlarmTone(
    uri: 'content://settings/system/notification_sound',
    title: 'Default notification sound',
  );

  final String? uri;
  final String title;

  bool get isSilent => uri == null;

  @override
  bool operator ==(Object other) =>
      other is AlarmTone && other.uri == uri && other.title == title;

  @override
  int get hashCode => Object.hash(uri, title);
}

/// Every place in the app that makes a sound.
enum SoundSlot {
  reminder('Reminder alarm', 'Custom reminders and the daily study nudge'),
  focusStart('Focus start', 'Beep when a focus session begins'),
  focusComplete('Focus complete', 'When a locked focus session ends'),
  breakOver('Break over', 'When a Pomodoro break ends');

  const SoundSlot(this.label, this.description);
  final String label;
  final String description;

  AlarmTone get fallback => this == SoundSlot.reminder
      ? AlarmTone.defaultAlarm
      : AlarmTone.defaultNotification;
}

/// The user's chosen tone for each [SoundSlot], saved on the device.
class SoundSettings extends ChangeNotifier {
  SoundSettings._();
  static final instance = SoundSettings._();

  final Map<SoundSlot, AlarmTone> _tones = {};

  AlarmTone toneFor(SoundSlot slot) => _tones[slot] ?? slot.fallback;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final slot in SoundSlot.values) {
        final title = prefs.getString('tone.${slot.name}.title');
        if (title == null) continue;
        final uri = prefs.getString('tone.${slot.name}.uri');
        _tones[slot] = AlarmTone(
          uri: (uri == null || uri.isEmpty) ? null : uri,
          title: title,
        );
      }
      notifyListeners();
    } on MissingPluginException {
      // Tests / unsupported platform: keep defaults.
    } on PlatformException {
      // Keep defaults.
    }
  }

  Future<void> setTone(SoundSlot slot, AlarmTone tone) async {
    _tones[slot] = tone;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('tone.${slot.name}.uri', tone.uri ?? '');
      await prefs.setString('tone.${slot.name}.title', tone.title);
    } on MissingPluginException {
      // Not persisted in tests.
    } on PlatformException {
      // Not persisted.
    }
  }
}

/// Opens the system sound picker and previews tones (Android only).
class TonePicker {
  static const _channel = MethodChannel('studyflow/sounds');

  static bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Returns the picked tone, or null if the user cancelled.
  static Future<AlarmTone?> pick({
    required String title,
    required AlarmTone current,
  }) async {
    if (!isSupported) return null;
    await stopPreview();
    try {
      final picked = await _channel.invokeMapMethod<String, Object?>(
        'pickTone',
        {
          'title': title,
          'currentUri': current.uri,
          'currentIsSilent': current.isSilent,
        },
      );
      if (picked == null) return null;
      return AlarmTone(
        uri: picked['uri'] as String?,
        title: picked['title'] as String? ?? 'Custom sound',
      );
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  static Future<void> preview(AlarmTone tone) async {
    if (!isSupported || tone.isSilent) return;
    try {
      await _channel.invokeMethod<void>('preview', {'uri': tone.uri});
    } on PlatformException {
      // Ignore: preview is best effort.
    } on MissingPluginException {
      // Ignore.
    }
  }

  /// Plays [tone] once, cut off after [max] (e.g. the focus-start beep).
  /// Falls back to the system alert sound where custom tones aren't
  /// available.
  static Future<void> play(
    AlarmTone tone, {
    Duration max = const Duration(seconds: 3),
  }) async {
    if (tone.isSilent) return;
    if (!isSupported) {
      await SystemSound.play(SystemSoundType.alert);
      return;
    }
    try {
      await _channel.invokeMethod<void>('preview', {
        'uri': tone.uri,
        'maxMs': max.inMilliseconds,
        'alarm': false,
      });
    } on PlatformException {
      // Ignore: best effort.
    } on MissingPluginException {
      // Ignore.
    }
  }

  static Future<void> stopPreview() async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod<void>('stopPreview');
    } on PlatformException {
      // Ignore.
    } on MissingPluginException {
      // Ignore.
    }
  }
}
