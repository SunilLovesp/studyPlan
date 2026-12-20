import 'dart:async';

import 'package:flutter/material.dart';

import '../widgets/responsive_page_header.dart';

import '../models/planner_task.dart';
import '../theme/app_theme.dart';
import '../widgets/dialog_helpers.dart';

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({required this.tasks, super.key});
  final List<PlannerTask> tasks;

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  final Map<String, bool> goals = {};

  /// Minutes studied over the last 7 days; index 6 is today.
  final List<int> weeklyMinutes = List.filled(7, 0);
  Timer? timer;
  int focusSeconds = 0;
  bool isTracking = false;

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  int get completed =>
      widget.tasks.where((task) => task.status == TaskStatus.completed).length;
  double get completionRate =>
      widget.tasks.isEmpty ? 0 : completed / widget.tasks.length;
  int get totalMinutes =>
      weeklyMinutes.fold(0, (sum, value) => sum + value) + focusSeconds ~/ 60;
  int get achievedGoals => goals.values.where((goal) => goal).length;

  /// Minutes per day including the session currently being timed.
  List<int> get _dailyMinutes => [
    for (var i = 0; i < 7; i++)
      weeklyMinutes[i] + (i == 6 ? focusSeconds ~/ 60 : 0),
  ];

  /// Consecutive days with study time, ending today (or yesterday if today
  /// has no study logged yet).
  int get streak {
    final days = _dailyMinutes;
    var i = days[6] > 0 ? 6 : 5;
    var count = 0;
    while (i >= 0 && days[i] > 0) {
      count++;
      i--;
    }
    return count;
  }

  String get _streakLabel => '$streak ${streak == 1 ? 'day' : 'days'}';

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1060),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(),
            const SizedBox(height: 20),
            LayoutBuilder(
              builder: (context, constraints) => Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _statCard(
                    'Study this week',
                    '${(totalMinutes / 60).toStringAsFixed(1)}h',
                    Icons.schedule_rounded,
                    green,
                    _statWidth(constraints.maxWidth),
                  ),
                  _statCard(
                    'Assignments complete',
                    '${(completionRate * 100).round()}%',
                    Icons.task_alt_rounded,
                    const Color(0xFF6986CB),
                    _statWidth(constraints.maxWidth),
                  ),
                  _statCard(
                    'Study streak',
                    _streakLabel,
                    Icons.local_fire_department_outlined,
                    const Color(0xFFD98A61),
                    _statWidth(constraints.maxWidth),
                  ),
                  _statCard(
                    'Goals achieved',
                    '$achievedGoals/${goals.length}',
                    Icons.flag_outlined,
                    const Color(0xFF9B7CC6),
                    _statWidth(constraints.maxWidth),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 760) {
                  return Column(
                    children: [
                      _weeklyCard(),
                      const SizedBox(height: 16),
                      _focusCard(),
                      const SizedBox(height: 16),
                      _subjectCard(),
                      const SizedBox(height: 16),
                      _goalsCard(),
                    ],
                  );
                }
                return Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 6, child: _weeklyCard()),
                        const SizedBox(width: 16),
                        Expanded(flex: 4, child: _focusCard()),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _subjectCard()),
                        const SizedBox(width: 16),
                        Expanded(child: _goalsCard()),
                      ],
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

  Widget _header() => ResponsivePageHeader(
    title: 'Progress & insights',
    subtitle: 'See your effort, celebrate consistency, and keep improving.',
    action: OutlinedButton.icon(
      onPressed: () => setState(() {}),
      icon: const Icon(Icons.calendar_today_outlined, size: 15),
      label: const Text('This week'),
    ),
  );

  /// Four tiles per row on wide layouts, two on phones, one on tiny screens.
  double _statWidth(double max) {
    if (max >= 520) return (max - 36) / 4;
    if (max >= 260) return (max - 12) / 2;
    return max;
  }

  Widget _statCard(
    String label,
    String value,
    IconData icon,
    Color color,
    double width,
  ) => SizedBox(
    width: width,
    child: _card(
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: ink,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  label,
                  maxLines: 2,
                  style: const TextStyle(color: muted, fontSize: 9),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _weeklyCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Weekly study hours',
          style: TextStyle(
            color: ink,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Time spent in focused sessions',
          style: TextStyle(color: muted, fontSize: 10),
        ),
        if (totalMinutes == 0)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              'No study time logged yet — start a focus session to fill this chart.',
              style: TextStyle(color: muted, fontSize: 10),
            ),
          ),
        const SizedBox(height: 18),
        SizedBox(
          height: 150,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: List.generate(7, (i) {
              final daily = _dailyMinutes;
              final maxValue = daily
                  .fold<int>(0, (a, b) => a > b ? a : b)
                  .clamp(1, 10000);
              final value = daily[i];
              final fraction = (value / maxValue).clamp(0.05, 1.0);
              final day = DateTime.now().subtract(Duration(days: 6 - i));
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        '${(value / 60).toStringAsFixed(value >= 60 ? 1 : 0)}h',
                        style: const TextStyle(color: muted, fontSize: 9),
                      ),
                      const SizedBox(height: 5),
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: FractionallySizedBox(
                            heightFactor: fraction.toDouble(),
                            widthFactor: 1,
                            child: Container(
                              decoration: BoxDecoration(
                                color: i == 6 ? green : const Color(0xFFB9D8C8),
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        const ['M', 'T', 'W', 'T', 'F', 'S', 'S'][day.weekday -
                            1],
                        style: const TextStyle(color: muted, fontSize: 9),
                      ),
                      Text(
                        '${day.day}',
                        style: const TextStyle(color: muted, fontSize: 8),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    ),
  );

  Widget _focusCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Focus timer',
                style: TextStyle(
                  color: ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Icon(Icons.timer_outlined, color: green),
          ],
        ),
        const SizedBox(height: 18),
        Center(
          child: Text(
            _formatDuration(focusSeconds),
            style: const TextStyle(
              color: ink,
              fontSize: 35,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: Text(
            isTracking
                ? 'Session in progress'
                : 'Track a focused study session',
            style: const TextStyle(color: muted, fontSize: 10),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _toggleTimer,
            icon: Icon(
              isTracking ? Icons.stop_rounded : Icons.play_arrow_rounded,
            ),
            label: Text(isTracking ? 'Finish session' : 'Start focus session'),
          ),
        ),
      ],
    ),
  );

  Widget _subjectCard() {
    final grouped = <String, List<PlannerTask>>{};
    for (final task in widget.tasks) {
      (grouped[task.course] ??= []).add(task);
    }
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Subject performance',
            style: TextStyle(
              color: ink,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Assignment completion by course',
            style: TextStyle(color: muted, fontSize: 10),
          ),
          const SizedBox(height: 12),
          if (grouped.isEmpty)
            const Text(
              'Add assignments to see course progress.',
              style: TextStyle(color: muted, fontSize: 11),
            ),
          ...grouped.entries.map((entry) {
            final count = entry.value
                .where((task) => task.status == TaskStatus.completed)
                .length;
            final ratio = count / entry.value.length;
            return Padding(
              padding: const EdgeInsets.only(top: 11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          entry.key,
                          style: const TextStyle(
                            color: ink,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '$count/${entry.value.length} done',
                        style: const TextStyle(color: muted, fontSize: 9),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 6,
                      backgroundColor: const Color(0xFFEDF0EC),
                      color: green,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _goalsCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Weekly goals',
                style: TextStyle(
                  color: ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: _addGoal,
              icon: const Icon(Icons.add, size: 15),
              label: const Text('Add'),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Build consistency with small targets.',
          style: TextStyle(color: muted, fontSize: 10),
        ),
        if (goals.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 10),
            child: Text(
              'No weekly goals yet — tap Add to set one.',
              style: TextStyle(color: muted, fontSize: 11),
            ),
          ),
        ...goals.entries.map(
          (entry) => CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            value: entry.value,
            activeColor: green,
            title: Text(
              entry.key,
              style: TextStyle(
                color: entry.value ? muted : ink,
                fontSize: 11,
                decoration: entry.value ? TextDecoration.lineThrough : null,
              ),
            ),
            onChanged: (value) =>
                setState(() => goals[entry.key] = value ?? false),
          ),
        ),
        const Divider(height: 18),
        Row(
          children: [
            const Icon(
              Icons.local_fire_department,
              color: Color(0xFFD98A61),
              size: 18,
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                '$streak day study streak',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: ink,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            _streakDots(),
          ],
        ),
      ],
    ),
  );

  Widget _streakDots() {
    final daily = _dailyMinutes;
    return Row(
      children: List.generate(
        7,
        (i) => Container(
          margin: const EdgeInsets.only(left: 3),
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: daily[i] > 0
                ? const Color(0xFFD98A61)
                : const Color(0xFFE8ECE8),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }

  Widget _card({required Widget child}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(17),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: const Color(0xFFEDEFEB)),
    ),
    child: Material(type: MaterialType.transparency, child: child),
  );
  String _formatDuration(int seconds) =>
      '${(seconds ~/ 3600).toString().padLeft(2, '0')}:${((seconds ~/ 60) % 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';

  void _toggleTimer() {
    if (isTracking) {
      timer?.cancel();
      setState(() {
        isTracking = false;
        weeklyMinutes[6] += focusSeconds ~/ 60;
        focusSeconds = 0;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Focus session added to today’s study time.'),
        ),
      );
    } else {
      setState(() => isTracking = true);
      timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => focusSeconds++);
      });
    }
  }

  Future<void> _addGoal() async {
    final controller = TextEditingController();
    final goal = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add a weekly goal'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'e.g. Review flashcards twice',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Add goal'),
          ),
        ],
      ),
    );
    disposeAfterDialog([controller]);
    if (goal != null && goal.isNotEmpty && mounted) {
      setState(() {
        goals[goal] = false;
      });
    }
  }
}
