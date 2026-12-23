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
