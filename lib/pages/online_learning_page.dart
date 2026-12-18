import 'package:flutter/material.dart';

import '../models/planner_task.dart';
import '../theme/app_theme.dart';

class OnlineLearningPage extends StatefulWidget {
  const OnlineLearningPage({required this.onImportTask, super.key});
  final ValueChanged<PlannerTask> onImportTask;
  @override
  State<OnlineLearningPage> createState() => _OnlineLearningPageState();
}

class _OnlineLearningPageState extends State<OnlineLearningPage> {
  final imported = <String>{};
  final platforms = const [
    (
      'Google Classroom',
      'Assignments, classwork, and course calendars',
      Icons.school_outlined,
      Color(0xFF4285F4),
    ),
    (
      'Microsoft Teams',
      'Class meetings, tasks, and course files',
      Icons.groups_outlined,
      Color(0xFF6264A7),
    ),
  ];
  final sampleAssignments = [
    (
      'Calculus II',
      'Problem set 05',
      DateTime.now().add(const Duration(days: 2)),
      TaskPriority.high,
    ),
    (
      'Biology',
      'Cell structure worksheet',
      DateTime.now().add(const Duration(days: 4)),
      TaskPriority.medium,
    ),
    (
      'World History',
      'Primary source response',
      DateTime.now().add(const Duration(days: 6)),
      TaskPriority.low,
    ),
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
            _connectionCard(),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 760) {
                  return Column(
                    children: [
                      _assignmentsCard(),
                      const SizedBox(height: 16),
                      _scheduleCard(),
                      const SizedBox(height: 16),
                      _resourcesCard(),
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
                          _assignmentsCard(),
                          const SizedBox(height: 16),
                          _resourcesCard(),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(flex: 4, child: _scheduleCard()),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    ),
  );

  Widget _heading() => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Online learning',
        style: TextStyle(color: ink, fontSize: 25, fontWeight: FontWeight.w800),
      ),
      SizedBox(height: 5),
      Text(
        'Bring course work, classes, and learning resources together.',
        style: TextStyle(color: muted, fontSize: 13),
      ),
    ],
  );

  Widget _connectionCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Learning platforms',
                style: TextStyle(
                  color: ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            _badge('CONNECT TO SYNC'),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: platforms
              .map(
                (platform) => SizedBox(
                  width: (MediaQuery.sizeOf(context).width - 80)
                      .clamp(230, 310)
                      .toDouble(),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAFBF8),
                      border: Border.all(color: const Color(0xFFEDEFEB)),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: platform.$4.withValues(alpha: .13),
                          child: Icon(
                            platform.$3,
                            color: platform.$4,
                            size: 19,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                platform.$1,
                                style: const TextStyle(
                                  color: ink,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                platform.$2,
                                maxLines: 2,
                                style: const TextStyle(
                                  color: muted,
                                  fontSize: 9,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () => _connect(platform.$1),
                          child: const Text('Connect'),
                        ),
                      ],
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 10),
        const Text(
          'Platform sync requires account authorization and API setup.',
          style: TextStyle(color: muted, fontSize: 10),
        ),
      ],
    ),
  );

  Widget _assignmentsCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Assignments to import',
                style: TextStyle(
                  color: ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            _badge('PREVIEW'),
          ],
        ),
        const SizedBox(height: 5),
        const Text(
          'Example course work from supported platforms.',
          style: TextStyle(color: muted, fontSize: 10),
        ),
        const SizedBox(height: 9),
        ...sampleAssignments.map(
          (item) => ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.assignment_outlined, color: green),
            title: Text(
              item.$2,
              style: const TextStyle(
                color: ink,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Text(
              '${item.$1} · Due ${_date(item.$3)}',
              style: const TextStyle(color: muted, fontSize: 9),
            ),
            trailing: TextButton(
              onPressed: imported.contains(item.$2)
                  ? null
                  : () => _import(item.$1, item.$2, item.$3, item.$4),
              child: Text(imported.contains(item.$2) ? 'Added' : 'Import'),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _scheduleCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Online classes',
          style: TextStyle(
            color: ink,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Class meetings and lecture schedule',
          style: TextStyle(color: muted, fontSize: 10),
        ),
        const SizedBox(height: 12),
        _classRow(
          'Today · 9:00 AM',
          'Linear Algebra lecture',
          'Google Classroom',
        ),
        _classRow('Tomorrow · 1:30 PM', 'Biology seminar', 'Microsoft Teams'),
        _classRow('Thu · 11:00 AM', 'History discussion', 'Google Classroom'),
        const Divider(height: 20),
        const Row(
          children: [
            Icon(Icons.sync_outlined, color: muted, size: 15),
            SizedBox(width: 7),
            Expanded(
              child: Text(
                'Schedule sync is waiting for a platform connection.',
                style: TextStyle(color: muted, fontSize: 9),
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _classRow(String time, String title, String platform) => Padding(
    padding: const EdgeInsets.only(top: 11),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.video_camera_front_outlined, color: green, size: 16),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: ink,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '$time · $platform',
                style: const TextStyle(color: muted, fontSize: 9),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _resourcesCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Course materials',
          style: TextStyle(
            color: ink,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        _resource(
          'Calculus II',
          'Lecture slides · Chapter 7',
          Icons.slideshow_outlined,
        ),
        _resource(
          'Biology',
          'Cell biology reference guide',
          Icons.description_outlined,
        ),
        _resource(
          'World History',
          'Primary sources collection',
          Icons.link_outlined,
        ),
      ],
    ),
  );

  Widget _resource(String course, String title, IconData icon) => ListTile(
    dense: true,
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon, color: green, size: 17),
    title: Text(
      title,
      style: const TextStyle(
        color: ink,
        fontSize: 10,
        fontWeight: FontWeight.w700,
      ),
    ),
    subtitle: Text(course, style: const TextStyle(color: muted, fontSize: 9)),
    trailing: const Icon(Icons.open_in_new, color: muted, size: 14),
  );

  Future<void> _connect(String platform) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Connect $platform'),
        content: const Text(
          'Sign-in authorization, platform API credentials, and course permissions must be configured to import live assignments or schedules.',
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

  void _import(
    String subject,
    String title,
    DateTime due,
    TaskPriority priority,
  ) {
    widget.onImportTask(
      PlannerTask(
        title: title,
        course: subject,
        due: due,
        kind: 'Assignment',
        priority: priority,
        status: TaskStatus.pending,
        notes: 'Imported from a sample course feed.',
        resource: '',
        color: const Color(0xFF6986CB),
      ),
    );
    setState(() => imported.add(title));
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('$title added to your tasks.')));
  }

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
        fontSize: 8,
        fontWeight: FontWeight.w800,
        letterSpacing: .5,
      ),
    ),
  );
  String _date(DateTime date) => '${date.month}/${date.day}';
}
