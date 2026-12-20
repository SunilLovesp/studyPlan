import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'sound_settings.dart';

/// Schedules the app's alarms and sound alerts as system notifications, so
/// they ring at the right time even if Studyflow is closed.
///
/// Each alert plays the tone the user picked in [SoundSettings] (Android).
/// Reminders behave like an alarm clock: alarm volume, shown over the lock
/// screen, and the tone keeps ringing until the alert is dismissed.
class AlarmService {
  AlarmService._();
  static final instance = AlarmService._();

  static const dailyStudyId = 1;
  static const focusCompleteId = 2;
  static const breakOverId = 3;

  /// IDs for user-created reminders start here.
  static const firstReminderId = 1000;

  /// Android's FLAG_INSISTENT: repeat the sound until the user responds.
  static const _flagInsistent = 4;

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  bool get _supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> init() async {
    if (_ready || !_supported) return;
    try {
      tz_data.initializeTimeZones();
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (_) {
      // Unknown zone name: fall back to UTC offsets from DateTime.
    }
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestSoundPermission: false,
            requestBadgePermission: false,
          ),
        ),
      );
      _ready = true;
    } on MissingPluginException {
      // Widget tests.
    } on PlatformException catch (error) {
      debugPrint('Notifications unavailable: $error');
    }
  }

  /// Asks for permission to post alerts and ring at exact times. Call right
  /// before scheduling something the user just asked for.
  Future<void> ensurePermissions() async {
    await init();
    if (!_ready) return;
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android != null) {
        await android.requestNotificationsPermission();
        if (await android.canScheduleExactNotifications() == false) {
          await android.requestExactAlarmsPermission();
        }
      }
      await _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, sound: true);
    } on PlatformException catch (error) {
      debugPrint('Permission request failed: $error');
    }
  }

  /// Rings [slot]'s tone (or [tone] if given) at [when].
  /// With [daily], repeats every day at the same time.
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime when,
    required SoundSlot slot,
    AlarmTone? tone,
    bool daily = false,
  }) async {
    await init();
    if (!_ready) return;
    final sound = tone ?? SoundSettings.instance.toneFor(slot);
    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tz.TZDateTime.from(when, tz.local),
        notificationDetails: _details(slot, sound),
        androidScheduleMode: await _scheduleMode(slot),
        matchDateTimeComponents: daily ? DateTimeComponents.time : null,
      );
    } on PlatformException catch (error) {
      debugPrint('Could not schedule alert $id: $error');
    } on ArgumentError catch (error) {
      // Time already passed.
      debugPrint('Could not schedule alert $id: $error');
    }
  }

  Future<void> cancel(int id) async {
    await init();
    if (!_ready) return;
    try {
      await _plugin.cancel(id: id);
    } on PlatformException catch (error) {
      debugPrint('Could not cancel alert $id: $error');
    }
  }

  Future<AndroidScheduleMode> _scheduleMode(SoundSlot slot) async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final exact = await android?.canScheduleExactNotifications() ?? true;
    if (!exact) return AndroidScheduleMode.inexactAllowWhileIdle;
    // Reminders use the alarm-clock API so they fire on time even in
    // battery saver / Doze, like a real alarm.
    return slot == SoundSlot.reminder
        ? AndroidScheduleMode.alarmClock
        : AndroidScheduleMode.exactAllowWhileIdle;
  }

  NotificationDetails _details(SoundSlot slot, AlarmTone tone) {
    final isAlarm = slot == SoundSlot.reminder;
    // Android fixes a channel's sound when it is created, so each tone gets
    // its own channel.
    final channelId =
        'studyflow_${slot.name}_${tone.isSilent ? 'silent' : _stableHash(tone.uri!)}';
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        tone.isSilent ? '${slot.label} (silent)' : slot.label,
        channelDescription: slot.description,
        importance: Importance.max,
        priority: Priority.high,
        playSound: !tone.isSilent,
        sound: tone.isSilent ? null : UriAndroidNotificationSound(tone.uri!),
        audioAttributesUsage: isAlarm
            ? AudioAttributesUsage.alarm
            : AudioAttributesUsage.notification,
        category: isAlarm
            ? AndroidNotificationCategory.alarm
            : AndroidNotificationCategory.reminder,
        fullScreenIntent: isAlarm,
        additionalFlags: isAlarm && !tone.isSilent
            ? Int32List.fromList([_flagInsistent])
            : null,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBanner: true,
        presentSound: !tone.isSilent,
      ),
    );
  }

  /// FNV-1a; String.hashCode is not guaranteed stable across app runs.
  static String _stableHash(String value) {
    var hash = 0x811c9dc5;
    for (final unit in value.codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0xffffffff;
    }
    return hash.toRadixString(16);
  }
}
