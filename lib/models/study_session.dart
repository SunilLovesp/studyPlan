import 'package:flutter/material.dart';

enum SessionKind { study, breakTime, freeTime }

class StudySession {
  StudySession({
    required this.title,
    required this.subject,
    required this.weekday,
    required this.startMinute,
    required this.durationMinutes,
    required this.kind,
    this.recurring = false,
  });

  final String title;
  final String subject;
  int weekday; // Monday = 1, Sunday = 7.
  int startMinute;
  final int durationMinutes;
  final SessionKind kind;
  final bool recurring;

  Color get color => switch (kind) {
    SessionKind.study => const Color(0xFF4C9A7B),
    SessionKind.breakTime => const Color(0xFFE7A968),
    SessionKind.freeTime => const Color(0xFF7896C8),
  };
}
