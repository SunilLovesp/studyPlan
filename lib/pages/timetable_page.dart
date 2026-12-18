import 'package:flutter/material.dart';

import '../widgets/responsive_page_header.dart';

import '../models/study_session.dart';
import '../theme/app_theme.dart';
import '../widgets/min_height_scroll.dart';
import '../widgets/dialog_helpers.dart';

enum TimetableView { day, week, month }

class TimetablePage extends StatefulWidget {
  const TimetablePage({super.key});

  @override
  State<TimetablePage> createState() => _TimetablePageState();
}

class _TimetablePageState extends State<TimetablePage> {
  TimetableView view = TimetableView.week;
  int selectedWeekday = DateTime.now().weekday;
  DateTime month = DateTime(DateTime.now().year, DateTime.now().month);
  final sessions = <StudySession>[
    StudySession(
      title: 'Calculus problem set',
      subject: 'Calculus II',
      weekday: 1,
      startMinute: 9 * 60,
      durationMinutes: 60,
      kind: SessionKind.study,
      recurring: true,
    ),
    StudySession(
      title: 'Recharge break',
      subject: 'Break',
      weekday: 1,
      startMinute: 10 * 60,
      durationMinutes: 30,
      kind: SessionKind.breakTime,
      recurring: true,
    ),
    StudySession(
      title: 'Biology review',
      subject: 'Biology',
      weekday: 1,
      startMinute: 11 * 60,
      durationMinutes: 60,
      kind: SessionKind.study,
    ),
    StudySession(
      title: 'Lunch & free time',
      subject: 'Personal',
      weekday: 1,
      startMinute: 12 * 60,
      durationMinutes: 60,
      kind: SessionKind.freeTime,
      recurring: true,
    ),
    StudySession(
      title: 'History reading',
      subject: 'World History',
      weekday: 2,
      startMinute: 14 * 60,
      durationMinutes: 90,
      kind: SessionKind.study,
      recurring: true,
    ),
    StudySession(
      title: 'Short break',
      subject: 'Break',
      weekday: 2,
      startMinute: 15 * 60 + 30,
      durationMinutes: 30,
      kind: SessionKind.breakTime,
    ),
    StudySession(
      title: 'Physics practice',
      subject: 'Physics',
      weekday: 4,
      startMinute: 10 * 60,
      durationMinutes: 60,
      kind: SessionKind.study,
      recurring: true,
    ),
  ];

