import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:study_planner/main.dart';
import 'package:study_planner/pages/planner_page.dart';
import 'package:study_planner/services/auth_helpers.dart';
import 'package:study_planner/theme/app_theme.dart';

/// Logical screen sizes covering small Android phones up to desktop.
const screens = <String, Size>{
  'small phone 320x568': Size(320, 568),
  'Android 360x640': Size(360, 640),
  'iPhone SE 375x667': Size(375, 667),
  'iPhone 15 Pro 393x852': Size(393, 852),
  'iPhone Pro Max 430x932': Size(430, 932),
  'iPad 820x1180': Size(820, 1180),
  'desktop 1280x800': Size(1280, 800),
};

/// Pages reachable from the "More" sheet / sidebar, in navigation order.
const morePages = [
  'AI study assistant',
  'Calendar',
  'Exam preparation',
  'Progress & analytics',
  'Focus mode',
  'Notes & resources',
  'Study together',
  'Online learning',
  'Goals & motivation',
  'Smart workload planner',
  'Learning lab',
  'Student life hub',
];

Future<void> _setScreen(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Widget _app({double textScale = 1}) => MaterialApp(
  theme: AppTheme.light,
  debugShowCheckedModeBanner: false,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context)
        .copyWith(textScaler: TextScaler.linear(textScale)),
    child: child!,
  ),
  home: const PlannerPage(),
);

/// Collects layout errors (e.g. RenderFlex overflows) instead of failing on
/// the first one, so a single run reports every problem.
void Function(FlutterErrorDetails)? _captureErrors(List<String> errors) {
  final original = FlutterError.onError;
  FlutterError.onError = (details) {
    final text = details.exceptionAsString().split('\n').first;
    final where = RegExp(r'lib/[\w/]+\.dart:\d+')
        .firstMatch(details.toString())
        ?.group(0);
    final entry = '${where ?? ''} $text'.trim();
    if (!errors.contains(entry)) errors.add(entry);
  };
  return original;
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _openPage(WidgetTester tester, String label, bool wide) async {
  if (wide) {
    final item = find.text(label).first;
    await tester.ensureVisible(item);
    await tester.tap(item);
  } else {
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('More'),
      ),
    );
    await _settle(tester);
    final tile = find.descendant(
      of: find.byType(ListTile),
      matching: find.text(label),
    );
    await tester.ensureVisible(tile);
    await tester.tap(tile);
  }
  await _settle(tester);
}

Future<void> _openTab(
  WidgetTester tester,
  String phoneLabel,
  String wideLabel,
  bool wide,
) async {
  if (wide) {
    final item = find.text(wideLabel).first;
    await tester.ensureVisible(item);
    await tester.tap(item);
  } else {
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(phoneLabel),
      ),
    );
  }
  await _settle(tester);
}

Future<void> _visitAllPages(
  WidgetTester tester,
  Size size, {
  double textScale = 1,
}) async {
  await _setScreen(tester, size);
  final errors = <String>[];
  final original = _captureErrors(errors);
  final seen = <String>[];
  try {
    await _walkPages(tester, size, textScale, errors, seen);
  } finally {
    FlutterError.onError = original;
  }
  expect(seen, isEmpty, reason: seen.join('\n'));
}

Future<void> _walkPages(
  WidgetTester tester,
  Size size,
  double textScale,
  List<String> errors,
  List<String> seen,
) async {
  await tester.pumpWidget(_app(textScale: textScale));
  await _settle(tester);
  final wide = size.width >= 1000;

  void record(String page) {
    for (final e in errors) {
      seen.add('[$page] $e');
    }
    errors.clear();
  }

  record('Today');
  await tester.tap(find.text('Add task'));
  await _settle(tester);
  record('Add task form');
  tester.state<NavigatorState>(find.byType(Navigator).first).pop();
  await _settle(tester);
  await _openTab(tester, 'Tasks', 'My tasks', wide);
  record('Tasks');
  await _openTab(tester, 'Timetable', 'Timetable', wide);
  record('Timetable');
  await _openTab(tester, 'Reminders', 'Reminders', wide);
  record('Reminders');
  for (final page in morePages) {
    await _openPage(tester, page, wide);
    record(page);
  }

  // Unmount so periodic timers (focus mode, exam countdown) are cancelled.
  await tester.pumpWidget(const SizedBox());
}

void main() {
  testWidgets('app starts on the sign-in screen when Firebase is missing', (
    tester,
  ) async {
    await tester.pumpWidget(const StudyFlowApp(firebaseReady: false));
    expect(find.text('Firebase setup needed'), findsOneWidget);
  });

  testWidgets('guest can enter the app and return to sign in', (tester) async {
    await _setScreen(tester, const Size(320, 568));
    addTearDown(() => guestMode.value = false);
    await tester.pumpWidget(const StudyFlowApp(firebaseReady: false));
    final guest = find.text('Continue as guest');
    await tester.ensureVisible(guest);
    await tester.tap(guest);
    await _settle(tester);
    expect(find.textContaining('Guest'), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.byTooltip('Account'));
    await _settle(tester);
    await tester.tap(find.text('Sign in or create account'));
    await _settle(tester);
    expect(find.text('Continue as guest'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  for (final entry in screens.entries) {
    testWidgets('every page lays out without overflow on ${entry.key}', (
      tester,
    ) async {
      await _visitAllPages(tester, entry.value);
    });
  }

  testWidgets('every page handles large accessibility text on 360x640', (
    tester,
  ) async {
    await _visitAllPages(tester, const Size(360, 640), textScale: 1.3);
  });

  testWidgets('every page handles large text on the smallest phone', (
    tester,
  ) async {
    await _visitAllPages(tester, const Size(320, 568), textScale: 1.3);
  });

  testWidgets('every page works in landscape on a phone', (tester) async {
    await _visitAllPages(tester, const Size(852, 393));
  });
}
