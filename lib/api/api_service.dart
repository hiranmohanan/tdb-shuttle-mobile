import 'app_issue.dart';
import '../features/bookings/data/booking.dart';
import '../features/trips/data/trip.dart';

abstract interface class ApiService {
  Future<List<ShuttleRoute>> getRoutes();
  Future<List<Trip>> getTrips(String routeId, DateTime date);
  Future<Booking> createBooking(BookingRequest request);
  Future<List<Booking>> getBookings(String phone);
  Future<Booking> cancelBooking(String bookingId);
}

class ApiException implements Exception {
  const ApiException(this.issue, {this.available});
  final AppIssue issue;
  final int? available;
  @override
  String toString() => issue.name;
}

class TripDepartedException extends ApiException {
  const TripDepartedException() : super(AppIssue.alreadyDeparted);
}
