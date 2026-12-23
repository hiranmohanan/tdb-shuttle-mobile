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
