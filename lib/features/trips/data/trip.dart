class ShuttleRoute {
  const ShuttleRoute(this.id, this.origin, this.destination, {this.code});

  final String id;
  final String origin;
  final String destination;
  final String? code;

  String get label => '$origin → $destination';

  ShuttleRoute get reversed => ShuttleRoute(
    id.endsWith('-return') ? id.substring(0, id.length - 7) : '$id-return',
    destination,
    origin,
    code: code?.split("-").reversed.join("-"),
  );
}

/// A recurring departure in the local service timetable.
class ScheduledDeparture {
  const ScheduledDeparture(this.hour, this.minute, this.capacity)
    : assert(hour >= 0 && hour < 24),
      assert(minute >= 0 && minute < 60),
      assert(capacity > 0);

  final int hour;
  final int minute;
  final int capacity;

  DateTime on(DateTime day) =>
      DateTime(day.year, day.month, day.day, hour, minute);
}

class Trip {
  const Trip({
    required this.id,
    required this.route,
    required this.departure,
    required this.capacity,
    required this.remainingSeats,
  });

  final String id;
  final ShuttleRoute route;
  final DateTime departure;
  final int capacity;
  final int remainingSeats;
}
