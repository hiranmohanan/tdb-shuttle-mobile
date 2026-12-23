import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tdb_shuttle_mobile/api/api_service.dart';
import 'package:tdb_shuttle_mobile/api/mock_api_service.dart';
import 'package:tdb_shuttle_mobile/features/bookings/data/booking_validation.dart';
import 'package:tdb_shuttle_mobile/main.dart';

void main() {
  test('Demo dates roll over and neither booking can be cancelled', () async {
    var now = DateTime(2030, 12, 31, 0, 5);
    final api = MockApiService(now: () => now, delay: Duration.zero);
    expect(BookingValidation.phone('+91987654322'), isNotNull);
    expect(BookingValidation.lookupPhone('+91987654323'), isNotNull);
    final bookings = await api.getBookings('987654322');
    expect(bookings, hasLength(2));
    expect(bookings.first.departure, DateTime(2031, 1, 3, 21));
    expect(bookings.last.departure, DateTime(2030, 12, 30, 22, 15));
    final future = bookings.first;
    final before = await api.getTrips(future.route.id, future.departure);
    await expectLater(
      api.cancelBooking(future.id),
      throwsA(isA<ApiException>()),
    );
    await expectLater(
      api.cancelBooking(bookings.last.id),
      throwsA(isA<TripDepartedException>()),
    );
    final after = await api.getTrips(future.route.id, future.departure);
    expect(after.last.remainingSeats, before.last.remainingSeats);
    final refreshed = await api.getBookings('+91987654322');
    expect(refreshed.every((booking) => !booking.cancelled), isTrue);
    now = DateTime(2031, 1, 1, 6, 1);
    final next = await api.getBookings('987654322');
    expect(next.first.departure, DateTime(2031, 1, 4, 21));
    expect(next.last.departure, DateTime(2031, 1, 1, 6));
  });

  testWidgets('Demo lookup shows a failed cancellation and a departed ride', (
    tester,
  ) async {
    await tester.pumpWidget(ShuttleApp(now: () => DateTime(2030, 1, 2, 6, 1)));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My bookings'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '987654322');
    await tester.tap(find.text('Find bookings'));
    await tester.pumpAndSettle();
    expect(find.text('Departed'), findsOneWidget);
    expect(find.text('Cancel booking'), findsOneWidget);
    await tester.tap(find.text('Cancel booking'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yes, cancel'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Cancelling booking…'), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.text('Cancel booking'), findsNothing);
    expect(find.text('Departed'), findsOneWidget);
    await tester.drag(find.text('Departed'), const Offset(0, 350));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Cancelling booking…'), findsOneWidget);
    expect(find.text('Cancel booking'), findsNothing);
    expect(find.text('Departed'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.textContaining('Cancellation failed'), findsOneWidget);
    expect(find.textContaining('still confirmed'), findsOneWidget);
    expect(find.text('Cancelled'), findsNothing);
    expect(find.text('Cancel booking'), findsOneWidget);
  });
}
