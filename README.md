# tdb_shuttle_mobile

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Automated tests

From the directory containing `pubspec.yaml`, run `flutter pub get` once after a fresh checkout. These tests use the in-memory mock API and run without a device or emulator.

| Scope | Command |
| --- | --- |
| Trip list, empty routes, retry and recovery | `flutter test --no-pub test/trip_list_test.dart --reporter expanded` |
| Only the failure and recovery scenario | `flutter test --no-pub test/trip_list_test.dart --plain-name "Unavailable route"` |
| Mock API and seat inventory | `flutter test --no-pub test/mock_api_test.dart` |
| Full suite | `flutter test --no-pub --reporter expanded` |

The unavailable route intentionally fails again on Retry. The test checks that the loading indicator appears and that switching to Nirakkal → Pamba restores bookable trips. A successful run ends with `All tests passed!`.

## Trip deep links

Open `tdbshuttle://tripes?route=NLK-PMB&date=2026-12-27` to select Nirakkal → Pamba on December 27, 2026. The host is spelled `tripes`. Dates use local calendar days in YYYY-MM-DD format. Reverse the stop codes for the return journey, e.g. `PMB-NLK`. The other mock stops are `PTA` (Pathanthitta), `ADR` (Adoor) and `UNA` (Unavailable).

Install the updated app with `flutter run` before testing native registration. Hot reload alone cannot register a URL scheme. For a cold start, stop the app first. For a warm start, leave My bookings open and send a second link with a different route or date.

### Android

```sh
adb shell am force-stop com.example.tdb_shuttle_mobile
adb shell 'am start -W -a android.intent.action.VIEW -d "tdbshuttle://tripes?route=NLK-PMB&date=2026-12-27"'
adb shell 'am start -W -a android.intent.action.VIEW -d "tdbshuttle://tripes?route=PMB-NLK&date=2026-12-28"'
```

### iOS Simulator

```sh
xcrun simctl terminate booted com.example.tdbShuttleMobile
xcrun simctl openurl booted 'tdbshuttle://tripes?route=NLK-PMB&date=2026-12-27'
xcrun simctl openurl booted 'tdbshuttle://tripes?route=PMB-NLK&date=2026-12-28'
```

Accept the system Open prompt if shown. For a running app, Back restores the previous screen, route and date. For a cold start, the linked trip list is the root page. Android Back leaves the activity. On iOS, use the system return link when offered or switch apps. A shell launch has no calling browser to return to.

Run `flutter test test/trip_link_test.dart` to exercise Flutter's initial route, incoming link events, and invalid link handling.
