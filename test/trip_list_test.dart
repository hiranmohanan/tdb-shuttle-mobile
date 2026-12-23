import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tdb_shuttle_mobile/main.dart';

void main() {
  Future<void> openTrips(WidgetTester tester) async {
    // Fit all route directions in the dropdown.
    await tester.binding.setSurfaceSize(const Size(430, 1050));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final today = DateUtils.dateOnly(DateTime.now());
    await tester.pumpWidget(ShuttleApp(now: () => today));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Book'), findsWidgets);
  }

  Future<void> selectRoute(WidgetTester tester, String label) async {
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label).hitTestable());
    await tester.pumpAndSettle();
    expect(find.text(label).hitTestable(), findsOneWidget);
  }

  testWidgets('Empty routes show no trips in either direction', (tester) async {
    await openTrips(tester);
    for (final label in ['Nirakkal → Pathanthitta', 'Adoor → Pathanthitta']) {
      await selectRoute(tester, label);
      for (var direction = 0; direction < 2; direction++) {
        if (direction == 1) {
          await tester.tap(find.byTooltip('Reverse route'));
          await tester.pumpAndSettle();
        }
        expect(find.text('No upcoming trips today'), findsOneWidget);
        expect(find.text('Retry'), findsNothing);
        expect(find.text('Book'), findsNothing);
      }
    }
    await tester.tap(find.text('Show tomorrow'));
    await tester.pumpAndSettle();
    expect(find.text('No trips available for this date'), findsOneWidget);
  });

  testWidgets('Unavailable route retries and recovers on a working route', (
    tester,
  ) async {
    await openTrips(tester);
    await selectRoute(tester, 'Pamba → Unavailable');
    final error = find.textContaining('Unable to fetch trips');
    expect(error, findsOneWidget);
    expect(find.text('No upcoming trips today'), findsNothing);
    expect(find.text('Book'), findsNothing);
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump();
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();
    expect(error, findsOneWidget);
    await tester.tap(find.byTooltip('Reverse route'));
    await tester.pumpAndSettle();
    expect(find.text('Unavailable → Pamba').hitTestable(), findsOneWidget);
    expect(error, findsOneWidget);
    await selectRoute(tester, 'Nirakkal → Pamba');
    expect(error, findsNothing);
    expect(find.text('Retry'), findsNothing);
    expect(find.text('Book'), findsWidgets);
  });

  testWidgets(
    'Nowhere shows slots and retains the draft through repeated failures',
    (tester) async {
      await openTrips(tester);
      await selectRoute(tester, 'Pampa → Nowhere');
      await tester.tap(find.text('Book').first);
      await tester.pumpAndSettle();
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Anu');
      await tester.enterText(fields.at(1), '9876543210');
      await tester.enterText(fields.at(2), '3');
      for (final action in ['Confirm booking', 'Retry']) {
        await tester.tap(find.text(action));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('Booking…'), findsOneWidget);
        expect(find.byType(AlertDialog), findsOneWidget);
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();
        expect(find.text('Booking failed'), findsOneWidget);
        expect(find.text('Retry'), findsOneWidget);
        for (final value in ['Anu', '9876543210', '3']) {
          expect(find.text(value), findsOneWidget);
        }
      }
      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      await tester.tap(find.text('Book').first);
      await tester.pumpAndSettle();
      expect(find.text('Anu'), findsNothing);
      expect(find.text('Booking failed'), findsNothing);
    },
  );
}
