import 'package:flutter/material.dart';

import 'dart:typed_data';

enum TaskStatus { pending, ongoing, completed }

enum TaskPriority { low, medium, high }

class TaskAttachment {
  const TaskAttachment({
    required this.name,
    required this.extension,
    required this.bytes,
  });

  final String name;
  final String extension;
  final Uint8List bytes;

  bool get isImage => const [
    'jpg',
    'jpeg',
    'png',
    'webp',
    'heic',
  ].contains(extension.toLowerCase());
}

class PlannerTask {
  PlannerTask({
    required this.title,
    required this.course,
    required this.due,
    required this.kind,
    required this.priority,
    required this.status,
    required this.notes,
    required this.resource,
    required this.color,
    this.estimatedMinutes = 60,
    this.bufferDays = 1,
    List<String>? prerequisites,
    this.postponeCount = 0,
    this.plannedFor,
    List<TaskAttachment>? attachments,
  }) : prerequisites = prerequisites ?? [],
       attachments = attachments ?? [];

  String title;
  String course;
  DateTime due;
  String kind;
  String notes;
  String resource;
  TaskPriority priority;
  TaskStatus status;
  final Color color;
  int estimatedMinutes;
  int bufferDays;
  List<String> prerequisites;
  int postponeCount;
  DateTime? plannedFor;
  List<TaskAttachment> attachments;
}
