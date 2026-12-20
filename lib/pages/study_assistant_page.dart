import 'package:flutter/material.dart';

import '../widgets/responsive_page_header.dart';

import '../models/planner_task.dart';
import '../theme/app_theme.dart';

class StudyAssistantPage extends StatefulWidget {
  const StudyAssistantPage({required this.tasks, super.key});
  final List<PlannerTask> tasks;

  @override
  State<StudyAssistantPage> createState() => _StudyAssistantPageState();
}

class _StudyAssistantPageState extends State<StudyAssistantPage> {
  final notesController = TextEditingController();
  double confidence = .65;
  String? summary;
  List<String> quiz = [];
  bool planGenerated = false;

  List<PlannerTask> get _rankedTasks {
    final pending = widget.tasks
        .where((task) => task.status != TaskStatus.completed)
        .toList();
    pending.sort((a, b) => _score(b).compareTo(_score(a)));
    return pending;
  }

  double _score(PlannerTask task) {
    final hours = task.due.difference(DateTime.now()).inHours;
    final urgency = hours < 0
        ? 100
        : hours < 24
        ? 70
        : hours < 72
        ? 45
        : 20;
    final priority = switch (task.priority) {
      TaskPriority.high => 30,
      TaskPriority.medium => 18,
      TaskPriority.low => 8,
    };
    return urgency + priority + (task.status == TaskStatus.ongoing ? 5 : 0);
  }

  List<List<PlannerTask>> get _conflicts {
    final groups = <DateTime, List<PlannerTask>>{};
    for (final task in widget.tasks.where(
      (task) => task.status != TaskStatus.completed,
    )) {
      final date = DateTime(task.due.year, task.due.month, task.due.day);
      (groups[date] ??= []).add(task);
    }
    return groups.values.where((group) => group.length > 1).toList();
  }

