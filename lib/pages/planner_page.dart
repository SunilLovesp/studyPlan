import 'package:flutter/material.dart';

import '../services/auth_helpers.dart';

import 'package:file_picker/file_picker.dart';

import '../models/planner_task.dart';
import '../theme/app_theme.dart';
import 'study_assistant_page.dart';
import 'calendar_page.dart';
import 'exam_prep_page.dart';
import 'analytics_page.dart';
import 'focus_mode_page.dart';
import 'notes_page.dart';
import 'collaboration_page.dart';
import 'online_learning_page.dart';
import 'goals_page.dart';
import 'smart_planner_page.dart';
import 'learning_lab_page.dart';
import 'life_hub_page.dart';
import 'reminders_page.dart';
import 'timetable_page.dart';
import 'student_profile_page.dart';
import '../widgets/dialog_helpers.dart';
import '../widgets/planner_task_card.dart';

class PlannerPage extends StatefulWidget {
  const PlannerPage({super.key});
  @override
  State<PlannerPage> createState() => _PlannerPageState();
}

class _PlannerPageState extends State<PlannerPage> {
  int selectedDay = DateTime.now().weekday % 7, selectedNav = 0;

  static const _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const _months = [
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
  ];

  String _longDate(DateTime d) =>
      '${_weekdays[d.weekday - 1]}, ${_months[d.month - 1]} ${d.day}, ${d.year}';

