import 'package:flutter/material.dart';

import '../api/app_issue.dart';
import '../features/trips/data/trip.dart';
import 'generated/app_localizations.dart';

extension LocalizedContext on BuildContext {
  AppLocalizations get strings => AppLocalizations.of(this);

  bool get separateFieldLabels =>
      strings.localeName == 'ml' ||
      MediaQuery.textScalerOf(this).scale(16) > 18;

  String tripTime(DateTime departure) {
    final date = MaterialLocalizations.of(this).formatMediumDate(departure);
    final time = TimeOfDay.fromDateTime(departure).format(this);
    return '$date · $time';
  }
}

extension ShuttleStrings on AppLocalizations {
  String stop(String name) => switch (name) {
    'Nirakkal' => nirakkal,
    'Pamba' => pamba,
    'Pampa' => pampa,
    'Adoor' => adoor,
    'Pathanthitta' => pathanthitta,
    'Unavailable' => unavailable,
    'Nowhere' => nowhere,
    _ => name,
  };

  String routeLabel(ShuttleRoute route) =>
      '${stop(route.origin)} → ${stop(route.destination)}';

  String? validation(AppIssue? error, {int? available}) =>
      error == null ? null : issue(error, available: available);

  String issue(AppIssue issue, {int? available}) => switch (issue) {
    AppIssue.nameRequired => nameRequired,
    AppIssue.invalidName => invalidName,
    AppIssue.phoneRequired => phoneRequired,
    AppIssue.invalidPhone => invalidPhone,
    AppIssue.seatsRequired => seatsRequired,
    AppIssue.invalidSeats => invalidSeats,
    AppIssue.noSeats => noSeats,
    AppIssue.seatsLimit => available == null ? noSeats : seatsLimit(available),
    AppIssue.unknownRoute => unknownRoute,
    AppIssue.fetchTrips => fetchTrips,
    AppIssue.unknownTrip => unknownTrip,
    AppIssue.reservationFailed => reservationFailed,
    AppIssue.stillConfirmed => stillConfirmed,
    AppIssue.unknownBooking => unknownBooking,
    AppIssue.alreadyCancelled => alreadyCancelled,
    AppIssue.alreadyDeparted => alreadyDeparted,
    AppIssue.tryAgain => tryAgain,
  };
}
