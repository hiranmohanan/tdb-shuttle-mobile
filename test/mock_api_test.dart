import 'package:flutter_test/flutter_test.dart';
import 'package:tdb_shuttle_mobile/api/api_service.dart';
import 'package:tdb_shuttle_mobile/api/mock_api_service.dart';
import 'package:tdb_shuttle_mobile/features/bookings/data/booking.dart';

void main() {
  test(
    'Seats are isolated by date and direction and released only once',
    () async {
      final api = MockApiService(
        delay: Duration.zero,
        now: () => DateTime(2030),
      );
      final routes = await api.getRoutes();
      expect(routes, hasLength(4));
      final route = routes.first;
      final day = DateTime(2030, 1, 2);
      final trip = (await api.getTrips(route.id, day)).first;
      const phone = '9876543210';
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
      expect(await api.getBookings('1234567890'), isEmpty);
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
}
