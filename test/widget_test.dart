import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tdb_shuttle_mobile/main.dart';
import 'package:tdb_shuttle_mobile/api/mock_api_service.dart';

void main() {
  testWidgets('Route picker distinguishes empty trips from a fetch failure', (
    tester,
  ) async {
    await tester.pumpWidget(const ShuttleApp());
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    Future<void> selectRoute(String id) async {
      final picker = tester.widget<DropdownButtonFormField<String>>(
        find.byType(DropdownButtonFormField<String>),
      );
      picker.onChanged!(id);
      await tester.pumpAndSettle();
    }

    for (final id in ['5', '6']) {
      await selectRoute(id);
      expect(find.text('No upcoming trips today'), findsOneWidget);
      expect(find.text('Retry'), findsNothing);
      expect(find.text('Book'), findsNothing);
    }
    await selectRoute('7');
    expect(find.text('Pamba → Unavailable').hitTestable(), findsOneWidget);
    expect(find.textContaining('Unable to fetch trips'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);
    await selectRoute('5');
    expect(find.text('Retry'), findsNothing);
    expect(find.text('No upcoming trips today'), findsOneWidget);
  });

  testWidgets('Splash lasts two seconds and home supports both directions', (
    tester,
  ) async {
    await tester.pumpWidget(const ShuttleApp());
    await tester.pump(const Duration(milliseconds: 1999));
    expect(find.text('Book seats'), findsNothing);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump();
    expect(find.text('Book seats'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Nirakkal → Pamba').hitTestable(), findsOneWidget);
    expect(find.text('Today’s departures'), findsOneWidget);
    await tester.tap(find.byTooltip('Reverse route'));
    await tester.pumpAndSettle();
    expect(find.text('Pamba → Nirakkal').hitTestable(), findsOneWidget);
    if (find.text('Show tomorrow').evaluate().isNotEmpty) {
      await tester.tap(find.text('Show tomorrow'));
      await tester.pumpAndSettle();
    }
    final trip = tester.widget<ListTile>(find.byType(ListTile).first);
    final departure = (trip.title! as Text).data!;
    final availability = (trip.subtitle! as Text).data!;
    await tester.tap(find.text('Book').first);
    await tester.pumpAndSettle();
    final dialog = find.byType(AlertDialog);
    expect(
      find.descendant(of: dialog, matching: find.textContaining(departure)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.text(availability)),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextFormField).at(0), 'Anu');
    await tester.enterText(find.byType(TextFormField).at(1), '9876543210');
    await tester.tap(find.text('Confirm booking'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My bookings'));
    await tester.pumpAndSettle();
    expect(find.text('Bookings for +919876543210'), findsOneWidget);
    expect(find.textContaining('Anu'), findsOneWidget);
    await tester.tap(find.text('Cancel booking'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yes, cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Cancelled'), findsOneWidget);
  });

  testWidgets(
    'Departure during submission shows an error and refreshes trips',
    (tester) async {
      final today = DateTime.now();
      var now = DateTime(today.year, today.month, today.day, 5, 59);
      final api = MockApiService(now: () => now);
      await tester.pumpWidget(ShuttleApp(api: api, now: () => now));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      final first = tester.widget<ListTile>(find.byType(ListTile).first);
      final time = (first.title! as Text).data!;
      await tester.tap(find.text('Book').first);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(0), 'Anu');
      await tester.enterText(find.byType(TextFormField).at(1), '9876543210');
      await tester.tap(find.text('Confirm booking'));
      await tester.pump();
      now = now.add(const Duration(minutes: 2));
      await tester.pumpAndSettle();
      expect(find.text('Booking failed'), findsOneWidget);
      expect(find.textContaining('already departed'), findsOneWidget);
      await tester.tap(find.text('View trips'));
      await tester.pumpAndSettle();
      expect(find.text(time), findsNothing);
      expect(find.text('Book'), findsWidgets);
      final bookings = api.getBookings('+919876543210');
      final trips = api.getTrips('1', now);
      await tester.pump(api.delay);
      expect(await bookings, isEmpty);
      final departed = (await trips).first;
      expect(departed.remainingSeats, departed.capacity);
    },
  );
}
