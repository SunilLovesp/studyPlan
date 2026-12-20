import 'package:flutter/material.dart';

import '../widgets/responsive_page_header.dart';

import '../theme/app_theme.dart';
import '../widgets/dialog_helpers.dart';

enum GoalPeriod { daily, weekly, monthly }

class StudyGoal {
  StudyGoal({
    required this.title,
    required this.period,
    required this.target,
    this.progress = 0,
  });
  final String title;
  final GoalPeriod period;
  final int target;
  int progress;
}

class GoalsPage extends StatefulWidget {
  const GoalsPage({super.key});
  @override
  State<GoalsPage> createState() => _GoalsPageState();
}

class _GoalsPageState extends State<GoalsPage> {
  final goals = <StudyGoal>[];
  final milestoneDone = <String, bool>{};
  int messageIndex = 0;
  double? academicTarget;
  double? currentGpa;
  int streak = 0;
  static const messages = [
    'Progress is built one focused session at a time.',
    'You don’t need a perfect day. Just take the next step.',
    'Every small review makes the next one easier.',
    'Your effort today is an investment in future you.',
  ];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1060),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _heading(),
            const SizedBox(height: 18),
            _motivationCard(),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 760) {
                  return Column(
                    children: [
                      _goalsCard(),
                      const SizedBox(height: 16),
                      _academicCard(),
                      const SizedBox(height: 16),
                      _badgesCard(),
                      const SizedBox(height: 16),
                      _milestonesCard(),
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 6,
                      child: Column(
                        children: [
                          _goalsCard(),
                          const SizedBox(height: 16),
                          _milestonesCard(),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 4,
                      child: Column(
                        children: [
                          _academicCard(),
                          const SizedBox(height: 16),
                          _badgesCard(),
                        ],
                      ),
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

  Widget _heading() => ResponsivePageHeader(
    title: 'Goals & motivation',
    subtitle: 'Make your ambitions visible and celebrate the steps.',
    action: FilledButton.icon(
      onPressed: _addGoal,
      icon: const Icon(Icons.add, size: 17),
      label: const Text('Set a goal'),
    ),
  );

  Widget _motivationCard() => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: const Color(0xFF1E4037),
      borderRadius: BorderRadius.circular(19),
    ),
    child: Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .12),
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(Icons.wb_sunny_outlined, color: Color(0xFFAED8C2)),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'A note for today',
                style: TextStyle(
                  color: Color(0xFFAED8C2),
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: .7,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                messages[messageIndex],
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => setState(
            () => messageIndex = (messageIndex + 1) % messages.length,
          ),
          tooltip: 'Another message',
          icon: const Icon(Icons.refresh_rounded, color: Colors.white),
        ),
      ],
    ),
  );

  Widget _goalsCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Your goals',
          style: TextStyle(
            color: ink,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        if (goals.isEmpty)
          const Text(
            'No goals yet — tap Set a goal to add one.',
            style: TextStyle(color: muted, fontSize: 11),
          ),
        ...goals.map(_goalRow),
      ],
    ),
  );

  Widget _goalRow(StudyGoal goal) {
    final done = goal.progress >= goal.target;
    final ratio = (goal.progress / goal.target).clamp(0.0, 1.0);
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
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
                  goal.title,
                  style: const TextStyle(
                    color: ink,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _periodTag(goal.period),
            ],
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: LinearProgressIndicator(
                    value: ratio,
                    minHeight: 6,
                    color: done ? const Color(0xFFD9A843) : green,
                    backgroundColor: const Color(0xFFE8ECE8),
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Text(
                '${goal.progress}/${goal.target}',
                style: const TextStyle(
                  color: muted,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Row(
            children: [
              Text(
                done
                    ? 'Goal achieved!'
                    : '${goal.target - goal.progress} to go',
                style: TextStyle(
                  color: done ? const Color(0xFFB18425) : muted,
                  fontSize: 9,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () => setState(() => goal.progress++),
                visualDensity: VisualDensity.compact,
                tooltip: 'Log progress',
                icon: const Icon(
                  Icons.add_circle_outline,
                  size: 18,
                  color: green,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _academicCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Academic target',
          style: TextStyle(
            color: ink,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Personal GPA goal',
          style: TextStyle(color: muted, fontSize: 10),
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              currentGpa?.toStringAsFixed(1) ?? '–',
              style: const TextStyle(
                color: ink,
                fontSize: 32,
                fontWeight: FontWeight.w800,
              ),
            ),
            const Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: 6),
                child: Text(
                  ' / 4.0 GPA',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: muted, fontSize: 10),
                ),
              ),
            ),
            IconButton(
              onPressed: _editAcademicTarget,
              tooltip: 'Edit GPA',
              icon: const Icon(Icons.edit_outlined, color: muted, size: 17),
            ),
          ],
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: _gpaProgress,
            minHeight: 7,
            color: green,
            backgroundColor: const Color(0xFFE8ECE8),
          ),
        ),
        const SizedBox(height: 8),
        Text(_gpaStatus, style: const TextStyle(color: muted, fontSize: 9)),
        const Divider(height: 22),
        Row(
          children: [
            const Icon(
              Icons.local_fire_department_outlined,
              color: Color(0xFFD98A61),
              size: 19,
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                '$streak-day study streak',
                style: const TextStyle(
                  color: ink,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton(
              onPressed: () => setState(() => streak++),
              child: const Text('Log today'),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _badgesCard() {
    final achieved = goals.where((goal) => goal.progress >= goal.target).length;
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Achievements',
            style: TextStyle(
              color: ink,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          _badgeRow(
            'First steps',
            'Complete your first goal',
            achieved >= 1,
            Icons.flag_rounded,
          ),
          _badgeRow(
            'On a roll',
            'Reach a 5-day streak',
            streak >= 5,
            Icons.local_fire_department_rounded,
          ),
          _badgeRow(
            'Goal getter',
            'Complete 3 study goals',
            achieved >= 3,
            Icons.emoji_events_rounded,
          ),
        ],
      ),
    );
  }

  Widget _badgeRow(
    String name,
    String description,
    bool earned,
    IconData icon,
  ) => Opacity(
    opacity: earned ? 1 : .48,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: earned
                ? const Color(0xFFFFF3D4)
                : const Color(0xFFF1F4F1),
            child: Icon(
              icon,
              size: 16,
              color: earned ? const Color(0xFFC18C24) : muted,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: ink,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  description,
                  style: const TextStyle(color: muted, fontSize: 9),
                ),
              ],
            ),
          ),
          Icon(
            earned ? Icons.check_circle : Icons.lock_outline,
            size: 15,
            color: earned ? green : muted,
          ),
        ],
      ),
    ),
  );

  Widget _milestonesCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Long-term milestones',
                style: TextStyle(
                  color: ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: _addMilestone,
              icon: const Icon(Icons.add, size: 15),
              label: const Text('Add'),
            ),
          ],
        ),
        const SizedBox(height: 7),
        if (milestoneDone.isEmpty)
          const Text(
            'No milestones yet — tap Add to plan a bigger step.',
            style: TextStyle(color: muted, fontSize: 10),
          ),
        ...milestoneDone.entries.map(
          (entry) => CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            value: entry.value,
            activeColor: green,
            title: Text(
              entry.key,
              style: TextStyle(
                color: entry.value ? muted : ink,
                fontSize: 10,
                decoration: entry.value ? TextDecoration.lineThrough : null,
              ),
            ),
            onChanged: (value) =>
                setState(() => milestoneDone[entry.key] = value ?? false),
          ),
        ),
      ],
    ),
  );

  Future<void> _addGoal() async {
    final title = TextEditingController();
    var period = GoalPeriod.weekly;
    var target = 5;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: const Text('Set a study goal'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: title,
                decoration: const InputDecoration(labelText: 'Goal name'),
              ),
              DropdownButtonFormField<GoalPeriod>(
                isExpanded: true,
                initialValue: period,
                decoration: const InputDecoration(labelText: 'Period'),
                items: GoalPeriod.values
                    .map(
                      (value) => DropdownMenuItem(
                        value: value,
                        child: Text(_periodName(value)),
                      ),
                    )
                    .toList(),
                onChanged: (value) => refresh(() => period = value ?? period),
              ),
              TextField(
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Target count'),
                onChanged: (value) => target = int.tryParse(value) ?? target,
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
                setState(
                  () => goals.add(
                    StudyGoal(
                      title: title.text.trim(),
                      period: period,
                      target: target > 0 ? target : 1,
                    ),
                  ),
                );
                Navigator.pop(dialogContext);
              },
              child: const Text('Save goal'),
            ),
          ],
        ),
      ),
    );
    disposeAfterDialog([title]);
  }

  double get _gpaProgress {
    final current = currentGpa;
    final target = academicTarget;
    if (current == null || target == null || target <= 0) return 0;
    return (current / target).clamp(0.0, 1.0);
  }

  String get _gpaStatus {
    final current = currentGpa;
    final target = academicTarget;
    if (current == null && target == null) {
      return 'Tap edit to add your current GPA and target.';
    }
    if (target == null) return 'Tap edit to set a target GPA.';
    if (current == null) {
      return 'Target: ${target.toStringAsFixed(1)} · add your current GPA';
    }
    return 'Target: ${target.toStringAsFixed(1)} · ${(target - current).clamp(0, 4).toStringAsFixed(1)} points to target';
  }

  Future<void> _editAcademicTarget() async {
    final current = TextEditingController(
      text: currentGpa?.toStringAsFixed(1) ?? '',
    );
    final target = TextEditingController(
      text: academicTarget?.toStringAsFixed(1) ?? '',
    );
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Academic target'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: current,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(labelText: 'Current GPA (0–4)'),
            ),
            TextField(
              controller: target,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(labelText: 'Target GPA (0–4)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    final currentValue = double.tryParse(current.text.trim());
    final targetValue = double.tryParse(target.text.trim());
    disposeAfterDialog([current, target]);
    if (saved != true || !mounted) return;
    setState(() {
      if (currentValue != null && currentValue >= 0 && currentValue <= 4) {
        currentGpa = currentValue;
      }
      if (targetValue != null && targetValue > 0 && targetValue <= 4) {
        academicTarget = targetValue;
      }
    });
  }

  Future<void> _addMilestone() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add a milestone'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Milestone',
            hintText: 'e.g. Finish lab report',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    disposeAfterDialog([controller]);
    if (name != null && name.isNotEmpty && mounted) {
      setState(() => milestoneDone.putIfAbsent(name, () => false));
    }
  }

  Widget _periodTag(GoalPeriod period) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
    decoration: BoxDecoration(
      color: const Color(0xFFEAF4EF),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      _periodName(period),
      style: const TextStyle(
        color: green,
        fontSize: 8,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
  String _periodName(GoalPeriod period) => switch (period) {
    GoalPeriod.daily => 'DAILY',
    GoalPeriod.weekly => 'WEEKLY',
    GoalPeriod.monthly => 'MONTHLY',
  };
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
