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

Use `tdbshuttle://tripes?route=NLK-PMB&date=2026-12-27` to open **Book seats** with Nirakkal → Pamba and December 27, 2026 selected. Keep the host spelled `tripes`. The date is a local calendar day in `YYYY-MM-DD` format. If the example dates have passed, substitute two future dates to see bookable departures.

### Before you start

1. Start an Android emulator, connect an Android device with USB debugging enabled, or boot an iOS Simulator on macOS.
2. From the project root, run `flutter pub get`, then `flutter run` to install the app. Native URL registration requires a full build. Hot reload alone won't register the scheme.
3. Open a second terminal. Run the cold-start commands for your platform first. **Wait for the trip list to appear before sending the second link** so it opens above the current selection.

### Android with adb

Run `adb devices` to check the connection. If multiple devices are connected, replace `adb` with `adb -s DEVICE_ID` in each command. The nested quotes below keep the `&` in the URL intact in Bash and Zsh.

**Cold start** — stop the app and open Nirakkal → Pamba.

```sh
adb shell am force-stop com.example.tdb_shuttle_mobile
adb shell 'am start -W -a android.intent.action.VIEW -d "tdbshuttle://tripes?route=NLK-PMB&date=2026-12-27"'
```

**Warm start** — leave the app running and open Pamba → Nirakkal.

```sh
adb shell 'am start -W -a android.intent.action.VIEW -d "tdbshuttle://tripes?route=PMB-NLK&date=2026-12-28"'
```

Press Android Back or run the following command once to restore Nirakkal → Pamba and the first date. Press Back again to leave the app and return to the previous Android screen.

```sh
adb shell input keyevent KEYCODE_BACK
```

### iOS Simulator with xcrun simctl

Run `xcrun simctl list devices booted` to check the simulator. If several simulators are running, replace `booted` with the target simulator's UDID. Select **Open** if iOS asks for confirmation.

**Cold start** — skip the first command if the app is already stopped.

```sh
xcrun simctl terminate booted com.example.tdbShuttleMobile
xcrun simctl openurl booted 'tdbshuttle://tripes?route=NLK-PMB&date=2026-12-27'
```

**Warm start** — leave the first trip list open and send the return journey.

```sh
xcrun simctl openurl booted 'tdbshuttle://tripes?route=PMB-NLK&date=2026-12-28'
```

Tap the app's **Back** arrow to restore Nirakkal → Pamba and the first date. The cold-start screen has no earlier page in the app. To return to another app, use the iOS system return link when offered or the app switcher.

### Other mock routes

Replace the `route` value in either platform's commands. Swap the two codes to reverse direction.

| Route code | Journey | Expected result |
| --- | --- | --- |
| `NLK-PMB` | Nirakkal → Pamba | Scheduled trips |
| `PMB-PTA` | Pamba → Pathanthitta | Scheduled trips |
| `NLK-ADR` | Nirakkal → Adoor | Scheduled trips |
| `PMB-ADR` | Pamba → Adoor | Scheduled trips |
| `NLK-PTA` | Nirakkal → Pathanthitta | Empty list |
| `ADR-PTA` | Adoor → Pathanthitta | Empty list |
| `PMB-UNA` | Pamba → Unavailable | Fetch error with Retry |
| `PMB-NOW` | Pampa → Nowhere | Trips load, but confirming always fails. Retry keeps the form values. |

Run `flutter test test/trip_link_test.dart` to check link parsing, cold and warm starts, and Back navigation without a device.

## Test booking cancellation

In **My bookings**, enter `987654322` after the fixed +91 prefix and tap **Find bookings**. This nine-digit test number works only for lookup. The mock service calculates both rides at lookup time.

- The ride three calendar days ahead always fails cancellation. Confirm the error says the booking remains confirmed.
- The most recent scheduled departure shows **Departed** and has no cancellation button.
- For a successful cancellation, book a future trip using a normal ten-digit number, then cancel it in **My bookings**. The row disappears immediately. Only a refresh during the two-second request shows **Cancelling booking…**. The row stays hidden on success and returns on failure. Check the success message and restored seat count.

## Language and text size

Tap the translate icon on Home and select **മലയാളം** or **English**. A check mark shows the current language. The app uses the device language on first launch when supported, falls back to English, and remembers a manual selection. Dates and departure times use the selected locale and respect the device's 24-hour clock preference.

Change text size in the device accessibility settings. At large sizes, scroll the trip list and dialogs vertically and swipe between tabs. The app preserves the device text scale when switching languages.

Edit translations in `lib/l10n/app_en.arb` and `lib/l10n/app_ml.arb`. Run `flutter gen-l10n` to regenerate the Dart files and `flutter test test/localization_test.dart` to verify the language switch, date picker, booking forms and text scaling.
