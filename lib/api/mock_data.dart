import '../features/bookings/data/booking.dart';
import '../features/bookings/data/booking_validation.dart';
import '../features/trips/data/trip.dart';

const scheduledRoutes = [
  ShuttleRoute('1', 'Nirakkal', 'Pamba', code: 'NLK-PMB'),
  ShuttleRoute('2', 'Pamba', 'Pathanthitta', code: 'PMB-PTA'),
  ShuttleRoute('3', 'Nirakkal', 'Adoor', code: 'NLK-ADR'),
  ShuttleRoute('4', 'Pamba', 'Adoor', code: 'PMB-ADR'),
];

const emptyRoutes = [
  ShuttleRoute('5', 'Nirakkal', 'Pathanthitta', code: 'NLK-PTA'),
  ShuttleRoute('6', 'Adoor', 'Pathanthitta', code: 'ADR-PTA'),
];

const unavailableRoute = ShuttleRoute(
  '7',
  'Pamba',
  'Unavailable',
  code: 'PMB-UNA',
);
const bookingFailureRoute = ShuttleRoute(
  '8',
  'Pampa',
  'Nowhere',
  code: 'PMB-NOW',
);
const routes = [
  ...scheduledRoutes,
  ...emptyRoutes,
  unavailableRoute,
  bookingFailureRoute,
];

// Daily mock services keyed by directional route ID. Times use a 24-hour clock.
const schedules = <String, List<ScheduledDeparture>>{
  '1': [
    ScheduledDeparture(6, 0, 40),
    ScheduledDeparture(9, 30, 36),
    ScheduledDeparture(13, 0, 40),
    ScheduledDeparture(17, 30, 36),
    ScheduledDeparture(21, 0, 40),
  ],
  '1-return': [
    ScheduledDeparture(7, 15, 40),
    ScheduledDeparture(10, 45, 36),
    ScheduledDeparture(14, 20, 40),
    ScheduledDeparture(18, 50, 36),
    ScheduledDeparture(22, 15, 40),
  ],
  '2': [
    ScheduledDeparture(5, 40, 42),
    ScheduledDeparture(10, 10, 36),
    ScheduledDeparture(15, 25, 42),
    ScheduledDeparture(19, 45, 36),
  ],
  '2-return': [
    ScheduledDeparture(6, 35, 36),
    ScheduledDeparture(11, 50, 42),
    ScheduledDeparture(16, 40, 36),
    ScheduledDeparture(20, 55, 42),
  ],
  '3': [
    ScheduledDeparture(6, 20, 32),
    ScheduledDeparture(12, 15, 40),
    ScheduledDeparture(18, 10, 32),
  ],
  '3-return': [
    ScheduledDeparture(5, 15, 40),
    ScheduledDeparture(11, 25, 32),
    ScheduledDeparture(17, 5, 40),
  ],
  '4': [
    ScheduledDeparture(5, 50, 36),
    ScheduledDeparture(9, 5, 40),
    ScheduledDeparture(14, 35, 36),
    ScheduledDeparture(20, 10, 40),
  ],
  '4-return': [
    ScheduledDeparture(6, 45, 40),
    ScheduledDeparture(11, 10, 36),
    ScheduledDeparture(16, 5, 40),
    ScheduledDeparture(21, 35, 36),
  ],
  '8': [
    ScheduledDeparture(7, 30, 40),
    ScheduledDeparture(15, 30, 36),
    ScheduledDeparture(23, 55, 40),
  ],
  '8-return': [
    ScheduledDeparture(8, 45, 40),
    ScheduledDeparture(16, 45, 36),
    ScheduledDeparture(23, 50, 40),
  ],
};

const cancellationFailureId = 'TDB-DEMO-1';
const departedBookingId = 'TDB-DEMO-2';

// Recompute on every lookup so both scenarios work across midnight and restarts.
List<Booking> cancellationDemoBookings(DateTime now) {
  final route = scheduledRoutes.first;
  final futureDay = DateTime(now.year, now.month, now.day + 3);
  final future = schedules[route.id]!.last.on(futureDay);
  final yesterday = DateTime(now.year, now.month, now.day - 1);
  var latestRoute = route;
  var latest = schedules[route.id]!.last.on(yesterday);
  for (final direction in scheduledRoutes.expand((r) => [r, r.reversed])) {
    for (final slot in schedules[direction.id]!) {
      final today = slot.on(now);
      final departure = today.isAfter(now) ? slot.on(yesterday) : today;
      if (departure.isAfter(latest)) {
        latest = departure;
        latestRoute = direction;
      }
    }
  }

  Booking demo(
    String id,
    ShuttleRoute direction,
    DateTime departure,
  ) => Booking(
    id: id,
    request: BookingRequest(
      tripId: '${direction.id}-${departure.toIso8601String()}',
      name: 'Anu Nair',
      phone:
          '${BookingValidation.countryCode}${BookingValidation.cancellationDemoNumber}',
      seats: 2,
    ),
    route: direction,
    departure: departure,
  );

  return [
    demo(cancellationFailureId, route, future),
    demo(departedBookingId, latestRoute, latest),
  ];
}