  @override
  Widget build(BuildContext context) => MinHeightScroll(
    minHeight: 620,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _heading(),
        const SizedBox(height: 20),
        _toolbar(),
        const SizedBox(height: 18),
        Expanded(child: _viewBody()),
      ],
    ),
  );

  Widget _heading() => ResponsivePageHeader(
    title: 'Smart study timetable',
    subtitle: 'Plan focused time, breaks, and breathing room.',
    action: FilledButton.icon(
      onPressed: _rebalance,
      icon: const Icon(Icons.auto_awesome, size: 17),
      label: const Text('Adjust schedule'),
    ),
  );

  Widget _toolbar() => LayoutBuilder(
    builder: (context, constraints) {
      final selector = SegmentedButton<TimetableView>(
        segments: const [
          ButtonSegment(value: TimetableView.day, label: Text('Day')),
          ButtonSegment(value: TimetableView.week, label: Text('Week')),
          ButtonSegment(value: TimetableView.month, label: Text('Month')),
        ],
        selected: {view},
        onSelectionChanged: (selection) =>
            setState(() => view = selection.first),
        showSelectedIcon: false,
      );
      if (constraints.maxWidth < 600) {
        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: selector,
                  ),
                ),
                const SizedBox(width: 6),
                IconButton.filledTonal(
                  onPressed: _addSession,
                  icon: const Icon(Icons.add, size: 17),
                  tooltip: 'Add session',
                ),
              ],
            ),
            Row(
              children: [
                IconButton(
                  onPressed: _previous,
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      _compactRangeLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ink,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _next,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ],
        );
      }
      return Row(
        children: [
          selector,
          const Spacer(),
          IconButton(
            onPressed: _previous,
            icon: const Icon(Icons.chevron_left),
          ),
          Text(
            _rangeLabel,
            style: const TextStyle(
              color: ink,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
          IconButton(onPressed: _next, icon: const Icon(Icons.chevron_right)),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: _addSession,
            icon: const Icon(Icons.add, size: 17),
            label: const Text('Add session'),
          ),
        ],
      );
    },
  );

  String get _compactRangeLabel => view == TimetableView.month
      ? '${month.month}/${month.year}'
      : view == TimetableView.day
      ? '${_weekdayShort(selectedWeekday)} · ${DateTime.now().month}/${DateTime.now().day}'
      : 'This week';

  String get _rangeLabel => view == TimetableView.month
      ? '${_monthName(month.month)} ${month.year}'
      : view == TimetableView.day
      ? '${_weekdayName(selectedWeekday)} · ${_monthName(DateTime.now().month)} ${DateTime.now().day}'
      : 'This week';

  Widget _viewBody() => switch (view) {
    TimetableView.day => _dayView(),
    TimetableView.week => _weekView(),
    TimetableView.month => _monthView(),
  };

  Widget _dayView() => _timeGrid([selectedWeekday], compact: false);

  Widget _weekView() => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: SizedBox(
      width: 1000,
      child: _timeGrid(List.generate(7, (i) => i + 1), compact: true),
    ),
  );

  Widget _timeGrid(List<int> weekdays, {required bool compact}) {
    const firstHour = 8;
    const hours = 13;
    final width = compact ? 128.0 : 720.0;
    return Container(
      decoration: _cardDecoration(),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SizedBox(
            height: 55,
            child: Row(
              children: [
                SizedBox(width: 62),
                ...weekdays.map(
                  (day) => Expanded(
                    child: Center(
                      child: Text(
                        '${_weekdayShort(day)}  ${_dateForWeekday(day).day}',
                        style: TextStyle(
                          color: day == selectedWeekday ? green : muted,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: List.generate(hours, (index) {
                  final minute = (firstHour + index) * 60;
                  return SizedBox(
                    height: 76,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          width: 62,
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 5),
                              child: Text(
                                _clock(minute),
                                style: const TextStyle(
                                  color: muted,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),
                        ),
                        ...weekdays.map(
                          (day) => Expanded(
                            child: DragTarget<StudySession>(
                              onAcceptWithDetails: (details) =>
                                  _moveSession(details.data, day, minute),
                              builder: (context, candidates, rejected) =>
                                  Container(
                                    width: width / weekdays.length,
                                    decoration: BoxDecoration(
                                      color: candidates.isNotEmpty
                                          ? const Color(0xFFE8F4ED)
                                          : Colors.transparent,
                                      border: Border(
                                        left: BorderSide(
                                          color: const Color(0xFFEDEFEB)
                                              .withValues(alpha: .8),
                                        ),
                                        top: const BorderSide(
                                          color: Color(0xFFEDEFEB),
                                        ),
                                      ),
                                    ),
                                    child: _sessionAt(day, minute),
                                  ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sessionAt(int day, int minute) {
    final session = sessions
        .where(
          (s) =>
              s.weekday == day &&
              s.startMinute >= minute &&
              s.startMinute < minute + 60,
        )
        .firstOrNull;
    if (session == null) return const SizedBox.expand();
    return Padding(
      padding: const EdgeInsets.all(4),
      child: Draggable<StudySession>(
        data: session,
        feedback: Material(
          color: Colors.transparent,
          child: SizedBox(
            width: 140,
            child: _sessionCard(session, faded: true),
          ),
        ),
        childWhenDragging: Opacity(opacity: .2, child: _sessionCard(session)),
        child: _sessionCard(session),
      ),
    );
  }

  Widget _sessionCard(StudySession session, {bool faded = false}) => Container(
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: session.color.withValues(alpha: faded ? .85 : .13),
      borderRadius: BorderRadius.circular(9),
      border: Border(left: BorderSide(color: session.color, width: 3)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            session.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: ink,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 3),
        Flexible(
          child: Text(
            session.kind == SessionKind.study
                ? session.subject
                : _kindLabel(session.kind),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: muted, fontSize: 9),
          ),
        ),
        if (session.recurring)
          const Padding(
            padding: EdgeInsets.only(top: 3),
            child: Icon(Icons.repeat, size: 11, color: green),
          ),
      ],
    ),
  );

  Widget _monthView() {
    final first = DateTime(month.year, month.month, 1);
    final count = DateTime(month.year, month.month + 1, 0).day;
    final offset = first.weekday - 1;
    final cells = ((offset + count + 6) ~/ 7) * 7;
    return Container(
      decoration: _cardDecoration(),
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
                .map(
                  (d) => Expanded(
                    child: Center(
                      child: Text(
                        d,
                        style: const TextStyle(
                          color: muted,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: GridView.builder(
              itemCount: cells,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                childAspectRatio: 1.35,
              ),
              itemBuilder: (context, index) {
                final dayNumber = index - offset + 1;
                if (dayNumber < 1 || dayNumber > count) {
                  return const SizedBox.shrink();
                }
                final weekday = (index % 7) + 1;
                final daySessions = sessions
                    .where((s) => s.weekday == weekday)
                    .toList();
                return InkWell(
                  onTap: () => setState(() {
                    selectedWeekday = weekday;
                    view = TimetableView.day;
                  }),
                  child: Container(
                    margin: const EdgeInsets.all(3),
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFEDEFEB)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$dayNumber',
                          style: const TextStyle(
                            color: ink,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        ...daySessions
                            .take(2)
                            .map(
                              (s) => Container(
                                margin: const EdgeInsets.only(bottom: 3),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: s.color.withValues(alpha: .15),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  s.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 8,
                                    color: ink,
                                  ),
                                ),
                              ),
                            ),
                        if (daySessions.length > 2)
                          Text(
                            '+${daySessions.length - 2} more',
                            style: const TextStyle(color: muted, fontSize: 8),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _moveSession(StudySession session, int weekday, int minute) =>
      setState(() {
        session.weekday = weekday;
        session.startMinute = minute;
      });

  Future<void> _addSession() async {
    final title = TextEditingController();
    final subject = TextEditingController();
    var kind = SessionKind.study;
    var day = selectedWeekday;
    var start = 9 * 60;
    var duration = 60;
    var recurring = false;
    final result = await showDialog<StudySession>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: const Text('Add to timetable'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: title,
                  decoration: const InputDecoration(
                    labelText: 'Session name',
                    hintText: 'e.g. Chemistry revision',
                  ),
                ),
                TextField(
                  controller: subject,
                  decoration: const InputDecoration(
                    labelText: 'Subject or note',
                    hintText: 'e.g. Chemistry',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<SessionKind>(
                  isExpanded: true,
                  initialValue: kind,
                  decoration: const InputDecoration(labelText: 'Time type'),
                  items: SessionKind.values
                      .map(
                        (v) => DropdownMenuItem(
                          value: v,
                          child: Text(_kindLabel(v)),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => refresh(() => kind = v ?? kind),
                ),
                DropdownButtonFormField<int>(
                  isExpanded: true,
                  initialValue: day,
                  decoration: const InputDecoration(labelText: 'Day'),
                  items: List.generate(
                    7,
                    (i) => DropdownMenuItem(
                      value: i + 1,
                      child: Text(_weekdayName(i + 1)),
                    ),
                  ).toList(),
                  onChanged: (v) => refresh(() => day = v ?? day),
                ),
                DropdownButtonFormField<int>(
                  isExpanded: true,
                  initialValue: start,
                  decoration: const InputDecoration(labelText: 'Start time'),
                  items: List.generate(15, (i) => 6 * 60 + i * 60)
                      .map(
                        (v) =>
                            DropdownMenuItem(value: v, child: Text(_clock(v))),
                      )
                      .toList(),
                  onChanged: (v) => refresh(() => start = v ?? start),
                ),
                DropdownButtonFormField<int>(
                  isExpanded: true,
                  initialValue: duration,
                  decoration: const InputDecoration(labelText: 'Duration'),
                  items: const [30, 45, 60, 90, 120]
                      .map(
                        (v) => DropdownMenuItem(
                          value: v,
                          child: Text('$v minutes'),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => refresh(() => duration = v ?? duration),
                ),
                CheckboxListTile(
                  value: recurring,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Repeat every week'),
                  onChanged: (v) => refresh(() => recurring = v ?? false),
                ),
              ],
            ),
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
                  StudySession(
                    title: title.text.trim(),
                    subject: subject.text.trim(),
                    weekday: day,
                    startMinute: start,
                    durationMinutes: duration,
                    kind: kind,
                    recurring: recurring,
                  ),
                );
              },
              child: const Text('Add session'),
            ),
          ],
        ),
      ),
    );
    disposeAfterDialog([title, subject]);
    if (result != null && mounted) setState(() => sessions.add(result));
  }

  void _rebalance() {
    final fixed = sessions.where((s) => s.kind != SessionKind.study).toList();
    final studies = sessions.where((s) => s.kind == SessionKind.study).toList()
      ..sort((a, b) => a.startMinute.compareTo(b.startMinute));
    for (final study in studies) {
      var candidate = 8 * 60;
      while (fixed.any(
            (f) =>
                f.weekday == study.weekday &&
                candidate < f.startMinute + f.durationMinutes &&
                candidate + study.durationMinutes > f.startMinute,
          ) ||
          studies.any(
            (other) =>
                other != study &&
                other.weekday == study.weekday &&
                candidate < other.startMinute + other.durationMinutes &&
                candidate + study.durationMinutes > other.startMinute,
          )) {
        candidate += 30;
        if (candidate > 19 * 60) break;
      }
      if (candidate <= 19 * 60) study.startMinute = candidate;
    }
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Study blocks were fitted around your saved breaks and free time.',
        ),
      ),
    );
  }

  void _previous() => setState(() {
    if (view == TimetableView.month) {
      month = DateTime(month.year, month.month - 1);
    } else {
      selectedWeekday = selectedWeekday == 1 ? 7 : selectedWeekday - 1;
    }
  });
  void _next() => setState(() {
    if (view == TimetableView.month) {
      month = DateTime(month.year, month.month + 1);
    } else {
      selectedWeekday = selectedWeekday == 7 ? 1 : selectedWeekday + 1;
    }
  });

  DateTime _dateForWeekday(int day) =>
      DateTime.now().add(Duration(days: day - DateTime.now().weekday));
  String _clock(int minute) =>
      '${(minute ~/ 60).toString().padLeft(2, '0')}:${(minute % 60).toString().padLeft(2, '0')}';
  String _weekdayName(int day) => const [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ][day - 1];
  String _weekdayShort(int day) =>
      const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][day - 1];
  String _monthName(int month) => const [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ][month - 1];
  String _kindLabel(SessionKind kind) => switch (kind) {
    SessionKind.study => 'Study',
    SessionKind.breakTime => 'Break',
    SessionKind.freeTime => 'Free time',
  };
  BoxDecoration _cardDecoration() => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(17),
    border: Border.all(color: const Color(0xFFEDEFEB)),
  );
}
