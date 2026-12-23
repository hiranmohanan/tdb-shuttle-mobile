import '../../trips/data/trip.dart';

class BookingRequest {
  const BookingRequest({
    required this.tripId,
    required this.name,
    required this.phone,
    required this.seats,
  });

  final String tripId;
  final String name;
  final String phone;
  final int seats;

  static bool validPhone(String value) =>
      RegExp(r'^\d{10}$').hasMatch(value.trim());
}

class Booking {
  const Booking({
    required this.id,
    required this.request,
    required this.route,
    required this.departure,
    this.cancelled = false,
  });

  final String id;
  final BookingRequest request;
  final ShuttleRoute route;
  final DateTime departure;
  final bool cancelled;

  Booking cancel() => Booking(
    id: id,
    request: request,
    route: route,
    departure: departure,
    cancelled: true,
  );
}
