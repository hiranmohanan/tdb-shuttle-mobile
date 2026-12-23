import '../features/bookings/data/booking.dart';
import '../features/trips/data/trip.dart';
import 'api_service.dart';
import 'mock_data.dart';

class MockApiService implements ApiService {
  MockApiService({
    this.delay = const Duration(milliseconds: 175),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final Duration delay;
  final DateTime Function() _now;
  final _trips = <String, Trip>{};
  final _bookings = <String, Booking>{};

  // Check availability and commit each change synchronously after the delay.
  Future<T> _call<T>(T Function() action) => Future<T>.delayed(delay, action);

  @override
  Future<List<ShuttleRoute>> getRoutes() => _call(() => routes);

  @override
  Future<List<Trip>> getTrips(String routeId, DateTime date) => _call(() {
    final route = routes
        .expand((r) => [r, r.reversed])
        .firstWhere(
          (r) => r.id == routeId,
          orElse: () => throw const ApiException('Unknown route.'),
        );
    final result = <Trip>[];
    for (final slot in departures) {
      final time = DateTime(
        date.year,
        date.month,
        date.day,
        slot.hour,
        slot.minute,
      );
      final id = '$routeId-${time.toIso8601String()}';
      result.add(
        _trips.putIfAbsent(
          id,
          () => Trip(
            id: id,
            route: route,
            departure: time,
            capacity: slot.capacity,
            remainingSeats: slot.capacity,
          ),
        ),
      );
    }
    return result;
  });

  void _adjustSeats(Trip trip, int change) {
    _trips[trip.id] = Trip(
      id: trip.id,
      route: trip.route,
      departure: trip.departure,
      capacity: trip.capacity,
      remainingSeats: trip.remainingSeats + change,
    );
  }

  @override
  Future<Booking> createBooking(BookingRequest request) => _call(() {
    final trip = _trips[request.tripId];
    if (trip == null) throw const ApiException('Unknown trip.');
    if (!trip.departure.isAfter(_now())) {
      throw const ApiException('This shuttle has departed.');
    }
    if (request.name.trim().isEmpty ||
        !BookingRequest.validPhone(request.phone)) {
      throw const ApiException('Enter a name and a 10-digit mobile number.');
    }
    if (request.seats < 1 || request.seats > trip.remainingSeats) {
      throw ApiException(
        'Seats available: ${trip.remainingSeats}. Check your seat count.',
      );
    }
    final booking = Booking(
      id: 'TDB${1001 + _bookings.length}',
      request: request,
      route: trip.route,
      departure: trip.departure,
    );
    _adjustSeats(trip, -request.seats);
    _bookings[booking.id] = booking;
    return booking;
  });

  @override
  Future<List<Booking>> getBookings(String phone) => _call(() {
    if (!BookingRequest.validPhone(phone)) {
      throw const ApiException('Enter a 10-digit mobile number.');
    }
    return _bookings.values
        .where((b) => b.request.phone.trim() == phone.trim())
        .toList()
        .reversed
        .toList();
  });

  @override
  Future<Booking> cancelBooking(String bookingId) => _call(() {
    final booking = _bookings[bookingId];
    if (booking == null) throw const ApiException('Unknown booking.');
    if (booking.cancelled) {
      throw const ApiException('Booking already cancelled.');
    }
    if (!booking.departure.isAfter(_now())) {
      throw const ApiException('This shuttle has departed.');
    }
    _adjustSeats(_trips[booking.request.tripId]!, booking.request.seats);
    return _bookings[bookingId] = booking.cancel();
  });
}
