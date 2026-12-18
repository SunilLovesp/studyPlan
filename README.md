# Studyflow — Study Planner

A Flutter study planner for students: tasks and assignments, a weekly timetable, reminders, focus timer, exam prep, notes, goals, and more. It runs on iPhone, Android phones, iPad, the web, and desktop, with layouts that adapt from small phones up to large screens.

## Screenshots

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/sign_in.png" width="200" alt="Sign in or continue as guest"><br><sub>Sign in or continue as guest</sub></td>
    <td align="center"><img src="docs/screenshots/today.png" width="200" alt="Today"><br><sub>Today</sub></td>
    <td align="center"><img src="docs/screenshots/timetable.png" width="200" alt="Timetable"><br><sub>Timetable</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/focus_mode.png" width="200" alt="Focus mode"><br><sub>Focus mode</sub></td>
    <td align="center"><img src="docs/screenshots/analytics.png" width="200" alt="Progress & analytics"><br><sub>Progress & analytics</sub></td>
    <td align="center"><img src="docs/screenshots/exam_prep.png" width="200" alt="Exam preparation"><br><sub>Exam preparation</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/study_assistant.png" width="200" alt="AI study assistant"><br><sub>AI study assistant</sub></td>
    <td align="center"><img src="docs/screenshots/notes.png" width="200" alt="Notes & resources"><br><sub>Notes & resources</sub></td>
    <td align="center"><img src="docs/screenshots/life_hub.png" width="200" alt="Student life hub"><br><sub>Student life hub</sub></td>
  </tr>
</table>

**Tablet and desktop:** a sidebar replaces the bottom navigation bar.

<img src="docs/screenshots/desktop.png" alt="Desktop layout with sidebar" width="820">

## Features

| Area | What it does |
| --- | --- |
| **Today** | Greeting with today's date, a week strip that marks days with tasks due, daily focus card, schedule |
| **Tasks** | Add and edit assignments with course, due date, priority, status, notes, links, attachments, time estimates and prerequisites |
| **Timetable** | Day, week and month views; drag sessions to reschedule |
| **Reminders** | Deadline alert timing and a daily study notification |
| **AI study assistant** | Study suggestions based on your tasks |
| **Calendar** | Classes, assignments, exams and personal events |
| **Exam preparation** | Countdown to exams with topic checklists |
| **Progress & analytics** | Weekly study hours, completion rate, streaks, goals |
| **Focus mode** | Pomodoro-style focus and break timer with presets |
| **Notes & resources** | Notes by subject, links and file attachments, search |
| **Study together** | Study groups, invites, assigned group tasks, shared study plans and chat |
| **Online learning** | Connect learning platforms, browse course resources, import items as tasks |
| **Goals & motivation** | Daily, weekly and monthly goals, and a GPA target |
| **Smart workload planner** | Spreads your tasks across the week |
| **Learning lab** | Generate flashcards from study notes; topics with difficulty ratings and spaced-review dates |
| **Student life hub** | Attendance, monthly budget and expenses, sleep and wellbeing log, daily reflection, routines, campus events |

**Sign-in:** phone number with an SMS code (Firebase Authentication), or **Continue as guest** to use the whole app without an account.

> **Note:** tasks and other data are kept in memory only. Everything resets when the app closes, for guests and signed-in users alike. Cloud sync is not built yet.

## Requirements

- Flutter 3.47 or newer (Dart 3.13)
- **iPhone:** a Mac with Xcode, and an Apple ID added in Xcode → Settings → Accounts
- **Android:** Android Studio or the Android SDK

## Getting started

```sh
flutter pub get
flutter run            # pick a connected device or simulator
```

Run on a specific device:

```sh
flutter devices                 # list devices
flutter run -d <device-id>      # e.g. an iPhone simulator or your phone
flutter run -d chrome           # web
```

## Running on iPhone

The iOS app is set up with:

- **Bundle ID:** `com.lovesp.studyplanner`
- **Signing team:** `G4GV4TBJV7`, set in `ios/Runner.xcodeproj`
- **Minimum iOS version:** 15.0

**Simulator:**

```sh
open -a Simulator
flutter run
```

**Physical iPhone:**

```sh
flutter build ios --release
xcrun devicectl device install app --device <iphone-udid> build/ios/iphoneos/Runner.app
```

