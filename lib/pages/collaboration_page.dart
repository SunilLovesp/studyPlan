import 'package:flutter/material.dart';

import '../widgets/responsive_page_header.dart';

import '../theme/app_theme.dart';
import '../widgets/dialog_helpers.dart';

const _currentStudentMember = '__current_student__';

class GroupTask {
  GroupTask({
    required this.title,
    required this.assignee,
    required this.deadline,
    this.complete = false,
  });
  final String title;
  final String assignee;
  final DateTime deadline;
  bool complete;
}

class GroupMessage {
  GroupMessage(this.author, this.text, this.sentAt, {this.mine = false});
  final String author;
  final String text;
  final DateTime sentAt;
  final bool mine;
}

class StudyGroup {
  StudyGroup({
    required this.name,
    required this.subject,
    required this.schedule,
    required this.members,
    required this.tasks,
    required this.messages,
  });
  final String name;
  final String subject;
  String schedule;
  final List<String> members;
  final List<GroupTask> tasks;
  final List<GroupMessage> messages;
}

class CollaborationPage extends StatefulWidget {
  const CollaborationPage({required this.studentName, super.key});

  final String studentName;

  @override
  State<CollaborationPage> createState() => _CollaborationPageState();
}

class _CollaborationPageState extends State<CollaborationPage> {
  final groups = <StudyGroup>[
    StudyGroup(
      name: 'Bio lab crew',
      subject: 'Biology',
      schedule: 'Tuesday · 4:00 PM · Library study room',
      members: [_currentStudentMember, 'Maya', 'Alex'],
      tasks: [
        GroupTask(
          title: 'Collect research sources',
          assignee: 'Maya',
          deadline: DateTime.now().add(const Duration(days: 1)),
        ),
        GroupTask(
          title: 'Draft methods section',
          assignee: _currentStudentMember,
          deadline: DateTime.now().add(const Duration(days: 3)),
        ),
        GroupTask(
          title: 'Review lab data',
          assignee: 'Alex',
          deadline: DateTime.now().add(const Duration(days: 4)),
          complete: true,
        ),
      ],
      messages: [
        GroupMessage(
          'Maya',
          'I added two sources to the shared doc.',
          DateTime.now().subtract(const Duration(minutes: 20)),
        ),
        GroupMessage(
          'Alex',
          'Great! I’ll bring the lab results tomorrow.',
          DateTime.now().subtract(const Duration(minutes: 10)),
        ),
      ],
    ),
    StudyGroup(
      name: 'Calculus study pod',
      subject: 'Calculus II',
      schedule: 'Thursday · 5:30 PM · Online',
      members: [_currentStudentMember, 'Noah'],
      tasks: [
        GroupTask(
          title: 'Work through practice set',
          assignee: 'Noah',
          deadline: DateTime.now().add(const Duration(days: 2)),
        ),
      ],
      messages: [],
    ),
  ];
  int selectedGroup = 0;
  final chatController = TextEditingController();
  StudyGroup get group => groups[selectedGroup];

  String _displayName(String name) =>
      name == _currentStudentMember ? widget.studentName : name;

