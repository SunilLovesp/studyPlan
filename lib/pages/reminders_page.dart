import 'package:flutter/material.dart';

import '../services/alarm_service.dart';
import '../services/sound_settings.dart';
import '../theme/app_theme.dart';
import '../widgets/dialog_helpers.dart';
import '../widgets/responsive_page_header.dart';
import '../widgets/sound_tile.dart';

enum ReminderKind { deadline, exam, classTime, custom, dailyStudy, overdue }

class StudyReminder {
  StudyReminder({
    required this.id,
    required this.title,
    required this.detail,
    required this.time,
    required this.kind,
    this.when,
    this.tone,
    this.enabled = true,
  });

  /// Notification id used to schedule / cancel this reminder's alarm.
  final int id;
  final String title;
  final String detail;
  final String time;
  final ReminderKind kind;

  /// When the alarm rings. Null for reminders without a set time.
  final DateTime? when;

  /// Tone for this reminder only; null uses the default reminder tone.
  final AlarmTone? tone;
  bool enabled;
}

class RemindersPage extends StatefulWidget {
  const RemindersPage({super.key});

  @override
  State<RemindersPage> createState() => _RemindersPageState();
}

class _RemindersPageState extends State<RemindersPage> {
  final alerts = <StudyReminder>[];
  final preferences = <ReminderKind, bool>{
    ReminderKind.deadline: true,
    ReminderKind.exam: true,
    ReminderKind.classTime: true,
    ReminderKind.custom: true,
    ReminderKind.dailyStudy: false,
    ReminderKind.overdue: true,
  };
  int leadHours = 24;
  TimeOfDay dailyTime = const TimeOfDay(hour: 18, minute: 0);
  int _nextId = AlarmService.firstReminderId;

  Future<void> _schedule(StudyReminder alert) async {
    final when = alert.when;
    if (when == null || !alert.enabled || !when.isAfter(DateTime.now())) {
      return;
    }
    await AlarmService.instance.ensurePermissions();
    await AlarmService.instance.schedule(
      id: alert.id,
      title: alert.title,
      body: alert.detail,
      when: when,
      slot: SoundSlot.reminder,
      tone: alert.tone,
    );
  }

  Future<void> _setEnabled(StudyReminder alert, bool enabled) async {
    setState(() => alert.enabled = enabled);
    if (enabled) {
      await _schedule(alert);
    } else {
      await AlarmService.instance.cancel(alert.id);
    }
  }

  Future<void> _delete(StudyReminder alert) async {
    setState(() => alerts.remove(alert));
    await AlarmService.instance.cancel(alert.id);
  }

  /// Schedules (or cancels) the repeating daily study nudge.
  Future<void> _syncDailyNudge() async {
    if (preferences[ReminderKind.dailyStudy] != true) {
      await AlarmService.instance.cancel(AlarmService.dailyStudyId);
      return;
    }
    await AlarmService.instance.ensurePermissions();
    await AlarmService.instance.schedule(
      id: AlarmService.dailyStudyId,
      title: 'Time to study',
      body: 'Your daily study session is starting. Open Studyflow to focus.',
      when: _nextOccurrence(dailyTime),
      slot: SoundSlot.reminder,
      daily: true,
    );
  }

