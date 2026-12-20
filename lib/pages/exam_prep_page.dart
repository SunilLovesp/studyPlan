import 'dart:async';

import 'package:flutter/material.dart';

import '../widgets/responsive_page_header.dart';

import '../theme/app_theme.dart';
import '../widgets/dialog_helpers.dart';

class ExamPlan {
  ExamPlan({
    required this.name,
    required this.subject,
    required this.date,
    required this.topics,
    this.revisionEnabled = true,
    this.practiceTests = 0,
  });
  final String name;
  final String subject;
  final DateTime date;
  final List<ExamTopic> topics;
  bool revisionEnabled;
  int practiceTests;
}

class ExamTopic {
  ExamTopic(this.name, {this.complete = false});
  final String name;
  bool complete;
}

class ExamPrepPage extends StatefulWidget {
  const ExamPrepPage({super.key});
  @override
  State<ExamPrepPage> createState() => _ExamPrepPageState();
}

class _ExamPrepPageState extends State<ExamPrepPage> {
  late final Timer _ticker;
  final exams = <ExamPlan>[];
  final expanded = <int>{};

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1060),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _heading(),
            const SizedBox(height: 20),
            _overview(),
            const SizedBox(height: 18),
            if (exams.isEmpty) _emptyState(),
            ...exams.asMap().entries.map(
              (entry) => _examCard(entry.key, entry.value),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _heading() => ResponsivePageHeader(
    title: 'Exam preparation',
    subtitle: 'Build a plan, track topics, and practice with purpose.',
    action: FilledButton.icon(
      onPressed: _createPlan,
      icon: const Icon(Icons.add, size: 17),
      label: const Text('New exam plan'),
    ),
  );

  Widget _overview() {
    final topics = exams.expand((exam) => exam.topics).toList();
    final completed = topics.where((topic) => topic.complete).length;
    return Row(
      children: [
        Expanded(
          child: _stat(
            Icons.event_available_outlined,
            '${exams.length}',
            'Active plans',
            green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _stat(
            Icons.checklist_rounded,
            '$completed/${topics.length}',
            'Topics covered',
            const Color(0xFF6986CB),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _stat(
            Icons.quiz_outlined,
            '${exams.fold<int>(0, (sum, exam) => sum + exam.practiceTests)}',
            'Practice tests',
            const Color(0xFFD98A61),
          ),
        ),
      ],
    );
  }

  Widget _emptyState() => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 32),
    decoration: _cardDecoration(),
    child: const Column(
      children: [
        Icon(Icons.menu_book_outlined, color: green, size: 30),
        SizedBox(height: 10),
        Text(
          'No exam plans yet — tap New exam plan to add one.',
          textAlign: TextAlign.center,
          style: TextStyle(color: muted, fontSize: 12),
        ),
      ],
    ),
  );

  /// Icon beside the text on roomy tiles; icon above the text on narrow ones
  /// (three tiles share a phone's width) so labels don't break mid-word.
  Widget _stat(IconData icon, String value, String label, Color color) =>
      Container(
        padding: const EdgeInsets.all(15),
        decoration: _cardDecoration(),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final badge = Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: color, size: 18),
            );
            final text = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: ink,
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
                Text(label, style: const TextStyle(color: muted, fontSize: 10)),
              ],
            );
            if (constraints.maxWidth < 140) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [badge, const SizedBox(height: 10), text],
              );
            }
            return Row(
              children: [
                badge,
                const SizedBox(width: 10),
                Expanded(child: text),
              ],
            );
          },
        ),
      );

  Widget _examCard(int index, ExamPlan exam) {
    final done = exam.topics.where((topic) => topic.complete).length;
    final progress = exam.topics.isEmpty ? 0.0 : done / exam.topics.length;
    final isExpanded = expanded.contains(index);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF4EF),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(Icons.menu_book_rounded, color: green),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exam.name,
                        style: const TextStyle(
                          color: ink,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        exam.subject,
                        style: const TextStyle(color: muted, fontSize: 11),
                      ),
                      const SizedBox(height: 8),
                      _countdown(exam.date),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() {
                    if (isExpanded) {
                      expanded.remove(index);
                    } else {
                      expanded.add(index);
                    }
                  }),
                  icon: Icon(
                    isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: muted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 7,
                      backgroundColor: const Color(0xFFEDF0EC),
                      color: green,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '${(progress * 100).round()}%',
                  style: const TextStyle(
                    color: green,
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              '$done of ${exam.topics.length} topics complete',
              style: const TextStyle(color: muted, fontSize: 10),
            ),
            if (isExpanded) ...[
              const Divider(height: 24),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Topic checklist',
                      style: TextStyle(
                        color: ink,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _addTopic(exam),
                    icon: const Icon(Icons.add, size: 15),
                    label: const Text('Add topic'),
                  ),
                ],
              ),
              ...exam.topics.map(
                (topic) => CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  value: topic.complete,
                  title: Text(
                    topic.name,
                    style: TextStyle(
                      color: topic.complete ? muted : ink,
                      fontSize: 11,
                      decoration: topic.complete
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  activeColor: green,
                  onChanged: (value) =>
                      setState(() => topic.complete = value ?? false),
                ),
              ),
              if (exam.topics.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Text(
                    'No topics yet — tap Add topic to build your checklist.',
                    style: TextStyle(color: muted, fontSize: 10),
                  ),
                ),
              const Divider(height: 22),
              Row(
                children: [
                  const Icon(
                    Icons.notifications_active_outlined,
                    color: green,
                    size: 17,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Revision reminders',
                          style: TextStyle(
                            color: ink,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Daily review prompts',
                          style: TextStyle(color: muted, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: exam.revisionEnabled,
                    onChanged: (value) =>
                        setState(() => exam.revisionEnabled = value),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              OutlinedButton.icon(
                onPressed: () => _schedulePractice(exam),
                icon: const Icon(Icons.quiz_outlined, size: 16),
                label: Text(
                  exam.practiceTests == 0
                      ? 'Schedule practice test'
                      : 'Schedule another practice test',
                ),
              ),
              if (exam.practiceTests > 0)
                Padding(
                  padding: const EdgeInsets.only(left: 8, top: 8),
                  child: Text(
                    '${exam.practiceTests} practice ${exam.practiceTests == 1 ? 'test' : 'tests'} scheduled',
                    style: const TextStyle(color: muted, fontSize: 10),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _countdown(DateTime date) {
    final remaining = date.difference(DateTime.now());
    final days = remaining.inDays;
    final hours = remaining.inHours.remainder(24);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F6F2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        days > 0
            ? '$days days · $hours hours left'
            : remaining.isNegative
            ? 'Exam date passed'
            : '${remaining.inHours} hours left',
        style: const TextStyle(
          color: green,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Future<void> _createPlan() async {
    final subject = TextEditingController();
    final examName = TextEditingController();
    final topicsText = TextEditingController();
    var date = DateTime.now().add(const Duration(days: 14));
    final plan = await showDialog<ExamPlan>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: const Text('Create exam plan'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: examName,
                  decoration: const InputDecoration(
                    labelText: 'Exam name',
                    hintText: 'e.g. Final exam',
                  ),
                ),
                TextField(
                  controller: subject,
                  decoration: const InputDecoration(labelText: 'Subject'),
                ),
                TextField(
                  controller: topicsText,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Topics (one per line)',
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: date,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 730)),
                    );
                    if (picked != null) refresh(() => date = picked);
                  },
                  icon: const Icon(Icons.calendar_month),
                  label: Text(
                    'Exam date: ${date.month}/${date.day}/${date.year}',
                  ),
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
                if (subject.text.trim().isEmpty ||
                    examName.text.trim().isEmpty) {
                  return;
                }
                final topicNames = topicsText.text
                    .split('\n')
                    .map((value) => value.trim())
                    .where((value) => value.isNotEmpty)
                    .toList();
                Navigator.pop(
                  dialogContext,
                  ExamPlan(
                    name: examName.text.trim(),
                    subject: subject.text.trim(),
                    date: date,
                    topics: topicNames.map(ExamTopic.new).toList(),
                    revisionEnabled: true,
                  ),
                );
              },
              child: const Text('Create plan'),
            ),
          ],
        ),
      ),
    );
    disposeAfterDialog([subject, examName, topicsText]);
    if (plan != null && mounted) {
      setState(() {
        exams.add(plan);
        expanded.add(exams.length - 1);
      });
    }
  }

  Future<void> _addTopic(ExamPlan exam) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add topic'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Topic name'),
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
      setState(() => exam.topics.add(ExamTopic(name)));
    }
  }

  Future<void> _schedulePractice(ExamPlan exam) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // Keep the picker range valid when the exam is today or already passed.
    final lastDate = exam.date.isBefore(today) ? today : exam.date;
    final tomorrow = today.add(const Duration(days: 1));
    final date = await showDatePicker(
      context: context,
      initialDate: tomorrow.isAfter(lastDate) ? today : tomorrow,
      firstDate: today,
      lastDate: lastDate,
    );
    if (date != null && mounted) {
      setState(() => exam.practiceTests++);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Practice test scheduled for ${date.month}/${date.day}.',
          ),
        ),
      );
    }
  }

  BoxDecoration _cardDecoration() => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: const Color(0xFFEDEFEB)),
  );
}