  String get _greetingWord {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  /// Sun during the day, moon at night. An icon renders identically on every
  /// platform, unlike emoji.
  Widget get _greetingIcon {
    final hour = DateTime.now().hour;
    final day = hour >= 5 && hour < 17;
    return Icon(
      day ? Icons.wb_sunny_rounded : Icons.nightlight_round,
      size: 26,
      color: day ? const Color(0xFFE5A54B) : const Color(0xFF8C7BC8),
    );
  }

  /// Sunday-to-Saturday dates for the current week.
  List<DateTime> get _currentWeek {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final sunday = today.subtract(Duration(days: today.weekday % 7));
    return List.generate(
      7,
      (i) => DateTime(sunday.year, sunday.month, sunday.day + i),
    );
  }

  String get studentName {
    if (guestMode.value) return 'Guest';
    final name = currentUserOrNull?.displayName?.trim();
    return name == null || name.isEmpty ? 'Student' : name;
  }

  String get studentInitial => studentName.characters.first.toUpperCase();

  final tasks = <PlannerTask>[
    PlannerTask(
      title: 'Problem set 04',
      course: 'Calculus II',
      due: DateTime.now().add(const Duration(days: 1)),
      kind: 'Homework',
      priority: TaskPriority.high,
      status: TaskStatus.ongoing,
      notes: 'Review the examples from lecture 6.',
      resource: '',
      color: const Color(0xFF6986CB),
    ),
    PlannerTask(
      title: 'Read chapter 8',
      course: 'World History',
      due: DateTime.now().add(const Duration(days: 2)),
      kind: 'Assignment',
      priority: TaskPriority.medium,
      status: TaskStatus.completed,
      notes: '',
      resource: '',
      color: const Color(0xFFD98A61),
    ),
    PlannerTask(
      title: 'Lab report draft',
      course: 'Biology',
      due: DateTime.now().add(const Duration(days: 3)),
      kind: 'Project',
      priority: TaskPriority.medium,
      status: TaskStatus.pending,
      notes: 'Include the observations table.',
      resource: 'https://school.example/lab-guide',
      color: const Color(0xFF56A58A),
    ),
  ];
  void saveTask(PlannerTask task, {PlannerTask? existing}) => setState(() {
    if (existing == null) {
      tasks.insert(0, task);
    } else {
      final index = tasks.indexOf(existing);
      tasks[index] = task;
    }
  });

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            if (wide) _sidebar(),
            Expanded(
              child: Column(
                children: [
                  _topBar(),
                  Expanded(
                    child: selectedNav == 2
                        ? Padding(
                            padding: _pageInsets(wide),
                            child: TimetablePage(),
                          )
                        : selectedNav == 3
                        ? Padding(
                            padding: _pageInsets(wide),
                            child: RemindersPage(),
                          )
                        : selectedNav == 4
                        ? Padding(
                            padding: _pageInsets(wide),
                            child: StudyAssistantPage(tasks: tasks),
                          )
                        : selectedNav == 5
                        ? Padding(
                            padding: _pageInsets(wide),
                            child: CalendarPage(),
                          )
                        : selectedNav == 6
                        ? Padding(
                            padding: _pageInsets(wide),
                            child: ExamPrepPage(),
                          )
                        : selectedNav == 7
                        ? Padding(
                            padding: _pageInsets(wide),
                            child: AnalyticsPage(tasks: tasks),
                          )
                        : selectedNav == 8
                        ? Padding(
                            padding: _pageInsets(wide),
                            child: FocusModePage(),
                          )
                        : selectedNav == 9
                        ? Padding(
                            padding: _pageInsets(wide),
                            child: NotesPage(),
                          )
                        : selectedNav == 10
                        ? Padding(
                            padding: _pageInsets(wide),
                            child: CollaborationPage(studentName: studentName),
                          )
                        : selectedNav == 11
                        ? Padding(
                            padding: _pageInsets(wide),
                            child: OnlineLearningPage(onImportTask: saveTask),
                          )
                        : selectedNav == 12
                        ? Padding(
                            padding: _pageInsets(wide),
                            child: GoalsPage(),
                          )
                        : selectedNav == 13
                        ? Padding(
                            padding: _pageInsets(wide),
                            child: SmartPlannerPage(tasks: tasks),
                          )
                        : selectedNav == 14
                        ? Padding(
                            padding: _pageInsets(wide),
                            child: LearningLabPage(),
                          )
                        : selectedNav == 15
                        ? Padding(
                            padding: _pageInsets(wide),
                            child: LifeHubPage(),
                          )
                        : SingleChildScrollView(
                            padding: EdgeInsets.symmetric(
                              horizontal: wide
                                  ? 44
                                  : MediaQuery.sizeOf(context).width < 400
                                  ? 14
                                  : 22,
                              vertical: 28,
                            ),
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 1120,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _greeting(),
                                    const SizedBox(height: 26),
                                    _weekStrip(),
                                    const SizedBox(height: 24),
                                    LayoutBuilder(
                                      builder: (context, box) {
                                        if (box.maxWidth <= 740) {
                                          return Column(
                                            children: [
                                              _focusCard(),
                                              const SizedBox(height: 20),
                                              _taskSection(),
                                              const SizedBox(height: 20),
                                              _scheduleCard(),
                                            ],
                                          );
                                        }
                                        return Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              flex: 6,
                                              child: Column(
                                                children: [
                                                  _focusCard(),
                                                  const SizedBox(height: 20),
                                                  _taskSection(),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 22),
                                            Expanded(
                                              flex: 4,
                                              child: _scheduleCard(),
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: selectedNav >= 4 ? 4 : selectedNav,
              onDestinationSelected: (i) {
                if (i == 4) {
                  _showMorePages();
                } else {
                  setState(() => selectedNav = i);
                }
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.grid_view_rounded),
                  label: 'Today',
                ),
                NavigationDestination(
                  icon: Icon(Icons.checklist_rounded),
                  label: 'Tasks',
                ),
                NavigationDestination(
                  icon: Icon(Icons.calendar_month_rounded),
                  label: 'Timetable',
                ),
                NavigationDestination(
                  icon: Icon(Icons.notifications_active_outlined),
                  label: 'Reminders',
                ),
                NavigationDestination(
                  icon: Icon(Icons.more_horiz_rounded),
                  label: 'More',
                ),
              ],
            ),
      floatingActionButton: selectedNav >= 2
          ? null
          : FloatingActionButton.extended(
              onPressed: _showAddTask,
              backgroundColor: ink,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Add task'),
            ),
    );
  }

  EdgeInsets _pageInsets(bool wide) {
    if (wide) return const EdgeInsets.fromLTRB(28, 24, 28, 18);
    final side = MediaQuery.sizeOf(context).width < 400 ? 14.0 : 20.0;
    return EdgeInsets.fromLTRB(side, 16, side, 12);
  }

  Widget _sidebar() => Material(
    color: Colors.white,
    child: Container(
      width: 230,
      padding: const EdgeInsets.fromLTRB(24, 28, 18, 20),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE1F1EA),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(Icons.auto_awesome, color: green, size: 19),
                ),
                const SizedBox(width: 10),
                const Flexible(
                  child: Text(
                    'studyflow',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: ink,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 48),
            const Text(
              'WORKSPACE',
              style: TextStyle(
                fontSize: 10,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w700,
                color: muted,
              ),
            ),
            const SizedBox(height: 14),
            _sideItem(Icons.grid_view_rounded, 'Today', 0),
            _sideItem(Icons.checklist_rounded, 'My tasks', 1),
            _sideItem(Icons.calendar_month_rounded, 'Timetable', 2),
            _sideItem(Icons.notifications_active_outlined, 'Reminders', 3),
            _sideItem(Icons.auto_awesome, 'AI study assistant', 4),
            _sideItem(Icons.calendar_month_outlined, 'Calendar', 5),
            _sideItem(Icons.menu_book_outlined, 'Exam preparation', 6),
            _sideItem(Icons.insights_outlined, 'Progress & analytics', 7),
            _sideItem(Icons.timer_outlined, 'Focus mode', 8),
            _sideItem(Icons.menu_book_rounded, 'Notes & resources', 9),
            _sideItem(Icons.groups_rounded, 'Study together', 10),
            _sideItem(Icons.cast_for_education_outlined, 'Online learning', 11),
            _sideItem(Icons.flag_outlined, 'Goals & motivation', 12),
            _sideItem(
              Icons.auto_awesome_motion_outlined,
              'Smart workload planner',
              13,
            ),
            _sideItem(Icons.psychology_outlined, 'Learning lab', 14),
            _sideItem(Icons.space_dashboard_outlined, 'Student life hub', 15),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F6F2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.bolt_rounded, color: green),
                  SizedBox(height: 12),
                  Text(
                    'Small steps add up.',
                    style: TextStyle(fontWeight: FontWeight.w700, color: ink),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'You’ve studied 4 days in a row.',
                    style: TextStyle(color: muted, fontSize: 12, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: Color(0xFFE7DCCB),
                  child: Text(
                    studentInitial,
                    style: const TextStyle(color: ink),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        studentName,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        'Student plan',
                        style: TextStyle(color: muted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.more_horiz, color: muted),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  Future<void> _showMorePages() async {
    final page = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'More tools',
                    style: TextStyle(
                      color: ink,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                _morePageTile(
                  context,
                  Icons.auto_awesome,
                  'AI study assistant',
                  4,
                ),
                _morePageTile(
                  context,
                  Icons.calendar_month_outlined,
                  'Calendar',
                  5,
                ),
                _morePageTile(
                  context,
                  Icons.menu_book_outlined,
                  'Exam preparation',
                  6,
                ),
                _morePageTile(
                  context,
                  Icons.insights_outlined,
                  'Progress & analytics',
                  7,
                ),
                _morePageTile(context, Icons.timer_outlined, 'Focus mode', 8),
                _morePageTile(
                  context,
                  Icons.menu_book_rounded,
                  'Notes & resources',
                  9,
                ),
                _morePageTile(
                  context,
                  Icons.groups_rounded,
                  'Study together',
                  10,
                ),
                _morePageTile(
                  context,
                  Icons.cast_for_education_outlined,
                  'Online learning',
                  11,
                ),
                _morePageTile(
                  context,
                  Icons.flag_outlined,
                  'Goals & motivation',
                  12,
                ),
                _morePageTile(
                  context,
                  Icons.auto_awesome_motion_outlined,
                  'Smart workload planner',
                  13,
                ),
                _morePageTile(
                  context,
                  Icons.psychology_outlined,
                  'Learning lab',
                  14,
                ),
                _morePageTile(
                  context,
                  Icons.space_dashboard_outlined,
                  'Student life hub',
                  15,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (page != null && mounted) setState(() => selectedNav = page);
  }

  Widget _morePageTile(
    BuildContext context,
    IconData icon,
    String title,
    int page,
  ) => ListTile(
    leading: Icon(icon, color: green),
    title: Text(title),
    trailing: const Icon(Icons.chevron_right, color: muted),
    onTap: () => Navigator.pop(context, page),
  );

  Widget _sideItem(IconData icon, String label, int index) => Padding(
    padding: const EdgeInsets.only(bottom: 5),
    child: ListTile(
      dense: true,
      selected: selectedNav == index,
      selectedTileColor: const Color(0xFFEAF4EF),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
      leading: Icon(
        icon,
        size: 19,
        color: selectedNav == index ? green : muted,
      ),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: selectedNav == index ? FontWeight.w700 : FontWeight.w500,
          color: selectedNav == index ? green : ink,
        ),
      ),
      onTap: () => setState(() => selectedNav = index),
    ),
  );

  Widget _topBar() => Container(
    height: 66,
    padding: EdgeInsets.symmetric(
      horizontal: MediaQuery.sizeOf(context).width < 400 ? 12 : 26,
    ),
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(bottom: BorderSide(color: Color(0xFFEDEFEB))),
    ),
    child: Row(
      children: [
        if (MediaQuery.sizeOf(context).width < 1000) ...[
          const Icon(Icons.auto_awesome, color: green),
          const SizedBox(width: 9),
          const Expanded(
            child: Text(
              'studyflow',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: ink,
              ),
            ),
          ),
        ] else
          Expanded(
            child: Text(
              _longDate(DateTime.now()),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: muted, fontSize: 13),
            ),
          ),
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.search_rounded, color: muted),
        ),
        Stack(
          alignment: Alignment.topRight,
          children: [
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.notifications_none_rounded, color: muted),
            ),
            Positioned(
              right: 10,
              top: 10,
              child: Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: Color(0xFFE58F65),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
        PopupMenuButton<String>(
          tooltip: 'Account',
          onSelected: (value) {
            if (value == 'profile') {
              Navigator.of(context)
                  .push(
                    MaterialPageRoute<void>(
                      builder: (_) => StudentProfilePage(tasks: tasks),
                    ),
                  )
                  .then((_) {
                    if (mounted) setState(() {});
                  });
            } else if (value == 'signOut') {
              safeSignOut();
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              enabled: false,
              child: Text(
                guestMode.value
                    ? 'Browsing as guest'
                    : currentUserOrNull?.displayName ??
                          currentUserOrNull?.phoneNumber ??
                          'Signed in',
              ),
            ),
            const PopupMenuDivider(),
            const PopupMenuItem(
              value: 'profile',
              child: Text('Student profile'),
            ),
            PopupMenuItem(
              value: 'signOut',
              child: Text(
                guestMode.value ? 'Sign in or create account' : 'Sign out',
              ),
            ),
          ],
          child: MediaQuery.sizeOf(context).width >= 1000
              ? CircleAvatar(
                  radius: 17,
                  backgroundColor: Color(0xFFE7DCCB),
                  child: Text(
                    studentInitial,
                    style: const TextStyle(color: ink),
                  ),
                )
              : const Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(Icons.account_circle_outlined, color: muted),
                ),
        ),
      ],
    ),
  );

  Widget _greeting() => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              () {
                final now = DateTime.now();
                return '${_weekdays[now.weekday - 1]}, ${_months[now.month - 1]} ${now.day}'
                    .toUpperCase();
              }(),
              style: TextStyle(
                color: green,
                fontSize: 11,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 8),
            Text.rich(
              TextSpan(
                text: '$_greetingWord, $studentName ',
                children: [
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: _greetingIcon,
                  ),
                ],
              ),
              style: const TextStyle(
                color: ink,
                fontSize: 27,
                fontWeight: FontWeight.w800,
                letterSpacing: -.7,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'A little progress today goes a long way.',
              style: TextStyle(color: muted, fontSize: 14),
            ),
          ],
        ),
      ),
      if (MediaQuery.sizeOf(context).width > 560)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            children: [
              Icon(Icons.cloud_done_outlined, size: 16, color: green),
              SizedBox(width: 7),
              Text(
                'All caught up',
                style: TextStyle(
                  color: ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
    ],
  );

  Widget _weekStrip() {
    const days = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
    final week = _currentWeek;
    bool hasTask(DateTime day) => tasks.any(
      (t) =>
          t.due.year == day.year &&
          t.due.month == day.month &&
          t.due.day == day.day,
    );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 8),
      decoration: _cardDecoration(),
      child: Row(
        children: List.generate(
          7,
          (i) => Expanded(
            child: InkWell(
              onTap: () => setState(() => selectedDay = i),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: selectedDay == i ? ink : Colors.transparent,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Column(
                  children: [
                    Text(
                      days[i],
                      style: TextStyle(
                        color: selectedDay == i ? Colors.white70 : muted,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      '${week[i].day}',
                      style: TextStyle(
                        color: selectedDay == i ? Colors.white : ink,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        color: selectedDay == i
                            ? const Color(0xFF8AD2B1)
                            : (hasTask(week[i]) ? green : Colors.transparent),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _focusCard() => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: const Color(0xFF1E4037),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.auto_awesome, size: 16, color: Color(0xFF9AD6B7)),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'YOUR DAILY FOCUS',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Color(0xFFAED8C2),
                  fontSize: 10,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Text(
                'AI PLAN',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  letterSpacing: .8,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        const Text(
          'Make room for\nwhat matters.',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            height: 1.16,
            fontWeight: FontWeight.w700,
            letterSpacing: -.4,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Three focused sessions, with breaks in between.',
          style: TextStyle(color: Color(0xFFD0E1D9), fontSize: 12),
        ),
        const SizedBox(height: 19),
        Row(
          children: [
            const Icon(
              Icons.schedule_rounded,
              color: Color(0xFF9AD6B7),
              size: 16,
            ),
            const SizedBox(width: 7),
            const Expanded(
              child: Text(
                '2h 30m planned',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: () {},
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 9,
                ),
                backgroundColor: Colors.white.withValues(alpha: .13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('View plan', style: TextStyle(fontSize: 11)),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _taskSection() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          const Expanded(
            child: Text(
              'Assignments & tasks',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: ink,
              ),
            ),
          ),
          Text(
            '${tasks.where((task) => task.status != TaskStatus.completed).length} active',
            style: const TextStyle(color: muted, fontSize: 11),
          ),
          TextButton(onPressed: _showAddTask, child: const Text('Add')),
        ],
      ),
      const SizedBox(height: 5),
      ...tasks.map(
        (task) => PlannerTaskCard(
          task: task,
          blocked: task.prerequisites.any(
            (title) =>
                tasks
                    .where((item) => item.title == title)
                    .firstOrNull
                    ?.status !=
                TaskStatus.completed,
          ),
          onEdit: () => _showAddTask(existing: task),
          onDelete: () => _deleteTask(task),
          onStatusChanged: (status) => setState(() => task.status = status),
        ),
      ),
    ],
  );

  String _statusLabel(TaskStatus status) => switch (status) {
    TaskStatus.pending => 'Pending',
    TaskStatus.ongoing => 'Ongoing',
    TaskStatus.completed => 'Completed',
  };

  Future<void> _deleteTask(PlannerTask task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete task?'),
        content: Text('“${task.title}” will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      setState(() => tasks.remove(task));
    }
  }

  Widget _scheduleCard() => Container(
    padding: const EdgeInsets.all(20),
    decoration: _cardDecoration(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Today’s schedule',
                style: TextStyle(
                  color: ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const Icon(Icons.more_horiz, color: muted),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Your day, at a glance',
          style: TextStyle(color: muted, fontSize: 11),
        ),
        const SizedBox(height: 19),
        _event(
          '09:00',
          'Lecture: Linear Algebra',
          'Room 204 · 1 hour',
          const Color(0xFF6986CB),
        ),
        _event('11:30', 'Study session', 'Calculus II · 50 min', green),
        _breakEvent(),
        _event(
          '14:00',
          'Biology lab',
          'Science building · 2 hours',
          const Color(0xFFD98A61),
        ),
        _event(
          '16:30',
          'Review & recap',
          'History · 30 min',
          const Color(0xFF9B7CC6),
        ),
        const SizedBox(height: 9),
        const Divider(color: Color(0xFFEDEFEB)),
        const SizedBox(height: 9),
        Row(
          children: [
            const Icon(Icons.calendar_today_outlined, color: green, size: 15),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Synced with Google Calendar',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: muted, fontSize: 10),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.check_circle, color: green, size: 14),
          ],
        ),
      ],
    ),
  );
  Widget _event(String time, String title, String detail, Color color) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 13),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 43,
              child: Text(
                time,
                style: const TextStyle(
                  color: muted,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Container(
              width: 3,
              height: 36,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 11),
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
                  const SizedBox(height: 4),
                  Text(
                    detail,
                    style: const TextStyle(color: muted, fontSize: 10),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
  Widget _breakEvent() => const Padding(
    padding: EdgeInsets.only(left: 43, bottom: 13),
    child: Row(
      children: [
        Icon(Icons.coffee_outlined, size: 14, color: Color(0xFFB58A50)),
        SizedBox(width: 8),
        Expanded(
          child: Text(
            '12:20  Recharge break · 20 min',
            style: TextStyle(color: muted, fontSize: 10),
          ),
        ),
      ],
    ),
  );
  BoxDecoration _cardDecoration() => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(17),
    border: Border.all(color: const Color(0xFFEDEFEB)),
  );

  Future<void> _showAddTask({PlannerTask? existing}) async {
    final title = TextEditingController(text: existing?.title ?? '');
    final course = TextEditingController(text: existing?.course ?? '');
    final notes = TextEditingController(text: existing?.notes ?? '');
    final resource = TextEditingController(text: existing?.resource ?? '');
    final estimate = TextEditingController(
      text: '${existing?.estimatedMinutes ?? 60}',
    );
    final buffer = TextEditingController(text: '${existing?.bufferDays ?? 1}');
    var prerequisites = [...?existing?.prerequisites];
    var attachments = [...?existing?.attachments];
    var kind = existing?.kind ?? 'Assignment';
    var priority = existing?.priority ?? TaskPriority.medium;
    var status = existing?.status ?? TaskStatus.pending;
    var due = existing?.due ?? DateTime.now().add(const Duration(days: 1));
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: Text(
            existing == null ? 'Add assignment or task' : 'Edit task',
          ),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: title,
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      hintText: 'e.g. Finish the lab report',
                    ),
                  ),
                  TextField(
                    controller: course,
                    decoration: const InputDecoration(
                      labelText: 'Subject or course',
                      hintText: 'e.g. Biology',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          isExpanded: true,
                          initialValue: kind,
                          decoration: const InputDecoration(labelText: 'Type'),
                          items: ['Assignment', 'Homework', 'Project']
                              .map(
                                (v) =>
                                    DropdownMenuItem(value: v, child: Text(v)),
                              )
                              .toList(),
                          onChanged: (v) => refresh(() => kind = v ?? kind),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<TaskPriority>(
                          isExpanded: true,
                          initialValue: priority,
                          decoration: const InputDecoration(
                            labelText: 'Priority',
                          ),
                          items: TaskPriority.values
                              .map(
                                (v) => DropdownMenuItem(
                                  value: v,
                                  child: Text(
                                    '${v.name[0].toUpperCase()}${v.name.substring(1)}',
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) =>
                              refresh(() => priority = v ?? priority),
                        ),
                      ),
                    ],
                  ),
                  if (existing != null)
                    DropdownButtonFormField<TaskStatus>(
                      isExpanded: true,
                      initialValue: status,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: TaskStatus.values
                          .map(
                            (v) => DropdownMenuItem(
                              value: v,
                              child: Text(_statusLabel(v)),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => refresh(() => status = v ?? status),
                    ),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: estimate,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Estimated minutes',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: buffer,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Buffer days',
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (tasks.any((task) => task != existing)) ...[
                    const SizedBox(height: 10),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Prerequisites',
                        style: TextStyle(
                          color: ink,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    ...tasks
                        .where((task) => task != existing)
                        .map(
                          (task) => CheckboxListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            value: prerequisites.contains(task.title),
                            title: Text(
                              task.title,
                              style: const TextStyle(fontSize: 11),
                            ),
                            onChanged: (value) => refresh(() {
                              if (value == true &&
                                  !prerequisites.contains(task.title)) {
                                prerequisites.add(task.title);
                              }
                              if (value == false) {
                                prerequisites.remove(task.title);
                              }
                            }),
                          ),
                        ),
                  ],
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: due,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          refresh(
                            () => due = DateTime(
                              picked.year,
                              picked.month,
                              picked.day,
                              due.hour,
                              due.minute,
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.calendar_month_outlined),
                      label: Text(
                        'Deadline: ${due.day}/${due.month}/${due.year}',
                      ),
                    ),
                  ),
                  TextField(
                    controller: notes,
                    minLines: 1,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Notes'),
                  ),
                  TextField(
                    controller: resource,
                    decoration: const InputDecoration(
                      labelText: 'File or resource link',
                      hintText: 'Paste a URL',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final files = await FilePicker.pickFiles(
                          type: FileType.custom,
                          allowedExtensions: [
                            'jpg',
                            'jpeg',
                            'png',
                            'webp',
                            'heic',
                            'pdf',
                          ],
                        );
                        if (files.isNotEmpty) {
                          final pickedAttachments = <TaskAttachment>[];
                          for (final file in files) {
                            final extension = (file.extension ?? '')
                                .toLowerCase();
                            final bytes = await file.readAsBytes();
                            if (!attachments.any(
                              (item) => item.name == file.name,
                            )) {
                              pickedAttachments.add(
                                TaskAttachment(
                                  name: file.name,
                                  extension: extension,
                                  bytes: bytes,
                                ),
                              );
                            }
                          }
                          refresh(() => attachments.addAll(pickedAttachments));
                        }
                      },
                      icon: const Icon(Icons.upload_file_outlined),
                      label: const Text('Attach photos or PDFs'),
                    ),
                  ),
                  ...attachments.map(
                    (attachment) => ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: attachment.isImage
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(5),
                              child: Image.memory(
                                attachment.bytes,
                                width: 32,
                                height: 32,
                                fit: BoxFit.cover,
                              ),
                            )
                          : const Icon(
                              Icons.picture_as_pdf_outlined,
                              color: Color(0xFFC86357),
                              size: 19,
                            ),
                      title: Text(
                        attachment.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 10),
                      ),
                      trailing: IconButton(
                        onPressed: () =>
                            refresh(() => attachments.remove(attachment)),
                        icon: const Icon(Icons.close, size: 15),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (title.text.trim().isNotEmpty) {
                  saveTask(
                    PlannerTask(
                      title: title.text.trim(),
                      course: course.text.trim().isEmpty
                          ? 'Personal'
                          : course.text.trim(),
                      due: due,
                      kind: kind,
                      priority: priority,
                      status: status,
                      notes: notes.text.trim(),
                      resource: resource.text.trim(),
                      color: existing?.color ?? const Color(0xFF9B7CC6),
                      estimatedMinutes: int.tryParse(estimate.text) ?? 60,
                      bufferDays: int.tryParse(buffer.text) ?? 1,
                      prerequisites: prerequisites,
                      postponeCount: existing?.postponeCount ?? 0,
                      plannedFor: existing?.plannedFor,
                      attachments: attachments,
                    ),
                    existing: existing,
                  );
                }
                Navigator.pop(dialogContext);
              },
              child: Text(existing == null ? 'Create task' : 'Save changes'),
            ),
          ],
        ),
      ),
    );
    disposeAfterDialog([title, course, notes, resource, estimate, buffer]);
  }
}