  @override
  void dispose() {
    chatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1080),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _heading(),
            const SizedBox(height: 20),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 780) {
                  return Column(
                    children: [
                      _groupSelector(),
                      const SizedBox(height: 16),
                      _groupWorkspace(),
                      const SizedBox(height: 16),
                      _discussionCard(),
                    ],
                  );
                }
                return Column(
                  children: [
                    _groupSelector(),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 6, child: _groupWorkspace()),
                        const SizedBox(width: 16),
                        Expanded(flex: 4, child: _discussionCard()),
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

  Widget _heading() => ResponsivePageHeader(
    title: 'Study together',
    subtitle: 'Plan as a group, share the workload, and learn together.',
    action: FilledButton.icon(
      onPressed: _createGroup,
      icon: const Icon(Icons.group_add_outlined, size: 17),
      label: const Text('New group'),
    ),
  );

  Widget _groupSelector() => SizedBox(
    height: 96 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6),
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: groups.length + 1,
      separatorBuilder: (_, _) => const SizedBox(width: 10),
      itemBuilder: (context, index) {
        if (index == groups.length) {
          return OutlinedButton.icon(
            onPressed: _createGroup,
            icon: const Icon(Icons.add),
            label: const Text('Create group'),
          );
        }
        final item = groups[index];
        return InkWell(
          onTap: () => setState(() => selectedGroup = index),
          borderRadius: BorderRadius.circular(15),
          child: Container(
            width: 210,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: selectedGroup == index
                  ? const Color(0xFFEAF4EF)
                  : Colors.white,
              border: Border.all(
                color: selectedGroup == index
                    ? const Color(0xFFBBDCC9)
                    : const Color(0xFFEDEFEB),
              ),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: selectedGroup == index
                      ? green
                      : const Color(0xFFF1F4F1),
                  child: Icon(
                    Icons.groups_rounded,
                    color: selectedGroup == index ? Colors.white : green,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: ink,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${item.subject} · ${item.members.length} members',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: muted, fontSize: 9),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );

  Widget _groupWorkspace() => Column(
    children: [_scheduleCard(), const SizedBox(height: 14), _tasksCard()],
  );

  Widget _scheduleCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Group study plan',
                    style: TextStyle(
                      color: ink,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    group.subject,
                    style: const TextStyle(color: muted, fontSize: 10),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: _shareSchedule,
              tooltip: 'Share schedule',
              icon: const Icon(Icons.ios_share_outlined, color: green),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F6F2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.event_available_outlined,
                color: green,
                size: 18,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  group.schedule,
                  style: const TextStyle(
                    color: ink,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton(onPressed: _editSchedule, child: const Text('Edit')),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 7,
          children: group.members
              .map(
                (member) => Chip(
                  avatar: CircleAvatar(
                    backgroundColor: const Color(0xFFE5EEE8),
                    child: Text(
                      _displayName(member).characters.first,
                      style: const TextStyle(fontSize: 9, color: green),
                    ),
                  ),
                  label: Text(
                    _displayName(member),
                    style: const TextStyle(fontSize: 9),
                  ),
                  visualDensity: VisualDensity.compact,
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFFEDEFEB)),
                ),
              )
              .toList(),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _invite,
            icon: const Icon(Icons.person_add_alt_1, size: 15),
            label: const Text('Invite a friend'),
          ),
        ),
      ],
    ),
  );

  Widget _tasksCard() {
    final finished = group.tasks.where((task) => task.complete).length;
    final progress = group.tasks.isEmpty ? 0.0 : finished / group.tasks.length;
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Shared assignments',
                  style: TextStyle(
                    color: ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: _addTask,
                icon: const Icon(Icons.add, size: 15),
                label: const Text('Assign task'),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    color: green,
                    backgroundColor: const Color(0xFFE8ECE8),
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Text(
                '$finished/${group.tasks.length} done',
                style: const TextStyle(color: muted, fontSize: 9),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (group.tasks.isEmpty)
            const Text(
              'No group tasks yet.',
              style: TextStyle(color: muted, fontSize: 11),
            ),
          ...group.tasks.map(
            (task) => CheckboxListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              value: task.complete,
              activeColor: green,
              title: Text(
                task.title,
                style: TextStyle(
                  color: task.complete ? muted : ink,
                  fontSize: 11,
                  decoration: task.complete ? TextDecoration.lineThrough : null,
                ),
              ),
              subtitle: Text(
                '${_displayName(task.assignee)} · Due ${_date(task.deadline)}',
                style: const TextStyle(color: muted, fontSize: 9),
              ),
              onChanged: (value) =>
                  setState(() => task.complete = value ?? false),
            ),
          ),
        ],
      ),
    );
  }

  Widget _discussionCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.forum_outlined, color: green, size: 17),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Study discussion',
                style: TextStyle(
                  color: ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            _badge('${group.messages.length}'),
          ],
        ),
        const SizedBox(height: 13),
        SizedBox(
          height: 230,
          child: group.messages.isEmpty
              ? const Center(
                  child: Text(
                    'Start the conversation.',
                    style: TextStyle(color: muted, fontSize: 11),
                  ),
                )
              : ListView.builder(
                  itemCount: group.messages.length,
                  itemBuilder: (context, index) =>
                      _messageBubble(group.messages[index]),
                ),
        ),
        const Divider(height: 20),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: chatController,
                onSubmitted: (_) => _sendMessage(),
                decoration: InputDecoration(
                  hintText: 'Message your group',
                  isDense: true,
                  filled: true,
                  fillColor: const Color(0xFFFAFBF8),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 7),
            IconButton.filled(
              onPressed: _sendMessage,
              icon: const Icon(Icons.send_rounded, size: 17),
              style: IconButton.styleFrom(backgroundColor: green),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _messageBubble(GroupMessage message) => Align(
    alignment: message.mine ? Alignment.centerRight : Alignment.centerLeft,
    child: Container(
      constraints: const BoxConstraints(maxWidth: 240),
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: message.mine ? const Color(0xFFEAF4EF) : const Color(0xFFF4F5F2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message.mine ? widget.studentName : _displayName(message.author),
            style: const TextStyle(
              color: green,
              fontSize: 9,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            message.text,
            style: const TextStyle(color: ink, fontSize: 10, height: 1.4),
          ),
          const SizedBox(height: 4),
          Text(
            '${message.sentAt.hour.toString().padLeft(2, '0')}:${message.sentAt.minute.toString().padLeft(2, '0')}',
            style: const TextStyle(color: muted, fontSize: 8),
          ),
        ],
      ),
    ),
  );

  Future<void> _createGroup() async {
    final name = TextEditingController(), subject = TextEditingController();
    final result = await showDialog<(String, String)>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create study group'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Group name'),
            ),
            TextField(
              controller: subject,
              decoration: const InputDecoration(labelText: 'Subject'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (name.text.trim().isEmpty) return;
              Navigator.pop(context, (name.text.trim(), subject.text.trim()));
            },
            child: const Text('Create group'),
          ),
        ],
      ),
    );
    disposeAfterDialog([name, subject]);
    if (result != null && mounted) {
      setState(() {
        groups.add(
          StudyGroup(
            name: result.$1,
            subject: result.$2.isEmpty ? 'Study group' : result.$2,
            schedule: 'Plan a time together',
            members: [widget.studentName],
            tasks: [],
            messages: [],
          ),
        );
        selectedGroup = groups.length - 1;
      });
    }
  }

  Future<void> _invite() async {
    final email = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Invite a friend'),
        content: TextField(
          controller: email,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Email or name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, email.text.trim()),
            child: const Text('Invite'),
          ),
        ],
      ),
    );
    disposeAfterDialog([email]);
    if (value != null && value.isNotEmpty && mounted) {
      setState(() {
        if (!group.members.contains(value)) group.members.add(value);
      });
    }
  }

  Future<void> _editSchedule() async {
    final controller = TextEditingController(text: group.schedule);
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Group study schedule'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Time, date, or meeting link',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    disposeAfterDialog([controller]);
    if (value != null && value.isNotEmpty && mounted) {
      setState(() => group.schedule = value);
    }
  }

  Future<void> _shareSchedule() async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Share study plan'),
        content: Text(
          'The schedule “${group.schedule}” is visible to ${group.members.length} group members.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  Future<void> _addTask() async {
    final title = TextEditingController();
    var assignee = group.members.first;
    var deadline = DateTime.now().add(const Duration(days: 2));
    final task = await showDialog<GroupTask>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: const Text('Assign a group task'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: title,
                decoration: const InputDecoration(labelText: 'Task'),
              ),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: assignee,
                decoration: const InputDecoration(labelText: 'Assign to'),
                items: group.members
                    .map(
                      (member) => DropdownMenuItem(
                        value: member,
                        child: Text(_displayName(member)),
                      ),
                    )
                    .toList(),
                onChanged: (value) =>
                    refresh(() => assignee = value ?? assignee),
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: deadline,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (date != null) refresh(() => deadline = date);
                },
                icon: const Icon(Icons.calendar_month),
                label: Text('Due ${_date(deadline)}'),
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
                  GroupTask(
                    title: title.text.trim(),
                    assignee: assignee,
                    deadline: deadline,
                  ),
                );
              },
              child: const Text('Assign task'),
            ),
          ],
        ),
      ),
    );
    disposeAfterDialog([title]);
    if (task != null && mounted) setState(() => group.tasks.add(task));
  }

  void _sendMessage() {
    final text = chatController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      group.messages.add(
        GroupMessage(widget.studentName, text, DateTime.now(), mine: true),
      );
      chatController.clear();
    });
  }

  String _date(DateTime date) => '${date.month}/${date.day}';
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
      ),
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
