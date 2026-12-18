import 'package:flutter/material.dart';

import '../widgets/responsive_page_header.dart';

import '../theme/app_theme.dart';
import '../widgets/dialog_helpers.dart';

enum ReminderKind { deadline, exam, classTime, custom, dailyStudy, overdue }

class StudyReminder {
  StudyReminder({
    required this.title,
    required this.detail,
    required this.time,
    required this.kind,
    this.enabled = true,
  });

  final String title;
  final String detail;
  final String time;
  final ReminderKind kind;
  bool enabled;
}

class RemindersPage extends StatefulWidget {
  const RemindersPage({super.key});

  @override
  State<RemindersPage> createState() => _RemindersPageState();
}

class _RemindersPageState extends State<RemindersPage> {
  final alerts = <StudyReminder>[
    StudyReminder(
      title: 'Problem set 04 due soon',
      detail: 'Calculus II · Due today at 2:00 PM',
      time: 'In 1 hour',
      kind: ReminderKind.deadline,
    ),
    StudyReminder(
      title: 'Biology lecture starts',
      detail: 'Science building · Room 204',
      time: 'Today, 10:30 AM',
      kind: ReminderKind.classTime,
    ),
    StudyReminder(
      title: 'Midterm: World History',
      detail: 'Chapter 6–9 · Main Hall',
      time: 'Tomorrow, 9:00 AM',
      kind: ReminderKind.exam,
    ),
    StudyReminder(
      title: 'Lab report is overdue',
      detail: 'Biology · Update the draft status',
      time: 'Overdue by 2 days',
      kind: ReminderKind.overdue,
    ),
  ];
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
                'You’re all caught up.',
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
            ],
          ),
        ),
        Switch(
          value: alert.enabled,
          onChanged: (value) => setState(() => alert.enabled = value),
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
        onChanged: (value) => setState(() => preferences[kind] = value),
      );

  Future<void> _chooseDailyTime() async {
    final result = await showTimePicker(
      context: context,
      initialTime: dailyTime,
    );
    if (result != null && mounted) setState(() => dailyTime = result);
  }

  Future<void> _addReminder() async {
    final title = TextEditingController();
    final detail = TextEditingController();
    var time = const TimeOfDay(hour: 17, minute: 0);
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
                label: Text('Notify at ${time.format(context)}'),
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
                Navigator.pop(
                  dialogContext,
                  StudyReminder(
                    title: title.text.trim(),
                    detail: detail.text.trim().isEmpty
                        ? 'Custom reminder'
                        : detail.text.trim(),
                    time: 'Today, ${time.format(context)}',
                    kind: ReminderKind.custom,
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
    if (result != null && mounted) setState(() => alerts.insert(0, result));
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