Or connect the phone and run `flutter run --release -d <iphone-udid>`.

Things to know when installing on a physical iPhone:

- Turn on **Developer Mode** on the phone (Settings → Privacy & Security), and trust the Mac when asked.
- With a **free** Apple account, iOS allows only **3 sideloaded apps** per device, and they expire after 7 days. Delete one of them, or use a paid Apple Developer account, to install another.
- To change the bundle ID, update `ios/Runner.xcodeproj` and register the new ID as an iOS app in Firebase (see below).

### Alternative: add the web version to the Home Screen

This doesn't count toward the 3-app limit.

```sh
flutter build web --release
python3 -m http.server 8080 --bind 0.0.0.0 --directory build/web
```

On the iPhone, on the same Wi-Fi, open `http://<your-mac-ip>:8080` in Safari, then tap Share → **Add to Home Screen**. It only works while the Mac is serving it.

## Firebase setup

Firebase project: `study-planner-20261102`

| Platform | Config file |
| --- | --- |
| All (Dart) | `lib/firebase_options.dart` |
| iOS | `ios/Runner/GoogleService-Info.plist` |
| Android | `android/app/google-services.json` |

To make phone sign-in work:

1. In the Firebase console, go to **Authentication → Sign-in method** and enable **Phone**.
2. **iOS:** upload an APNs key under Project settings → Cloud Messaging. Without one, iOS falls back to a reCAPTCHA check, which uses the URL scheme already in `ios/Runner/Info.plist`.
3. **Android:** add your app's SHA-1 and SHA-256 fingerprints under Project settings (`cd android && ./gradlew signingReport`).
4. **Web:** add your site's domain under **Authentication → Settings → Authorized domains**.
5. **Testing:** simulators don't receive real SMS. Add test phone numbers under Authentication → Sign-in method → Phone.

If you change an app ID or bundle ID, regenerate the config:

```sh
dart pub global activate flutterfire_cli
flutterfire configure --project=study-planner-20261102 --platforms=android,ios,web
```

If Firebase can't start, for example on macOS, Windows or Linux where it isn't configured, the app still opens. It shows a "Firebase setup needed" notice, and guest mode still works.

## Testing

```sh
flutter analyze
flutter test
```

`test/widget_test.dart` opens every page and the Add-task form at these screen setups:

- phone widths of 320, 360, 375, 393 and 430 points
- iPad and desktop
- phone landscape
- large accessibility text (130%)

It fails on any layout overflow or framework error. It also tests the guest sign-in flow. Run it after UI changes to check the app still fits on all phones.

### Updating the screenshots

The README images are generated, not captured by hand. On a Mac, run:

```sh
flutter test screenshots/take_screenshots_test.dart --update-goldens
```

This renders each screen at iPhone size (393×852) and desktop size (1280×800) using real fonts and icons. It writes the PNGs to `docs/screenshots/`. Rerun it after UI changes, then commit the updated images.

## Project structure

```
lib/
├── main.dart                  # App entry, Firebase init, auth/guest routing
├── firebase_options.dart      # Generated Firebase config
├── models/                    # PlannerTask, StudySession
├── pages/                     # One file per screen (planner, timetable, notes, ...)
├── services/
│   └── auth_helpers.dart      # Guest mode, safe current-user and sign-out helpers
├── theme/
│   └── app_theme.dart         # Colors and Material 3 theme
└── widgets/
    ├── planner_task_card.dart
    ├── responsive_page_header.dart
    ├── min_height_scroll.dart # Lets short screens (landscape) scroll instead of squashing
    └── dialog_helpers.dart    # Disposes dialog text controllers after the dialog closes
test/
└── widget_test.dart           # Multi-screen-size layout and guest-flow tests
screenshots/
└── take_screenshots_test.dart # Generates the README screenshots
docs/screenshots/              # README images
```

## Responsive layout

- **Under 1000 px wide (phones, small tablets):** bottom navigation bar (Today, Tasks, Timetable, Reminders, More). The other pages open from the **More** sheet.
- **1000 px and wider (tablets in landscape, desktop, web):** a sidebar lists every page.
- Content is capped at a readable width on large screens. Text in rows shortens with "…" or wraps instead of overflowing on small phones and with large text.
