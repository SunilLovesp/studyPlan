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
        const Text(
          'Assignments to import',
          style: TextStyle(
            color: ink,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        _emptyState(
          Icons.assignment_outlined,
          'No courses connected yet',
          'Connect a learning platform to import your assignments.',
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
        _emptyState(
          Icons.video_camera_front_outlined,
          'No online classes yet',
          'Your class meetings will appear here after you connect a platform.',
        ),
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
        const SizedBox(height: 12),
        _emptyState(
          Icons.folder_open_outlined,
          'No course materials yet',
          'Slides, guides, and links from your courses will show up here.',
        ),
      ],
    ),
  );

  Widget _emptyState(IconData icon, String title, String message) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, color: muted, size: 18),
      const SizedBox(width: 9),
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
              message,
              style: const TextStyle(color: muted, fontSize: 10, height: 1.4),
            ),
          ],
        ),
      ),
    ],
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
}
