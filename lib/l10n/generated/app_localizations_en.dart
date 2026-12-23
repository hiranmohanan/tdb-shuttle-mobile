// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Pilgrim Shuttle';

  @override
  String get switchLanguage => 'Change language';

  @override
  String get bookSeats => 'Book seats';

  @override
  String get myBookings => 'My bookings';

  @override
  String get route => 'Route';

  @override
  String get reverseRoute => 'Reverse route';

  @override
  String get todayDepartures => 'Today’s departures';

  @override
  String get scheduledDepartures => 'Scheduled departures';

  @override
  String get retry => 'Retry';

  @override
  String get noToday => 'No upcoming trips today';

  @override
  String get noTrips => 'No trips available for this date';

  @override
  String get chooseAnother => 'Choose another route or date.';

  @override
  String get tomorrow => 'Show tomorrow';

  @override
  String availability(int remaining, int capacity) {
    return '$remaining of $capacity seats available';
  }

  @override
  String get bookingSeats => 'Booking seats';

  @override
  String get full => 'Full';

  @override
  String get book => 'Book';

  @override
  String get pilgrimName => 'Pilgrim name';

  @override
  String get mobile => 'Mobile number';

  @override
  String seats(int count) {
    return 'Seats (1–$count)';
  }

  @override
  String get bookingFailed => 'Booking failed';

  @override
  String get viewTrips => 'View trips';

  @override
  String get back => 'Back';

  @override
  String get booking => 'Booking…';

  @override
  String get confirm => 'Confirm booking';

  @override
  String get cancelling => 'Cancelling booking…';

  @override
  String bookingsFor(String phone) {
    return 'Bookings for $phone';
  }

  @override
  String get noBookings => 'No bookings found.';

  @override
  String details(String id, String name, int count) {
    return '$id · $name · Seats: $count';
  }

  @override
  String get departed => 'Departed';

  @override
  String cancelTitle(String id) {
    return 'Cancel $id?';
  }

  @override
  String get releaseSeats => 'All seats in this booking will be released.';

  @override
  String get keep => 'Keep booking';

  @override
  String get yesCancel => 'Yes, cancel';

  @override
  String get cancelBooking => 'Cancel booking';

  @override
  String get findBookings => 'Find bookings';

  @override
  String confirmed(String id) {
    return 'Booking $id confirmed.';
  }

  @override
  String cancelled(String id) {
    return 'Booking $id cancelled. Seats released.';
  }

  @override
  String cancelFailed(String id, String reason) {
    return 'Cancellation failed for $id. $reason';
  }

  @override
  String get nirakkal => 'Nirakkal';

  @override
  String get pamba => 'Pamba';

  @override
  String get pampa => 'Pampa';

  @override
  String get adoor => 'Adoor';

  @override
  String get pathanthitta => 'Pathanthitta';

  @override
  String get unavailable => 'Unavailable';

  @override
  String get nowhere => 'Nowhere';

  @override
  String get nameRequired => 'Enter the pilgrim’s name';

  @override
  String get invalidName => 'Enter a valid name without digits or symbols';

  @override
  String get phoneRequired => 'Enter a mobile number';

  @override
  String get invalidPhone => 'Enter 10 digits after +91';

  @override
  String get seatsRequired => 'Enter the number of seats';

  @override
  String get invalidSeats => 'Enter a whole number of at least 1';

  @override
  String get noSeats => 'No seats available';

  @override
  String seatsLimit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Only $count seats available',
      one: 'Only 1 seat available',
    );
    return '$_temp0';
  }

  @override
  String get unknownRoute => 'This route is unavailable.';

  @override
  String get fetchTrips => 'Unable to fetch trips. Please try again.';

  @override
  String get unknownTrip => 'Unknown trip.';

  @override
  String get reservationFailed =>
      'Could not confirm your booking. No seats were reserved.';

  @override
  String get stillConfirmed =>
      'Your booking is still confirmed. No seats were released.';

  @override
  String get unknownBooking => 'Unknown booking.';

  @override
  String get alreadyCancelled => 'Booking already cancelled.';

  @override
  String get alreadyDeparted => 'This shuttle has already departed.';

  @override
  String get tryAgain => 'Please try again.';

  @override
  String get chooseRoute => 'Choose a shuttle route';

  @override
  String chooseDate(String date) {
    return 'Choose travel date. Selected: $date';
  }

  @override
  String bookTrip(String route, String time) {
    return 'Book seats on $route at $time';
  }

  @override
  String fullTrip(String route, String time) {
    return 'No seats available on $route at $time';
  }

  @override
  String cancelTrip(String id, String route, String time) {
    return 'Cancel booking $id for $route, $time';
  }

  @override
  String confirmCancel(String id) {
    return 'Confirm cancellation of booking $id';
  }

  @override
  String get closeBooking => 'Close the booking form';

  @override
  String get reloadTrips => 'Retry loading departures';

  @override
  String get retryBooking => 'Retry booking these seats';
}