  static DateTime _nextOccurrence(TimeOfDay time) {
    final now = DateTime.now();
    var at = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    if (!at.isAfter(now)) at = at.add(const Duration(days: 1));
    return at;
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1040),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _heading(),
            const SizedBox(height: 22),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 760) {
                  return Column(
                    children: [
                      _upcomingCard(),
                      const SizedBox(height: 18),
                      _settingsCard(),
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: _upcomingCard()),
                    const SizedBox(width: 20),
                    Expanded(flex: 4, child: _settingsCard()),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    ),
  );

  Widget _heading() => ResponsivePageHeader(
    title: 'Smart reminders',
    subtitle: 'The right nudge, with enough time to act.',
    action: FilledButton.icon(
      onPressed: _addReminder,
      icon: const Icon(Icons.add_alarm_rounded, size: 17),
      label: const Text('Custom reminder'),
    ),
  );

  Widget _upcomingCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Upcoming alerts',
                style: TextStyle(
                  color: ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            _countBadge('${alerts.where((a) => a.enabled).length} active'),
          ],
        ),
        const SizedBox(height: 16),
        if (alerts.isEmpty)
          const Padding(
            padding: EdgeInsets.all(20),
            child: Center(
              child: Text(
                'No reminders yet — tap Custom reminder to add one.',
                textAlign: TextAlign.center,
                style: TextStyle(color: muted),
              ),
            ),
          ),
        ...alerts.map(_alertRow),
      ],
    ),
  );

  Widget _alertRow(StudyReminder alert) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: const Color(0xFFFAFBF8),
      border: Border.all(color: const Color(0xFFEDEFEB)),
      borderRadius: BorderRadius.circular(13),
    ),
    child: Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: _tint(alert.kind),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(_icon(alert.kind), size: 18, color: _color(alert.kind)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                alert.title,
                style: const TextStyle(
                  color: ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                alert.detail,
                style: const TextStyle(color: muted, fontSize: 10),
              ),
              const SizedBox(height: 4),
              Text(
                alert.time,
                style: TextStyle(
                  color: _color(alert.kind),
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (alert.tone != null) ...[
                const SizedBox(height: 3),
                Row(
                  children: [
                    Icon(
                      alert.tone!.isSilent
                          ? Icons.volume_off_rounded
                          : Icons.music_note_rounded,
                      size: 12,
                      color: muted,
                    ),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        alert.tone!.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: muted, fontSize: 10),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        Switch(
          value: alert.enabled,
          onChanged: (value) => _setEnabled(alert, value),
        ),
        IconButton(
          tooltip: 'Delete reminder',
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.delete_outline, color: muted, size: 19),
          onPressed: () => _delete(alert),
        ),
      ],
    ),
  );

  Widget _settingsCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Reminder settings',
          style: TextStyle(
            color: ink,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Choose what you want a heads-up for.',
          style: TextStyle(color: muted, fontSize: 11),
        ),
        const SizedBox(height: 13),
        _preference(
          ReminderKind.deadline,
          'Assignment deadlines',
          'Due date alerts',
        ),
        _preference(ReminderKind.exam, 'Exams & tests', 'Upcoming assessments'),
        _preference(
          ReminderKind.classTime,
          'Upcoming classes',
          'Class and lecture alerts',
        ),
        _preference(
          ReminderKind.custom,
          'Custom reminders',
          'Your own reminders',
        ),
        _preference(
          ReminderKind.dailyStudy,
          'Daily study nudge',
          'A gentle routine reminder',
        ),
        _preference(
          ReminderKind.overdue,
          'Overdue tasks',
          'Follow up on missed deadlines',
        ),
        const Divider(height: 24),
        const Text(
          'Deadline alert timing',
          style: TextStyle(
            color: ink,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        DropdownButtonFormField<int>(
          initialValue: leadHours,
          isExpanded: true,
          decoration: const InputDecoration(isDense: true),
          items: const [1, 3, 6, 12, 24, 48, 72]
              .map(
                (hours) => DropdownMenuItem(
                  value: hours,
                  child: Text(
                    hours < 24
                        ? '$hours hour${hours == 1 ? '' : 's'} before'
                        : '${hours ~/ 24} day${hours == 24 ? '' : 's'} before',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          onChanged: (value) => setState(() => leadHours = value ?? leadHours),
        ),
        const SizedBox(height: 12),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.wb_sunny_outlined, color: green),
          title: const Text(
            'Daily study notification',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: ink,
            ),
          ),
          subtitle: Text(
            'Every day at ${dailyTime.format(context)}',
            style: const TextStyle(fontSize: 10, color: muted),
          ),
          trailing: const Icon(Icons.chevron_right, color: muted),
          onTap: _chooseDailyTime,
        ),
        const Divider(height: 24),
        const SoundSettingsCard(
          title: 'Alarm tone',
          slots: [SoundSlot.reminder],
        ),
      ],
    ),
  );

  Widget _preference(ReminderKind kind, String title, String subtitle) =>
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        dense: true,
        title: Text(
          title,
          style: const TextStyle(
            color: ink,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: muted, fontSize: 10),
        ),
        value: preferences[kind] ?? false,
        onChanged: (value) {
          setState(() => preferences[kind] = value);
          if (kind == ReminderKind.dailyStudy) _syncDailyNudge();
        },
      );

  Future<void> _chooseDailyTime() async {
    final result = await showTimePicker(
      context: context,
      initialTime: dailyTime,
    );
    if (result != null && mounted) {
      setState(() => dailyTime = result);
      await _syncDailyNudge();
    }
  }

  Future<void> _addReminder() async {
    final title = TextEditingController();
    final detail = TextEditingController();
    final now = TimeOfDay.now();
    var time = TimeOfDay(hour: (now.hour + 1) % 24, minute: 0);
    AlarmTone? tone;
    final result = await showDialog<StudyReminder>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: const Text('Create a reminder'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: title,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Reminder title'),
              ),
              TextField(
                controller: detail,
                decoration: const InputDecoration(labelText: 'Details'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: time,
                  );
                  if (picked != null) refresh(() => time = picked);
                },
                icon: const Icon(Icons.schedule),
                label: Text('Ring at ${time.format(context)}'),
              ),
              const SizedBox(height: 4),
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: Icon(
                  (tone ?? SoundSettings.instance.toneFor(SoundSlot.reminder))
                          .isSilent
                      ? Icons.volume_off_rounded
                      : Icons.music_note_rounded,
                  color: green,
                ),
                title: const Text('Alarm tone'),
                subtitle: Text(
                  tone?.title ??
                      'Default · ${SoundSettings.instance.toneFor(SoundSlot.reminder).title}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: tone == null
                    ? const Icon(Icons.chevron_right)
                    : IconButton(
                        tooltip: 'Use default tone',
                        icon: const Icon(Icons.close),
                        onPressed: () => refresh(() => tone = null),
                      ),
                enabled: TonePicker.isSupported,
                onTap: () async {
                  final picked = await TonePicker.pick(
                    title: 'Alarm tone',
                    current:
                        tone ??
                        SoundSettings.instance.toneFor(SoundSlot.reminder),
                  );
                  if (picked != null) refresh(() => tone = picked);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (title.text.trim().isEmpty) return;
                final when = _nextOccurrence(time);
                final isToday = when.day == DateTime.now().day;
                Navigator.pop(
                  dialogContext,
                  StudyReminder(
                    id: _nextId++,
                    title: title.text.trim(),
                    detail: detail.text.trim().isEmpty
                        ? 'Custom reminder'
                        : detail.text.trim(),
                    time:
                        '${isToday ? 'Today' : 'Tomorrow'}, ${time.format(context)}',
                    kind: ReminderKind.custom,
                    when: when,
                    tone: tone,
                  ),
                );
              },
              child: const Text('Save reminder'),
            ),
          ],
        ),
      ),
    );
    disposeAfterDialog([title, detail]);
    if (result != null && mounted) {
      setState(() => alerts.insert(0, result));
      await _schedule(result);
    }
  }

  Widget _card({required Widget child}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: const Color(0xFFEDEFEB)),
    ),
    child: Material(type: MaterialType.transparency, child: child),
  );
  Widget _countBadge(String value) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: const Color(0xFFEAF4EF),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      value,
      style: const TextStyle(
        color: green,
        fontSize: 10,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  IconData _icon(ReminderKind kind) => switch (kind) {
    ReminderKind.deadline => Icons.assignment_late_outlined,
    ReminderKind.exam => Icons.quiz_outlined,
    ReminderKind.classTime => Icons.school_outlined,
    ReminderKind.custom => Icons.notifications_active_outlined,
    ReminderKind.dailyStudy => Icons.wb_sunny_outlined,
    ReminderKind.overdue => Icons.warning_amber_rounded,
  };
  Color _color(ReminderKind kind) => switch (kind) {
    ReminderKind.deadline => const Color(0xFFC47C38),
    ReminderKind.exam => const Color(0xFF7772B5),
    ReminderKind.classTime => green,
    ReminderKind.custom => const Color(0xFF5878B5),
    ReminderKind.dailyStudy => const Color(0xFFCA9B43),
    ReminderKind.overdue => const Color(0xFFC86357),
  };
  Color _tint(ReminderKind kind) => _color(kind).withValues(alpha: .12);
}
