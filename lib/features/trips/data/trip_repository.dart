import '../../../api/api_service.dart';
import 'trip.dart';

class TripRepository {
  TripRepository(this._api, {DateTime Function()? now})
    : now = now ?? DateTime.now;
  final DateTime Function() now;
  final ApiService _api;

  Future<List<ShuttleRoute>> getRoutes() => _api.getRoutes();

  Future<List<Trip>> getTrips(String routeId, DateTime date) async {
    final trips = await _api.getTrips(routeId, date);
    final currentTime = now();
    return trips.where((trip) => trip.departure.isAfter(currentTime)).toList()
      ..sort((a, b) => a.departure.compareTo(b.departure));
  }
}
