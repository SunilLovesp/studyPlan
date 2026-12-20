import 'package:flutter/material.dart';

import '../widgets/responsive_page_header.dart';

import '../models/planner_task.dart';
import '../theme/app_theme.dart';

class SmartPlannerPage extends StatefulWidget {
  const SmartPlannerPage({required this.tasks, super.key});
  final List<PlannerTask> tasks;
  @override
  State<SmartPlannerPage> createState() => _SmartPlannerPageState();
}

class _SmartPlannerPageState extends State<SmartPlannerPage> {
  int dailyCapacityMinutes = 180;
  int distractions = 0;
  String energyWindow = 'Morning';
  List<PlannerTask> get _openTasks => widget.tasks
      .where((task) => task.status != TaskStatus.completed)
      .toList();

  @override
  Widget build(BuildContext context) {
    final conflicts = _deadlineConflicts;
    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _heading(),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < 760) {
                    return Column(
                      children: [
                        _bufferAndConflicts(conflicts),
                        const SizedBox(height: 16),
                        _heatmap(),
                        const SizedBox(height: 16),
                        _taskTools(),
                        const SizedBox(height: 16),
                        _focusSignals(),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 6, child: _taskTools()),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 4,
                            child: _bufferAndConflicts(conflicts),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _heatmap()),
                          const SizedBox(width: 16),
                          Expanded(child: _focusSignals()),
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
  }

  Widget _heading() => ResponsivePageHeader(
    title: 'Smart workload planner',
    subtitle: 'Balance your workload and protect time for focused study.',
    action: FilledButton.icon(
      onPressed: _balanceWorkload,
      icon: const Icon(Icons.auto_awesome, size: 17),
      label: const Text('Balance workload'),
    ),
  );

