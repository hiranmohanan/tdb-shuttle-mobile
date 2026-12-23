import '../features/bookings/data/booking.dart';
import '../features/bookings/data/booking_validation.dart';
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
    if (routeId == unavailableRoute.id ||
        routeId == unavailableRoute.reversed.id) {
      throw const ApiException('Unable to fetch trips for this route.');
    }
    final result = <Trip>[];
    for (final slot in schedules[route.id] ?? const <ScheduledDeparture>[]) {
      final time = slot.on(date);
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
      throw const TripDepartedException();
    }
    final error =
        BookingValidation.name(request.name) ??
        BookingValidation.phone(request.phone) ??
        BookingValidation.seats(request.seats.toString(), trip.remainingSeats);
    if (error != null) throw ApiException(error);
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
    final error = BookingValidation.phone(phone);
    if (error != null) throw ApiException(error);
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
      throw const TripDepartedException();
    }
    _adjustSeats(_trips[booking.request.tripId]!, booking.request.seats);
    return _bookings[bookingId] = booking.cancel();
  });
}
