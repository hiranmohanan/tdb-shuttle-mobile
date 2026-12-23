class ShuttleRoute {
  const ShuttleRoute(this.id, this.origin, this.destination);

  final String id;
  final String origin;
  final String destination;

  String get label => '$origin → $destination';

  ShuttleRoute get reversed => ShuttleRoute(
    id.endsWith('-return') ? id.substring(0, id.length - 7) : '$id-return',
    destination,
    origin,
  );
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
