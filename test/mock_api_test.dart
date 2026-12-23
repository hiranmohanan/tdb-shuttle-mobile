import 'package:flutter_test/flutter_test.dart';
import 'package:tdb_shuttle_mobile/api/api_service.dart';
import 'package:tdb_shuttle_mobile/api/mock_api_service.dart';
import 'package:tdb_shuttle_mobile/api/mock_data.dart';
import 'package:tdb_shuttle_mobile/features/bookings/data/booking.dart';
import 'package:tdb_shuttle_mobile/features/trips/data/trip_repository.dart';

void main() {
  test(
    'Empty and unavailable routes behave differently in both directions',
    () async {
      final api = MockApiService(delay: Duration.zero);
      final day = DateTime(2030, 1, 2);
      final routes = await api.getRoutes();
      expect(routes, containsAll([...emptyRoutes, unavailableRoute]));
      expect(emptyRoutes, hasLength(2));
      for (final route in emptyRoutes) {
        expect(await api.getTrips(route.id, day), isEmpty);
        expect(await api.getTrips(route.reversed.id, day), isEmpty);
      }
      for (final route in [unavailableRoute, unavailableRoute.reversed]) {
        await expectLater(
          api.getTrips(route.id, day),
          throwsA(isA<ApiException>()),
        );
      }
    },
  );

  test('Each direction has its own fixed daily timetable', () async {
    final api = MockApiService(delay: Duration.zero);
    final day = DateTime(2030, 1, 2);
    final timetables = <String>{};
    for (final route in scheduledRoutes) {
      for (final direction in [route, route.reversed]) {
        final trips = await api.getTrips(direction.id, day);
        expect(trips, isNotEmpty);
        expect(trips.every((t) => t.route.id == direction.id), isTrue);
        final times = trips.map((t) => t.departure).toList();
        expect(times, orderedEquals(times.toList()..sort()));
        expect(times.toSet(), hasLength(times.length));
        timetables.add(times.join(','));
        final next = await api.getTrips(direction.id, DateTime(2030, 1, 3));
        expect(
          next.map((t) => t.departure),
          times.map((t) => DateTime(2030, 1, 3, t.hour, t.minute)),
        );
      }
    }
    expect(timetables, hasLength(8));
  });

  test('At departure the trip disappears and booking is blocked', () async {
    var now = DateTime(2030, 1, 2, 5, 59);
    final api = MockApiService(delay: Duration.zero, now: () => now);
    final repository = TripRepository(api, now: () => now);
    final first = (await repository.getTrips('1', now)).first;
    expect(first.departure, DateTime(2030, 1, 2, 6));
    now = first.departure;
    expect(
      (await repository.getTrips('1', now)).first.departure,
      DateTime(2030, 1, 2, 9, 30),
    );
    await expectLater(
      api.createBooking(
        BookingRequest(
          tripId: first.id,
          name: 'Anu',
          phone: '+919876543210',
          seats: 1,
        ),
      ),
      throwsA(isA<TripDepartedException>()),
    );
  });

  test(
    'Seats are isolated by date and direction and released only once',
    () async {
      final api = MockApiService(
        delay: Duration.zero,
        now: () => DateTime(2030),
      );
      final routes = await api.getRoutes();
      expect(routes, hasLength(8));
      final route = routes.first;
      final day = DateTime(2030, 1, 2);
      final trip = (await api.getTrips(route.id, day)).first;
      const phone = '+919876543210';
      BookingRequest request(int seats) => BookingRequest(
        tripId: trip.id,
        name: 'Anu',
        phone: phone,
        seats: seats,
      );
      final invalid = throwsA(isA<ApiException>());
      await expectLater(api.createBooking(request(0)), invalid);
      final booking = await api.createBooking(request(trip.capacity));
      await expectLater(api.createBooking(request(1)), invalid);
      expect((await api.getTrips(route.id, day)).first.remainingSeats, 0);
      expect(
        (await api.getTrips(route.reversed.id, day)).first.remainingSeats,
        trip.capacity,
      );
      expect(
        (await api.getTrips(
          route.id,
          DateTime(2030, 1, 3),
        )).first.remainingSeats,
        trip.capacity,
      );
      expect(await api.getBookings('+911234567890'), isEmpty);
      expect((await api.getBookings(phone)).single.id, booking.id);
      await api.cancelBooking(booking.id);
      await expectLater(api.cancelBooking(booking.id), invalid);
      expect((await api.getBookings(phone)).single.cancelled, isTrue);
      expect(
        (await api.getTrips(route.id, day)).first.remainingSeats,
        trip.capacity,
      );
    },
  );

  test('Concurrent submissions and retries share one active booking', () async {
    final api = MockApiService(delay: Duration.zero, now: () => DateTime(2030));
    final day = DateTime(2030, 1, 2);
    final trip = (await api.getTrips('1', day)).first;
    const phone = '+919876543210';
    BookingRequest request(String name) => BookingRequest(
      tripId: trip.id,
      name: name,
      phone: phone,
      seats: trip.capacity,
    );
    final first = api.createBooking(request('Anu'));
    final concurrent = api.createBooking(request(' anu '));
    expect(identical(first, concurrent), isTrue);
    final confirmed = await first;
    expect(confirmed.request.name, 'Anu');
    final replay = await api.createBooking(request('Anu'));
    expect(replay.id, confirmed.id);
    expect(await api.getBookings(phone), hasLength(1));
    expect((await api.getTrips('1', day)).first.remainingSeats, 0);
    await api.cancelBooking(confirmed.id);
    final rebooked = await api.createBooking(request('Anu'));
    expect(rebooked.id, isNot(confirmed.id));
  });

  test(
    'Failed booking attempts never create a booking or take seats',
    () async {
      final api = MockApiService(
        delay: Duration.zero,
        now: () => DateTime(2030),
      );
      final day = DateTime(2030, 1, 2);
      final trip = (await api.getTrips(bookingFailureRoute.id, day)).first;
      final request = BookingRequest(
        tripId: trip.id,
        name: 'Anu',
        phone: '+919876543210',
        seats: 2,
      );
      for (var i = 0; i < 2; i++) {
        await expectLater(
          api.createBooking(request),
          throwsA(isA<ApiException>()),
        );
      }
      expect(await api.getBookings(request.phone), isEmpty);
      expect(
        (await api.getTrips(bookingFailureRoute.id, day)).first.remainingSeats,
        trip.capacity,
      );
    },
  );
}
