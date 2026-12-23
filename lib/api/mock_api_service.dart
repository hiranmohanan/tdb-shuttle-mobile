import '../features/bookings/data/booking.dart';
import '../features/bookings/data/booking_validation.dart';
import '../features/trips/data/trip.dart';
import 'api_service.dart';
import 'mock_data.dart';

typedef _BookingKey = ({String tripId, String name, String phone, int seats});

_BookingKey _key(BookingRequest request) => (
  tripId: request.tripId,
  name: request.name.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase(),
  phone: request.phone,
  seats: request.seats,
);

class MockApiService implements ApiService {
  MockApiService({
    this.delay = const Duration(milliseconds: 175),
    this.cancellationDelay = const Duration(seconds: 2),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final Duration delay;
  final Duration cancellationDelay;
  final DateTime Function() _now;
  final _trips = <String, Trip>{};
  final _bookings = <String, Booking>{};
  final _pending = <_BookingKey, Future<Booking>>{};
  final _confirmed = <_BookingKey, Booking>{};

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
  Future<Booking> createBooking(BookingRequest request) {
    final key = _key(request);
    // Share the in-flight operation across BLoCs and release it even on failure.
    return _pending.putIfAbsent(
      key,
      () => _call(() => _reserve(key, request)).whenComplete(() {
        _pending.remove(key);
      }),
    );
  }

  Booking _reserve(_BookingKey key, BookingRequest request) {
    // A retry after a lost response must succeed even if the trip is now full.
    final existing = _confirmed[key];
    if (existing != null) return existing;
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
    if (trip.route.id == bookingFailureRoute.id ||
        trip.route.id == bookingFailureRoute.reversed.id) {
      throw const ApiException(
        'Could not confirm your booking. No seats were reserved.',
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
    _confirmed[key] = booking;
    return booking;
  }

  @override
  Future<List<Booking>> getBookings(String phone) => _call(() {
    if (BookingValidation.isCancellationDemo(phone)) {
      return cancellationDemoBookings(_now());
    }
    final error = BookingValidation.phone(phone);
    if (error != null) throw ApiException(error);
    return _bookings.values
        .where((b) => b.request.phone.trim() == phone.trim())
        .toList()
        .reversed
        .toList();
  });

  @override
  Future<Booking> cancelBooking(String bookingId) =>
      Future<Booking>.delayed(cancellationDelay, () {
        if (bookingId == cancellationFailureId) {
          throw const ApiException(
            'Your booking is still confirmed. No seats were released.',
          );
        }
        if (bookingId == departedBookingId) throw const TripDepartedException();
        final booking = _bookings[bookingId];
        if (booking == null) throw const ApiException('Unknown booking.');
        if (booking.cancelled) {
          throw const ApiException('Booking already cancelled.');
        }
        if (!booking.departure.isAfter(_now())) {
          throw const TripDepartedException();
        }
        _confirmed.remove(_key(booking.request));
        _adjustSeats(_trips[booking.request.tripId]!, booking.request.seats);
        return _bookings[bookingId] = booking.cancel();
      });
}