  Widget _taskTools() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Task plan & effort',
                style: TextStyle(
                  color: ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: _catchUp,
              icon: const Icon(Icons.replay_rounded, size: 15),
              label: const Text('Catch up'),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Each task estimate is allocated before its buffered deadline.',
          style: TextStyle(color: muted, fontSize: 10),
        ),
        const SizedBox(height: 10),
        if (_openTasks.isEmpty)
          const Text(
            'You have no open assignments to balance.',
            style: TextStyle(color: muted, fontSize: 11),
          ),
        ..._openTasks.map(_taskRow),
      ],
    ),
  );

  Widget _taskRow(PlannerTask task) {
    final blocked = _blocked(task);
    final internalDue = task.due.subtract(Duration(days: task.bufferDays));
    final planned = task.plannedFor;
    final late = task.postponeCount >= 2;
    return Container(
      margin: const EdgeInsets.only(top: 9),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFBF8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEDEFEB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  task.title,
                  style: const TextStyle(
                    color: ink,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              _pill('${task.estimatedMinutes} min', green),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            '${task.course} · ${task.priority.name} priority',
            style: const TextStyle(color: muted, fontSize: 9),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 7,
            runSpacing: 5,
            children: [
              _pill('Submit ${_date(task.due)}', const Color(0xFF6986CB)),
              _pill('Internal ${_date(internalDue)}', const Color(0xFF9B7CC6)),
              if (planned != null) _pill('Planned ${_date(planned)}', green),
              if (blocked)
                _pill('Prerequisite pending', const Color(0xFFC86357)),
            ],
          ),
          if (task.prerequisites.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text(
                'Requires: ${task.prerequisites.join(', ')}',
                style: const TextStyle(color: muted, fontSize: 9),
              ),
            ),
          if (late)
            const Padding(
              padding: EdgeInsets.only(top: 5),
              child: Text(
                'Often postponed · try a 15-minute first step.',
                style: TextStyle(
                  color: Color(0xFFC86357),
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          Row(
            children: [
              const Spacer(),
              TextButton.icon(
                onPressed: () => _postpone(task),
                icon: const Icon(Icons.snooze, size: 14),
                label: const Text('Postpone'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bufferAndConflicts(List<List<PlannerTask>> conflicts) => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Deadline buffer system',
          style: TextStyle(
            color: ink,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Internal target dates leave room for review and unexpected delays.',
          style: TextStyle(color: muted, fontSize: 10, height: 1.4),
        ),
        const SizedBox(height: 13),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Daily study capacity',
                style: TextStyle(
                  color: ink,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            DropdownButton<int>(
              value: dailyCapacityMinutes,
              items: const [120, 180, 240, 300]
                  .map(
                    (v) => DropdownMenuItem(
                      value: v,
                      child: Text('${v ~/ 60}h / day'),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(
                () => dailyCapacityMinutes = value ?? dailyCapacityMinutes,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              color: Color(0xFFC86357),
              size: 17,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                conflicts.isEmpty
                    ? 'No close deadline clusters.'
                    : '${conflicts.length} deadline conflict${conflicts.length == 1 ? '' : 's'} detected',
                style: const TextStyle(
                  color: ink,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        ...conflicts.map(
          (group) => Padding(
            padding: const EdgeInsets.only(top: 7, left: 24),
            child: Text(
              '${_date(group.first.due)} · ${group.map((task) => task.title).join(' / ')}',
              style: const TextStyle(color: muted, fontSize: 9),
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Edit buffer days on each assignment to adjust its internal deadline.',
          style: TextStyle(color: muted, fontSize: 9),
        ),
      ],
    ),
  );

  Widget _heatmap() {
    final loads = List<int>.filled(7, 0);
    for (final task in _openTasks) {
      final date =
          task.plannedFor ?? task.due.subtract(Duration(days: task.bufferDays));
      final offset = DateTime(date.year, date.month, date.day)
          .difference(
            DateTime(
              DateTime.now().year,
              DateTime.now().month,
              DateTime.now().day,
            ),
          )
          .inDays;
      if (offset >= 0 && offset < 7) loads[offset] += task.estimatedMinutes;
    }
    final maxLoad = loads
        .fold<int>(0, (max, value) => value > max ? value : max)
        .clamp(dailyCapacityMinutes, 100000);
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Workload heatmap',
            style: TextStyle(
              color: ink,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Estimated workload across the next seven days',
            style: TextStyle(color: muted, fontSize: 10),
          ),
          const SizedBox(height: 15),
          Row(
            children: List.generate(7, (i) {
              final load = loads[i];
              final intensity = (load / maxLoad).clamp(0.0, 1.0);
              final overCapacity = load > dailyCapacityMinutes;
              final date = DateTime.now().add(Duration(days: i));
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    children: [
                      Text(
                        '${date.day}',
                        style: const TextStyle(color: muted, fontSize: 9),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        height: 56,
                        decoration: BoxDecoration(
                          color: overCapacity
                              ? const Color(0xFFC86357).withValues(alpha: .75)
                              : Color.lerp(
                                  const Color(0xFFEAF4EF),
                                  green,
                                  intensity,
                                ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            load == 0
                                ? '—'
                                : '${(load / 60).toStringAsFixed(1)}h',
                            style: TextStyle(
                              color: intensity > .5 ? Colors.white : ink,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        const ['M', 'T', 'W', 'T', 'F', 'S', 'S'][date.weekday -
                            1],
                        style: const TextStyle(color: muted, fontSize: 9),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _focusSignals() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Study signals',
          style: TextStyle(
            color: ink,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Energy window',
                style: TextStyle(
                  color: ink,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            DropdownButton<String>(
              value: energyWindow,
              items: const ['Morning', 'Afternoon', 'Evening']
                  .map(
                    (value) =>
                        DropdownMenuItem(value: value, child: Text(value)),
                  )
                  .toList(),
              onChanged: (value) =>
                  setState(() => energyWindow = value ?? energyWindow),
            ),
          ],
        ),
        Text(
          'Schedule difficult subjects in your $energyWindow focus window.',
          style: const TextStyle(color: muted, fontSize: 10),
        ),
        const SizedBox(height: 13),
        Row(
          children: [
            const Icon(
              Icons.do_not_disturb_on_outlined,
              color: Color(0xFFD98A61),
              size: 17,
            ),
            const SizedBox(width: 7),
            const Expanded(
              child: Text(
                'Distraction tracker',
                style: TextStyle(
                  color: ink,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              '$distractions interruptions',
              style: const TextStyle(color: muted, fontSize: 9),
            ),
          ],
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => setState(() => distractions++),
            icon: const Icon(Icons.add, size: 14),
            label: const Text('Log interruption'),
          ),
        ),
        const Divider(height: 20),
        const Text(
          'Automatic catch-up planner',
          style: TextStyle(
            color: ink,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Missed a study block? Rebalance remaining work before the buffered deadlines.',
          style: TextStyle(color: muted, fontSize: 9, height: 1.4),
        ),
        const SizedBox(height: 8),
        FilledButton.tonalIcon(
          onPressed: _catchUp,
          icon: const Icon(Icons.replay, size: 15),
          label: const Text('Build catch-up plan'),
        ),
      ],
    ),
  );

  List<List<PlannerTask>> get _deadlineConflicts {
    final pending = _openTasks
      ..sort((a, b) {
        final deadlineOrder = a.due.compareTo(b.due);
        return deadlineOrder != 0
            ? deadlineOrder
            : b.priority.index.compareTo(a.priority.index);
      });
    final groups = <List<PlannerTask>>[];
    for (final task in pending) {
      final match = groups
          .where(
            (group) => group.first.due.difference(task.due).inDays.abs() <= 1,
          )
          .firstOrNull;
      if (match == null) {
        groups.add([task]);
      } else {
        match.add(task);
      }
    }
    return groups.where((group) => group.length > 1).toList();
  }

  bool _blocked(PlannerTask task) => task.prerequisites.any((name) {
    final prerequisite = widget.tasks
        .where((item) => item.title == name)
        .firstOrNull;
    return prerequisite == null || prerequisite.status != TaskStatus.completed;
  });

  void _balanceWorkload() {
    final days = <DateTime, int>{};
    final pending = _openTasks
      ..sort((a, b) {
        final deadlineOrder = a.due.compareTo(b.due);
        return deadlineOrder != 0
            ? deadlineOrder
            : b.priority.index.compareTo(a.priority.index);
      });
    for (final task in pending) {
      final deadline = task.due.subtract(Duration(days: task.bufferDays));
      var date = DateTime.now();
      final prerequisiteDates = task.prerequisites
          .map(
            (name) => widget.tasks
                .where((item) => item.title == name)
                .firstOrNull
                ?.plannedFor,
          )
          .whereType<DateTime>();
      if (prerequisiteDates.isNotEmpty) {
        final latest = prerequisiteDates.reduce((a, b) => a.isAfter(b) ? a : b);
        if (!latest.isBefore(date)) date = latest.add(const Duration(days: 1));
      }
      while ((days[DateTime(date.year, date.month, date.day)] ?? 0) +
                  task.estimatedMinutes >
              dailyCapacityMinutes &&
          date.isBefore(deadline)) {
        date = date.add(const Duration(days: 1));
      }
      task.plannedFor = DateTime(date.year, date.month, date.day);
      final key = DateTime(date.year, date.month, date.day);
      days[key] = (days[key] ?? 0) + task.estimatedMinutes;
    }
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          pending.isEmpty ? 'Add tasks first, then balance your workload.' : 'Assignments distributed across available days before internal deadlines.',
        ),
      ),
    );
  }

  void _catchUp() {
    final today = DateTime.now();
    final overduePlan = _openTasks
        .where(
          (task) =>
              task.plannedFor != null &&
              task.plannedFor!.isBefore(
                DateTime(today.year, today.month, today.day),
              ),
        )
        .toList();
    for (final task in overduePlan) {
      task.plannedFor = today.add(const Duration(days: 1));
    }
    _balanceWorkload();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          overduePlan.isEmpty
              ? 'Catch-up plan refreshed around remaining work.'
              : 'Rescheduled ${overduePlan.length} missed study block${overduePlan.length == 1 ? '' : 's'} and rebalanced the week.',
        ),
      ),
    );
  }

  void _postpone(PlannerTask task) {
    setState(() {
      task.postponeCount++;
      task.plannedFor = (task.plannedFor ?? DateTime.now()).add(
        const Duration(days: 1),
      );
    });
  }

  String _date(DateTime date) => '${date.month}/${date.day}';
  Widget _pill(String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .12),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: TextStyle(color: color, fontSize: 8, fontWeight: FontWeight.w700),
    ),
  );
  Widget _card({required Widget child}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(17),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFEDEFEB)),
    ),
    child: Material(type: MaterialType.transparency, child: child),
  );
}
