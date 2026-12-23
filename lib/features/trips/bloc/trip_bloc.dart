import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../api/app_issue.dart';
import '../data/trip.dart';
import '../data/trip_repository.dart';

class TripState {
  TripState({
    required this.date,
    this.routes = const [],
    this.route,
    this.trips = const [],
    this.loading = false,
    this.error,
  });

  final DateTime date;
  final List<ShuttleRoute> routes;
  final ShuttleRoute? route;
  final List<Trip> trips;
  final bool loading;
  final AppIssue? error;
}

final class TripsRequested {
  const TripsRequested({this.route, this.date, this.routeCode});
  final String? routeCode;
  final ShuttleRoute? route;
  final DateTime? date;
}

class TripBloc extends Bloc<TripsRequested, TripState> {
  TripBloc(this._repository) : super(TripState(date: _repository.now())) {
    on<TripsRequested>(_onTripsRequested);
  }

  final TripRepository _repository;
  int _generation = 0;
  Timer? _refresh;

  @override
  Future<void> close() {
    _refresh?.cancel();
    return super.close();
  }

  Future<void> _onTripsRequested(
    TripsRequested event,
    Emitter<TripState> emit,
  ) async {
    _refresh?.cancel();
    final generation = ++_generation;
    final day = event.date ?? state.date;
    var routes = state.routes;
    var selected = event.route ?? state.route;
    emit(TripState(date: day, routes: routes, route: selected, loading: true));
    try {
      if (routes.isEmpty) routes = await _repository.getRoutes();
      if (routes.isEmpty) throw StateError('No shuttle routes available.');
      if (event.routeCode != null) {
        selected = routes
            .expand((r) => [r, r.reversed])
            .where((r) => r.code == event.routeCode)
            .firstOrNull;
        if (selected == null) {
          if (!emit.isDone && generation == _generation) {
            emit(
              TripState(
                date: day,
                routes: routes,
                error: AppIssue.unknownRoute,
              ),
            );
          }
          return;
        }
      }
      selected ??= routes.first;
      final trips = await _repository.getTrips(selected.id, day);
      if (!emit.isDone && generation == _generation) {
        if (trips.isNotEmpty && !isClosed) {
          _refresh = Timer(
            trips.first.departure.difference(_repository.now()),
            () {
              add(const TripsRequested());
            },
          );
        }
        emit(
          TripState(date: day, routes: routes, route: selected, trips: trips),
        );
      }
    } catch (_) {
      if (!emit.isDone && generation == _generation) {
        emit(
          TripState(
            date: day,
            routes: routes,
            route: selected,
            error: AppIssue.fetchTrips,
          ),
        );
      }
    }
  }
}
