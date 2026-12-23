import '../../../api/api_service.dart';
import 'trip.dart';

class TripRepository {
  TripRepository(this._api);
  final ApiService _api;

  Future<List<ShuttleRoute>> getRoutes() => _api.getRoutes();

  Future<List<Trip>> getTrips(String routeId, DateTime date) async {
    final trips = await _api.getTrips(routeId, date);
    return trips
        .where((trip) => trip.departure.isAfter(DateTime.now()))
        .toList();
  }
}
