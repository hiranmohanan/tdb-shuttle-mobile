import '../features/trips/data/trip.dart';

const routes = [
  ShuttleRoute('1', 'Nirakkal', 'Pamba'),
  ShuttleRoute('2', 'Pamba', 'Pathanthitta'),
  ShuttleRoute('3', 'Nirakkal', 'Adoor'),
  ShuttleRoute('4', 'Pamba', 'Adoor'),
];

const departures = [
  (hour: 6, minute: 0, capacity: 40),
  (hour: 9, minute: 30, capacity: 36),
  (hour: 13, minute: 0, capacity: 40),
  (hour: 17, minute: 30, capacity: 36),
  (hour: 21, minute: 0, capacity: 40),
];
