import 'package:flutter/material.dart';

import '../widgets/responsive_page_header.dart';

import '../theme/app_theme.dart';
import '../widgets/dialog_helpers.dart';

enum CalendarEventKind { classEvent, assignment, exam, personal }

class CalendarEvent {
  CalendarEvent({
    required this.title,
    required this.source,
    required this.start,
    required this.end,
    required this.kind,
  });
  final String title;
  final String source;
  final DateTime start;
  final DateTime end;
  final CalendarEventKind kind;
}

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});
  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  bool googleConnected = false;
  bool outlookConnected = false;
  bool twoWaySync = false;
  final events = <CalendarEvent>[];

  DateTime get _today => DateTime.now();

  @override
  Widget build(BuildContext context) {
    final allEvents = [..._sampleEvents, ...events]
      ..sort((a, b) => a.start.compareTo(b.start));
    final conflicts = _findConflicts(allEvents);
    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1060),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _heading(),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < 760) {
                    return Column(
                      children: [
                        _connectionsCard(),
                        const SizedBox(height: 16),
                        _eventsCard(allEvents, conflicts),
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 4, child: _connectionsCard()),
                      const SizedBox(width: 18),
                      Expanded(
                        flex: 6,
                        child: _eventsCard(allEvents, conflicts),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<CalendarEvent> get _sampleEvents {
    final today = DateTime(_today.year, _today.month, _today.day);
    return [
      CalendarEvent(
        title: 'Linear Algebra lecture',
        source: 'Class schedule · Room 204',
        start: today.add(const Duration(hours: 9)),
        end: today.add(const Duration(hours: 10)),
        kind: CalendarEventKind.classEvent,
      ),
      CalendarEvent(
        title: 'Calculus problem set',
        source: 'Assignment · Due today',
        start: today.add(const Duration(hours: 14)),
        end: today.add(const Duration(hours: 14, minutes: 30)),
        kind: CalendarEventKind.assignment,
      ),
      CalendarEvent(
        title: 'Biology lab',
        source: 'Class schedule · Science building',
        start: today.add(const Duration(hours: 14)),
        end: today.add(const Duration(hours: 16)),
        kind: CalendarEventKind.classEvent,
      ),
      CalendarEvent(
        title: 'World History midterm',
        source: 'Exam · Main Hall',
        start: today.add(const Duration(days: 1, hours: 9)),
        end: today.add(const Duration(days: 1, hours: 11)),
        kind: CalendarEventKind.exam,
      ),
      CalendarEvent(
        title: 'Study group',
        source: 'Personal event',
        start: today.add(const Duration(days: 2, hours: 15)),
        end: today.add(const Duration(days: 2, hours: 16)),
        kind: CalendarEventKind.personal,
      ),
    ];
  }

  Widget _heading() => ResponsivePageHeader(
    title: 'Calendar',
    subtitle: 'Classes, assignments, and events together.',
    action: OutlinedButton.icon(
      onPressed: _importClass,
      icon: const Icon(Icons.file_upload_outlined, size: 17),
      label: const Text('Import classes'),
    ),
  );

  Widget _connectionsCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Calendar connections',
          style: TextStyle(
            color: ink,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Connect a calendar to keep your plans together.',
          style: TextStyle(color: muted, fontSize: 11),
        ),
        const SizedBox(height: 15),
        _providerRow(
          'Google Calendar',
          'Google',
          Icons.calendar_month,
          googleConnected,
          () => _connect('Google Calendar'),
        ),
        const SizedBox(height: 9),
        _providerRow(
          'Outlook Calendar',
          'Microsoft',
          Icons.event_available_outlined,
          outlookConnected,
          () => _connect('Outlook Calendar'),
        ),
        const Divider(height: 25),
        Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Two-way sync',
                    style: TextStyle(
                      color: ink,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Changes update in both calendars',
                    style: TextStyle(color: muted, fontSize: 10),
                  ),
                ],
              ),
            ),
            Switch(value: twoWaySync, onChanged: (_) => _showPremiumInfo()),
          ],
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _showPremiumInfo,
            icon: const Icon(Icons.lock_outline, size: 14),
            label: const Text('Premium feature'),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F6F2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, size: 16, color: green),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Calendar access is not configured yet. Connect actions are shown as setup placeholders.',
                  style: TextStyle(color: muted, fontSize: 10, height: 1.4),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _providerRow(
    String title,
    String provider,
    IconData icon,
    bool connected,
    VoidCallback onTap,
  ) => Container(
    padding: const EdgeInsets.all(11),
    decoration: BoxDecoration(
      color: const Color(0xFFFAFBF8),
      border: Border.all(color: const Color(0xFFEDEFEB)),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: provider == 'Google'
                ? const Color(0xFF4285F4)
                : const Color(0xFF3478C8),
            size: 18,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: ink,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                connected ? 'Connected' : 'Not connected',
                style: TextStyle(color: connected ? green : muted, fontSize: 9),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: onTap,
          child: Text(connected ? 'Manage' : 'Connect'),
        ),
      ],
    ),
  );

  Widget _eventsCard(
    List<CalendarEvent> allEvents,
    List<(CalendarEvent, CalendarEvent)> conflicts,
  ) => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Upcoming events',
                style: TextStyle(
                  color: ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            TextButton(onPressed: _addEvent, child: const Text('Add event')),
          ],
        ),
        if (conflicts.isNotEmpty) ...[
          const SizedBox(height: 4),
          ...conflicts.map(
            (pair) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1E8),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: Color(0xFFC86357),
                    size: 16,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      'Conflict: ${pair.$1.title} overlaps ${pair.$2.title}. Check this time before adding it to your calendar.',
                      style: const TextStyle(
                        color: Color(0xFF9D554B),
                        fontSize: 10,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ] else
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF4EF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Row(
              children: [
                Icon(Icons.check_circle_outline, color: green, size: 15),
                SizedBox(width: 7),
                Text(
                  'No overlapping events found',
                  style: TextStyle(
                    color: green,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ...allEvents.map(_eventRow),
      ],
    ),
  );

  Widget _eventRow(CalendarEvent event) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 58,
          child: Text(
            _dateTime(event.start),
            style: const TextStyle(color: muted, fontSize: 10, height: 1.5),
          ),
        ),
        Container(
          width: 3,
          height: 38,
          decoration: BoxDecoration(
            color: _eventColor(event.kind),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                event.title,
                style: const TextStyle(
                  color: ink,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${event.source} · ${_time(event.start)}–${_time(event.end)}',
                style: const TextStyle(color: muted, fontSize: 9),
              ),
            ],
          ),
        ),
        _eventTag(event.kind),
      ],
    ),
  );

  Widget _eventTag(CalendarEventKind kind) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
    decoration: BoxDecoration(
      color: _eventColor(kind).withValues(alpha: .12),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      _kindName(kind),
      style: TextStyle(
        color: _eventColor(kind),
        fontSize: 8,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
  Widget _card({required Widget child}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: const Color(0xFFEDEFEB)),
    ),
    child: Material(type: MaterialType.transparency, child: child),
  );
  Color _eventColor(CalendarEventKind kind) => switch (kind) {
    CalendarEventKind.classEvent => green,
    CalendarEventKind.assignment => const Color(0xFF6986CB),
    CalendarEventKind.exam => const Color(0xFFD98A61),
    CalendarEventKind.personal => const Color(0xFF9B7CC6),
  };
  String _kindName(CalendarEventKind kind) => switch (kind) {
    CalendarEventKind.classEvent => 'CLASS',
    CalendarEventKind.assignment => 'TASK',
    CalendarEventKind.exam => 'EXAM',
    CalendarEventKind.personal => 'EVENT',
  };
  String _dateTime(DateTime date) => '${date.month}/${date.day}';
  String _time(DateTime date) =>
      '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

  List<(CalendarEvent, CalendarEvent)> _findConflicts(
    List<CalendarEvent> values,
  ) {
    final conflicts = <(CalendarEvent, CalendarEvent)>[];
    for (var i = 0; i < values.length; i++) {
      for (var j = i + 1; j < values.length; j++) {
        final first = values[i], second = values[j];
        if (first.start.isBefore(second.end) &&
            second.start.isBefore(first.end)) {
          conflicts.add((first, second));
        }
      }
    }
    return conflicts;
  }

  Future<void> _connect(String provider) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Connect $provider'),
        content: const Text(
          'OAuth sign-in and calendar API credentials need to be configured before this app can access an account.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  Future<void> _showPremiumInfo() async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Two-way sync'),
        content: const Text(
          'Two-way calendar synchronization is reserved for the premium plan. Calendar account setup is also required.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _importClass() async {
    final title = TextEditingController();
    final location = TextEditingController();
    var dayOffset = 0;
    var startHour = 9;
    var duration = 60;
    final event = await showDialog<CalendarEvent>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: const Text('Import a class'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: title,
                decoration: const InputDecoration(labelText: 'Class name'),
              ),
              TextField(
                controller: location,
                decoration: const InputDecoration(
                  labelText: 'Room or location',
                ),
              ),
              DropdownButtonFormField<int>(
                isExpanded: true,
                initialValue: dayOffset,
                decoration: const InputDecoration(labelText: 'Day'),
                items: const [0, 1, 2, 3, 4, 5, 6]
                    .map(
                      (v) => DropdownMenuItem(
                        value: v,
                        child: Text(
                          [
                            'Today',
                            'Tomorrow',
                            'In 2 days',
                            'In 3 days',
                            'In 4 days',
                            'In 5 days',
                            'In 6 days',
                          ][v],
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) => refresh(() => dayOffset = v ?? dayOffset),
              ),
              DropdownButtonFormField<int>(
                isExpanded: true,
                initialValue: startHour,
                decoration: const InputDecoration(labelText: 'Start hour'),
                items: List.generate(13, (i) => i + 7)
                    .map(
                      (v) => DropdownMenuItem(
                        value: v,
                        child: Text('${v.toString().padLeft(2, '0')}:00'),
                      ),
                    )
                    .toList(),
                onChanged: (v) => refresh(() => startHour = v ?? startHour),
              ),
              DropdownButtonFormField<int>(
                isExpanded: true,
                initialValue: duration,
                decoration: const InputDecoration(labelText: 'Duration'),
                items: const [30, 45, 60, 90, 120]
                    .map(
                      (v) =>
                          DropdownMenuItem(value: v, child: Text('$v minutes')),
                    )
                    .toList(),
                onChanged: (v) => refresh(() => duration = v ?? duration),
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
                final start = DateTime(
                  _today.year,
                  _today.month,
                  _today.day + dayOffset,
                  startHour,
                );
                Navigator.pop(
                  dialogContext,
                  CalendarEvent(
                    title: title.text.trim(),
                    source:
                        'Imported class${location.text.trim().isEmpty ? '' : ' · ${location.text.trim()}'}',
                    start: start,
                    end: start.add(Duration(minutes: duration)),
                    kind: CalendarEventKind.classEvent,
                  ),
                );
              },
              child: const Text('Add class'),
            ),
          ],
        ),
      ),
    );
    disposeAfterDialog([title, location]);
    if (event != null && mounted) setState(() => events.add(event));
  }

  Future<void> _addEvent() async {
    final title = TextEditingController();
    var kind = CalendarEventKind.personal;
    var start = _today.add(const Duration(days: 1, hours: 10));
    final event = await showDialog<CalendarEvent>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: const Text('Add calendar event'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: title,
                decoration: const InputDecoration(labelText: 'Event name'),
              ),
              DropdownButtonFormField<CalendarEventKind>(
                isExpanded: true,
                initialValue: kind,
                decoration: const InputDecoration(labelText: 'Event type'),
                items: CalendarEventKind.values
                    .map(
                      (v) =>
                          DropdownMenuItem(value: v, child: Text(_kindName(v))),
                    )
                    .toList(),
                onChanged: (v) => refresh(() => kind = v ?? kind),
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: start,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (date != null) {
                    refresh(
                      () => start = DateTime(
                        date.year,
                        date.month,
                        date.day,
                        start.hour,
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.event),
                label: Text('${start.month}/${start.day}/${start.year}'),
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.fromDateTime(start),
                  );
                  if (time != null) {
                    refresh(
                      () => start = DateTime(
                        start.year,
                        start.month,
                        start.day,
                        time.hour,
                        time.minute,
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.schedule),
                label: Text(_time(start)),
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
                  CalendarEvent(
                    title: title.text.trim(),
                    source: 'Added in Studyflow',
                    start: start,
                    end: start.add(const Duration(hours: 1)),
                    kind: kind,
                  ),
                );
              },
              child: const Text('Save event'),
            ),
          ],
        ),
      ),
    );
    disposeAfterDialog([title]);
    if (event != null && mounted) setState(() => events.add(event));
  }
}
