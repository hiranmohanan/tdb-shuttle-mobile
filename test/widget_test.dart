import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tdb_shuttle_mobile/main.dart';
import 'package:tdb_shuttle_mobile/api/mock_api_service.dart';
import 'package:tdb_shuttle_mobile/features/bookings/data/booking.dart';

class _LostResponseApi extends MockApiService {
  _LostResponseApi(DateTime day) : super(now: () => day);
  String? firstId;

  @override
  Future<Booking> createBooking(BookingRequest request) async {
    final confirmed = await super.createBooking(request);
    if (firstId == null) {
      firstId = confirmed.id;
      throw Exception('The response was lost after the reservation.');
    }
    return confirmed;
  }
}

void main() {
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
    expect(find.text('No bookings found.'), findsOneWidget);
    expect(find.text('Cancelling booking…'), findsNothing);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.textContaining('cancelled. Seats released.'), findsOneWidget);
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

  testWidgets(
    'Retry after a lost response confirms the original reservation once',
    (tester) async {
      final day = DateTime(2030, 1, 2);
      final api = _LostResponseApi(day);
      await tester.pumpWidget(ShuttleApp(api: api, now: () => day));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Book').first);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(0), 'Anu');
      await tester.enterText(find.byType(TextFormField).at(1), '9876543210');
      await tester.enterText(find.byType(TextFormField).at(2), '2');
      await tester.tap(find.text('Confirm booking'));
      await tester.pumpAndSettle();
      expect(find.text('Booking failed'), findsOneWidget);
      expect(find.text('Anu'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Booking ${api.firstId} confirmed.'), findsOneWidget);
      final bookings = api.getBookings('+919876543210');
      final trips = api.getTrips('1', day);
      await tester.pump(api.delay);
      expect((await bookings).single.id, api.firstId);
      final first = (await trips).first;
      expect(first.remainingSeats, first.capacity - 2);
    },
  );
}
