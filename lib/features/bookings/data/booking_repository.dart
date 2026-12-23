import '../../../api/api_service.dart';
import 'booking.dart';

class BookingRepository {
  BookingRepository(this._api, {DateTime Function()? now})
    : now = now ?? DateTime.now;
  final DateTime Function() now;
  final ApiService _api;

  Future<Booking> createBooking(BookingRequest request) =>
      _api.createBooking(request);
  Future<List<Booking>> getBookings(String phone) =>
      _api.getBookings(phone.trim());
  Future<Booking> cancelBooking(String id) => _api.cancelBooking(id);
}