  @override
  void dispose() {
    notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1040),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(),
            const SizedBox(height: 22),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 760) {
                  return Column(
                    children: [
                      _prioritiesCard(),
                      const SizedBox(height: 18),
                      _insightsCard(),
                      const SizedBox(height: 18),
                      _notesCard(),
                    ],
                  );
                }
                return Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 6, child: _prioritiesCard()),
                        const SizedBox(width: 18),
                        Expanded(flex: 4, child: _insightsCard()),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _notesCard(),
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
    title: 'Your study assistant',
    subtitle: 'A clearer next step, built around your workload.',
    action: FilledButton.icon(
      onPressed: _generatePlan,
      icon: const Icon(Icons.auto_awesome, size: 17),
      label: const Text('Build my plan'),
    ),
  );

  Widget _prioritiesCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'What to study next',
                style: TextStyle(
                  color: ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            _badge('PRIORITIZED'),
          ],
        ),
        const SizedBox(height: 5),
        const Text(
          'Ranked using your task deadlines, status, and priority.',
          style: TextStyle(color: muted, fontSize: 11),
        ),
        const SizedBox(height: 14),
        if (_rankedTasks.isEmpty)
          const Text(
            'You’re all caught up. Add a task to get a recommendation.',
            style: TextStyle(color: muted, fontSize: 12),
          ),
        ..._rankedTasks
            .take(4)
            .toList()
            .asMap()
            .entries
            .map((entry) => _rankedRow(entry.key + 1, entry.value)),
        if (planGenerated) ...[
          const Divider(height: 24),
          const Text(
            'Suggested study plan',
            style: TextStyle(
              color: ink,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          ..._planItems(),
        ],
      ],
    ),
  );

  Widget _rankedRow(int rank, PlannerTask task) => Container(
    margin: const EdgeInsets.only(top: 8),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFFFAFBF8),
      border: Border.all(color: const Color(0xFFEDEFEB)),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        Container(
          width: 26,
          height: 26,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: rank == 1 ? const Color(0xFFEAF4EF) : Colors.white,
            shape: BoxShape.circle,
          ),
          child: Text(
            '$rank',
            style: const TextStyle(
              color: green,
              fontWeight: FontWeight.w800,
              fontSize: 11,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                task.title,
                style: const TextStyle(
                  color: ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${task.course} · ${_dueLabel(task.due)}',
                style: const TextStyle(color: muted, fontSize: 10),
              ),
            ],
          ),
        ),
        if (rank == 1) _badge('NEXT'),
      ],
    ),
  );

  Widget _insightsCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Workload check',
          style: TextStyle(
            color: ink,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 13),
        if (_rankedTasks.isEmpty)
          _insight(
            Icons.inbox_outlined,
            muted,
            'No active tasks yet',
            'Add assignments in the planner to check your workload.',
          )
        else if (_conflicts.isEmpty)
          _insight(
            Icons.check_circle_outline,
            green,
            'No deadline clusters',
            'Your active tasks are spread across different dates.',
          )
        else
          ..._conflicts.map(
            (group) => _insight(
              Icons.warning_amber_rounded,
              const Color(0xFFC86357),
              '${group.length} tasks share a deadline',
              group.map((task) => task.title).join(' · '),
            ),
          ),
        const Divider(height: 24),
        const Text(
          'How confident do you feel today?',
          style: TextStyle(
            color: ink,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        Slider(
          value: confidence,
          onChanged: (value) => setState(() => confidence = value),
          activeColor: green,
        ),
        Text(
          confidence < .35
              ? 'Let’s start with a short, easy win.'
              : confidence < .7
              ? 'A steady pace with regular breaks may help.'
              : 'You feel ready. Try a focused deep work block.',
          style: const TextStyle(color: muted, fontSize: 10),
        ),
      ],
    ),
  );

  Widget _notesCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.auto_awesome, color: green, size: 18),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Notes to summary & practice',
                style: TextStyle(
                  color: ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            _badge('PASTE NOTES'),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Paste class notes to create a quick recap and recall questions.',
          style: TextStyle(color: muted, fontSize: 11),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: notesController,
          minLines: 4,
          maxLines: 8,
          decoration: const InputDecoration(
            hintText: 'Paste notes here…',
            filled: true,
            fillColor: Color(0xFFFAFBF8),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 11),
        FilledButton.tonalIcon(
          onPressed: _generateStudyMaterials,
          icon: const Icon(Icons.psychology_outlined, size: 17),
          label: const Text('Create summary & quiz'),
        ),
        if (summary != null) ...[
          const Divider(height: 24),
          const Text(
            'Quick summary',
            style: TextStyle(
              color: ink,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            summary!,
            style: const TextStyle(color: muted, fontSize: 12, height: 1.5),
          ),
          const SizedBox(height: 14),
          const Text(
            'Practice prompts',
            style: TextStyle(
              color: ink,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          ...quiz.map(
            (question) => ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.help_outline, size: 17, color: green),
              title: Text(
                question,
                style: const TextStyle(color: ink, fontSize: 11),
              ),
            ),
          ),
        ],
      ],
    ),
  );

  List<Widget> _planItems() {
    final tasks = _rankedTasks.take(2).toList();
    if (tasks.isEmpty) {
      return [
        const Text(
          'No active assignments to schedule.',
          style: TextStyle(color: muted, fontSize: 11),
        ),
      ];
    }
    // Start from the next 5-minute mark so the plan begins right away.
    final now = DateTime.now();
    var slot = DateTime(
      now.year,
      now.month,
      now.day,
      now.hour,
      now.minute,
    ).add(Duration(minutes: 5 - now.minute % 5));
    final result = <Widget>[];
    for (var i = 0; i < tasks.length; i++) {
      result.add(
        _planLine(_timeLabel(slot), tasks[i].course, '45 min focused study'),
      );
      slot = slot.add(const Duration(minutes: 45));
      if (i < tasks.length - 1) {
        result.add(_planLine(_timeLabel(slot), 'Break', '25 min recharge'));
        slot = slot.add(const Duration(minutes: 25));
      }
    }
    return result;
  }

  String _timeLabel(DateTime time) =>
      TimeOfDay.fromDateTime(time).format(context);

  Widget _planLine(String time, String title, String detail) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: [
        SizedBox(
          width: 64,
          child: Text(time, style: const TextStyle(color: muted, fontSize: 10)),
        ),
        const Icon(Icons.circle, color: green, size: 7),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            '$title · $detail',
            style: const TextStyle(
              color: ink,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
  Widget _insight(
    IconData icon,
    Color color,
    String title,
    String description,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 17),
        const SizedBox(width: 8),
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
              const SizedBox(height: 3),
              Text(
                description,
                style: const TextStyle(color: muted, fontSize: 10, height: 1.4),
              ),
            ],
          ),
        ),
      ],
    ),
  );
  Widget _badge(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    decoration: BoxDecoration(
      color: const Color(0xFFEAF4EF),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: const TextStyle(
        color: green,
        fontSize: 9,
        fontWeight: FontWeight.w800,
        letterSpacing: .5,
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
  String _dueLabel(DateTime due) {
    final difference = due.difference(DateTime.now()).inDays;
    if (difference < 0) return 'overdue';
    if (difference == 0) return 'due today';
    if (difference == 1) return 'due tomorrow';
    return 'due in $difference days';
  }

  void _generatePlan() => setState(() => planGenerated = true);

  void _generateStudyMaterials() {
    final text = notesController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Paste some notes first.')));
      return;
    }
    final sentences = text
        .split(RegExp(r'(?<=[.!?])\s+'))
        .where((line) => line.trim().isNotEmpty)
        .toList();
    final words = text
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();
    final keyTerms = <String>[];
    for (final word in words) {
      final clean = word.replaceAll(RegExp(r'[^A-Za-z0-9-]'), '');
      if (clean.length > 5 &&
          !keyTerms
              .map((term) => term.toLowerCase())
              .contains(clean.toLowerCase())) {
        keyTerms.add(clean);
      }
      if (keyTerms.length == 3) break;
    }
    setState(() {
      summary = sentences.take(3).join(' ');
      quiz = keyTerms.isEmpty
          ? ['Write one key idea from these notes in your own words.']
          : keyTerms
                .map((term) => 'What is $term, and why does it matter?')
                .toList();
    });
  }
}
