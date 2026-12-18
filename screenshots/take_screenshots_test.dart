// Renders app screenshots into docs/screenshots/ for the README.
//
// Run on macOS (uses system Arial and Flutter's bundled Material Icons):
//   flutter test screenshots/take_screenshots_test.dart --update-goldens
//
// Kept outside test/ so the normal `flutter test` run doesn't include it.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:study_planner/pages/phone_auth_page.dart';
import 'package:study_planner/pages/planner_page.dart';
import 'package:study_planner/services/auth_helpers.dart';
import 'package:study_planner/theme/app_theme.dart';

const phone = Size(393, 852);
const desktop = Size(1280, 800);
const pixelRatio = 2.0;

Future<void> _loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    final file = File(path);
    if (!file.existsSync()) continue;
    final bytes = await file.readAsBytes();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

Future<void> _loadFonts() async {
  final flutterRoot =
      Platform.environment['FLUTTER_ROOT'] ??
      File(Platform.resolvedExecutable)
          .parent
          .parent
          .parent
          .parent
          .parent
          .parent
          .path;
  final materialFonts = '$flutterRoot/bin/cache/artifacts/material_fonts';
  const supplemental = '/System/Library/Fonts/Supplemental';
  await _loadFont('Arial', [
    '$supplemental/Arial.ttf',
    '$supplemental/Arial Bold.ttf',
  ]);
  // Fallback for glyphs Arial lacks (e.g. the rupee sign): San Francisco,
  // the iPhone system font.
  await _loadFont('SFFallback', ['/System/Library/Fonts/SFNS.ttf']);
  await _loadFont('MaterialIcons', [
    '$materialFonts/MaterialIcons-Regular.otf',
  ]);
}

void _setScreen(WidgetTester tester, Size size) {
  tester.view.physicalSize = size * pixelRatio;
  tester.view.devicePixelRatio = pixelRatio;
  addTearDown(tester.view.reset);
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// App theme plus an explicit glyph fallback; the test renderer does not fall
/// back to system fonts on its own.
final _theme = AppTheme.light.copyWith(
  textTheme: AppTheme.light.textTheme.apply(
    fontFamilyFallback: const ['SFFallback'],
  ),
);

Widget _planner() => MaterialApp(
  theme: _theme,
  debugShowCheckedModeBanner: false,
  home: const PlannerPage(),
);

Future<void> _snap(WidgetTester tester, String name) => expectLater(
  find.byType(MaterialApp),
  matchesGoldenFile('../docs/screenshots/$name.png'),
);

/// Screenshot test with real shadows (tests draw them as black outlines by
/// default). The flag is restored before the test ends so Flutter's
/// debug-variable invariant check passes.
void shot(String name, Future<void> Function(WidgetTester tester) body) {
  testWidgets(name, (tester) async {
    debugDisableShadows = false;
    try {
      await body(tester);
    } finally {
      await tester.pumpWidget(const SizedBox());
      debugDisableShadows = true;
    }
  });
}

Future<void> _openMore(WidgetTester tester, String label) async {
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
  await _settle(tester);
}

Future<void> _openTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await _settle(tester);
}

void main() {
  setUpAll(_loadFonts);
  setUp(() => guestMode.value = true);
  tearDown(() => guestMode.value = false);

  shot('sign in', (tester) async {
    guestMode.value = false;
    _setScreen(tester, phone);
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme,
        debugShowCheckedModeBanner: false,
        home: const PhoneAuthPage(firebaseReady: true),
      ),
    );
    await _settle(tester);
    await _snap(tester, 'sign_in');
  });

  const tabs = {'today': null, 'timetable': 'Timetable'};
  for (final MapEntry(key: name, value: tab) in tabs.entries) {
    shot(name, (tester) async {
      _setScreen(tester, phone);
      await tester.pumpWidget(_planner());
      await _settle(tester);
      if (tab != null) await _openTab(tester, tab);
      await _snap(tester, name);
    });
  }

  const morePages = {
    'focus_mode': 'Focus mode',
    'analytics': 'Progress & analytics',
    'exam_prep': 'Exam preparation',
    'study_assistant': 'AI study assistant',
    'notes': 'Notes & resources',
    'life_hub': 'Student life hub',
  };
  for (final MapEntry(key: name, value: label) in morePages.entries) {
    shot(name, (tester) async {
      _setScreen(tester, phone);
      await tester.pumpWidget(_planner());
      await _settle(tester);
      await _openMore(tester, label);
      await _snap(tester, name);
    });
  }

  shot('desktop', (tester) async {
    _setScreen(tester, desktop);
    await tester.pumpWidget(_planner());
    await _settle(tester);
    await _snap(tester, 'desktop');
  });
}
