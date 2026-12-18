import 'package:flutter/material.dart';

import '../models/planner_task.dart';
import '../theme/app_theme.dart';

/// Reusable assignment row with status, priority, and task actions.
class PlannerTaskCard extends StatelessWidget {
  const PlannerTaskCard({
    required this.task,
    required this.onEdit,
    required this.onDelete,
    required this.onStatusChanged,
    this.blocked = false,
    super.key,
  });

  final PlannerTask task;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<TaskStatus> onStatusChanged;
  final bool blocked;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: const Color(0xFFEDEFEB)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 3,
          height: 56,
          decoration: BoxDecoration(
            color: task.color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                task.title,
                style: TextStyle(
                  color: ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  decoration: task.status == TaskStatus.completed
                      ? TextDecoration.lineThrough
                      : null,
                ),
              ),
              const SizedBox(height: 5),
              Wrap(
                spacing: 7,
                runSpacing: 5,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    task.course,
                    style: const TextStyle(color: muted, fontSize: 11),
                  ),
                  _tag(task.kind),
                  _tag(
                    '${_titleCase(task.priority.name)} priority',
                    color: task.priority == TaskPriority.high
                        ? const Color(0xFFFFF0E8)
                        : null,
                  ),
                  if (blocked)
                    _tag(
                      'Blocked by prerequisite',
                      color: const Color(0xFFFFF0E8),
                    ),
                ],
              ),
              const SizedBox(height: 7),
              Wrap(
                spacing: 10,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.event_outlined, size: 13, color: muted),
                      const SizedBox(width: 4),
                      Text(
                        _formatDue(task.due),
                        style: const TextStyle(color: muted, fontSize: 10),
                      ),
                    ],
                  ),
                  _statusMenu(),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                'Estimate ${task.estimatedMinutes} min · Buffer ${task.bufferDays}d${task.postponeCount > 0 ? ' · Postponed ${task.postponeCount}×' : ''}',
                style: const TextStyle(color: muted, fontSize: 9),
              ),
              if (task.notes.isNotEmpty ||
                  task.resource.isNotEmpty ||
                  task.attachments.isNotEmpty) ...[
                const SizedBox(height: 6),
                if (task.notes.isNotEmpty)
                  Text(
                    task.notes,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: muted, fontSize: 10),
                  ),
                if (task.resource.isNotEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        Icon(Icons.attach_file, size: 12, color: green),
                        SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            'Resource attached',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: green, fontSize: 10),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (task.attachments.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Wrap(
                      spacing: 5,
                      runSpacing: 4,
                      children: task.attachments
                          .map(
                            (attachment) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F4F1),
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (attachment.isImage)
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(3),
                                      child: Image.memory(
                                        attachment.bytes,
                                        width: 18,
                                        height: 18,
                                        fit: BoxFit.cover,
                                      ),
                                    )
                                  else
                                    const Icon(
                                      Icons.picture_as_pdf_outlined,
                                      size: 14,
                                      color: Color(0xFFC86357),
                                    ),
                                  const SizedBox(width: 4),
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 120,
                                    ),
                                    child: Text(
                                      attachment.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: muted,
                                        fontSize: 8,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
              ],
            ],
          ),
        ),
        PopupMenuButton<String>(
          tooltip: 'Task actions',
          onSelected: (action) => action == 'edit' ? onEdit() : onDelete(),
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'edit', child: Text('Edit')),
            PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
          child: const Padding(
            padding: EdgeInsets.all(4),
            child: Icon(Icons.more_horiz, color: muted, size: 20),
          ),
        ),
      ],
    ),
  );

  Widget _tag(String text, {Color? color}) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: BoxDecoration(
      color: color ?? const Color(0xFFF1F4F1),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: const TextStyle(
        color: muted,
        fontSize: 9,
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  Widget _statusMenu() => PopupMenuButton<TaskStatus>(
    initialValue: task.status,
    onSelected: onStatusChanged,
    padding: EdgeInsets.zero,
    constraints: const BoxConstraints(),
    enabled: !blocked,
    itemBuilder: (_) => TaskStatus.values
        .map(
          (status) =>
              PopupMenuItem(value: status, child: Text(_statusLabel(status))),
        )
        .toList(),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: task.status == TaskStatus.completed
            ? const Color(0xFFE7F3EC)
            : const Color(0xFFF5F2E8),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _statusLabel(task.status),
        style: TextStyle(
          color: task.status == TaskStatus.completed
              ? green
              : const Color(0xFF92773A),
          fontSize: 9,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );

  String _statusLabel(TaskStatus status) => switch (status) {
    TaskStatus.pending => 'Pending',
    TaskStatus.ongoing => 'Ongoing',
    TaskStatus.completed => 'Completed',
  };

  String _formatDue(DateTime due) =>
      '${due.day}/${due.month} · ${due.hour.toString().padLeft(2, '0')}:${due.minute.toString().padLeft(2, '0')}';

  String _titleCase(String value) =>
      '${value[0].toUpperCase()}${value.substring(1)}';
}
