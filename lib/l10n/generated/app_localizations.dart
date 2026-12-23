import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ml.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ml'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Pilgrim Shuttle'**
  String get appTitle;

  /// No description provided for @switchLanguage.
  ///
  /// In en, this message translates to:
  /// **'Change language'**
  String get switchLanguage;

  /// No description provided for @bookSeats.
  ///
  /// In en, this message translates to:
  /// **'Book seats'**
  String get bookSeats;

  /// No description provided for @myBookings.
  ///
  /// In en, this message translates to:
  /// **'My bookings'**
  String get myBookings;

  /// No description provided for @route.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get route;

  /// No description provided for @reverseRoute.
  ///
  /// In en, this message translates to:
  /// **'Reverse route'**
  String get reverseRoute;

  /// No description provided for @todayDepartures.
  ///
  /// In en, this message translates to:
  /// **'Today’s departures'**
  String get todayDepartures;

  /// No description provided for @scheduledDepartures.
  ///
  /// In en, this message translates to:
  /// **'Scheduled departures'**
  String get scheduledDepartures;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @noToday.
  ///
  /// In en, this message translates to:
  /// **'No upcoming trips today'**
  String get noToday;

  /// No description provided for @noTrips.
  ///
  /// In en, this message translates to:
  /// **'No trips available for this date'**
  String get noTrips;

  /// No description provided for @chooseAnother.
  ///
  /// In en, this message translates to:
  /// **'Choose another route or date.'**
  String get chooseAnother;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Show tomorrow'**
  String get tomorrow;

  /// No description provided for @availability.
  ///
  /// In en, this message translates to:
  /// **'{remaining} of {capacity} seats available'**
  String availability(int remaining, int capacity);

  /// No description provided for @bookingSeats.
  ///
  /// In en, this message translates to:
  /// **'Booking seats'**
  String get bookingSeats;

  /// No description provided for @full.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get full;

  /// No description provided for @book.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get book;

  /// No description provided for @pilgrimName.
  ///
  /// In en, this message translates to:
  /// **'Pilgrim name'**
  String get pilgrimName;

  /// No description provided for @mobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobile;

  /// No description provided for @seats.
  ///
  /// In en, this message translates to:
  /// **'Seats (1–{count})'**
  String seats(int count);

  /// No description provided for @bookingFailed.
  ///
  /// In en, this message translates to:
  /// **'Booking failed'**
  String get bookingFailed;

  /// No description provided for @viewTrips.
  ///
  /// In en, this message translates to:
  /// **'View trips'**
  String get viewTrips;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @booking.
  ///
  /// In en, this message translates to:
  /// **'Booking…'**
  String get booking;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm booking'**
  String get confirm;

  /// No description provided for @cancelling.
  ///
  /// In en, this message translates to:
  /// **'Cancelling booking…'**
  String get cancelling;

  /// No description provided for @bookingsFor.
  ///
  /// In en, this message translates to:
  /// **'Bookings for {phone}'**
  String bookingsFor(String phone);

  /// No description provided for @noBookings.
  ///
  /// In en, this message translates to:
  /// **'No bookings found.'**
  String get noBookings;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'{id} · {name} · Seats: {count}'**
  String details(String id, String name, int count);

  /// No description provided for @departed.
  ///
  /// In en, this message translates to:
  /// **'Departed'**
  String get departed;

  /// No description provided for @cancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel {id}?'**
  String cancelTitle(String id);

  /// No description provided for @releaseSeats.
  ///
  /// In en, this message translates to:
  /// **'All seats in this booking will be released.'**
  String get releaseSeats;

  /// No description provided for @keep.
  ///
  /// In en, this message translates to:
  /// **'Keep booking'**
  String get keep;

  /// No description provided for @yesCancel.
  ///
  /// In en, this message translates to:
  /// **'Yes, cancel'**
  String get yesCancel;

  /// No description provided for @cancelBooking.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get cancelBooking;

  /// No description provided for @findBookings.
  ///
  /// In en, this message translates to:
  /// **'Find bookings'**
  String get findBookings;

  /// No description provided for @confirmed.
  ///
  /// In en, this message translates to:
  /// **'Booking {id} confirmed.'**
  String confirmed(String id);

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Booking {id} cancelled. Seats released.'**
  String cancelled(String id);

  /// No description provided for @cancelFailed.
  ///
  /// In en, this message translates to:
  /// **'Cancellation failed for {id}. {reason}'**
  String cancelFailed(String id, String reason);

  /// No description provided for @nirakkal.
  ///
  /// In en, this message translates to:
  /// **'Nirakkal'**
  String get nirakkal;

  /// No description provided for @pamba.
  ///
  /// In en, this message translates to:
  /// **'Pamba'**
  String get pamba;

  /// No description provided for @pampa.
  ///
  /// In en, this message translates to:
  /// **'Pampa'**
  String get pampa;

  /// No description provided for @adoor.
  ///
  /// In en, this message translates to:
  /// **'Adoor'**
  String get adoor;

  /// No description provided for @pathanthitta.
  ///
  /// In en, this message translates to:
  /// **'Pathanthitta'**
  String get pathanthitta;

  /// No description provided for @unavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get unavailable;

  /// No description provided for @nowhere.
  ///
  /// In en, this message translates to:
  /// **'Nowhere'**
  String get nowhere;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the pilgrim’s name'**
  String get nameRequired;

  /// No description provided for @invalidName.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid name without digits or symbols'**
  String get invalidName;

  /// No description provided for @phoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a mobile number'**
  String get phoneRequired;

  /// No description provided for @invalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter 10 digits after +91'**
  String get invalidPhone;

  /// No description provided for @seatsRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the number of seats'**
  String get seatsRequired;

  /// No description provided for @invalidSeats.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number of at least 1'**
  String get invalidSeats;

  /// No description provided for @noSeats.
  ///
  /// In en, this message translates to:
  /// **'No seats available'**
  String get noSeats;

  /// No description provided for @seatsLimit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Only 1 seat available} other{Only {count} seats available}}'**
  String seatsLimit(int count);

  /// No description provided for @unknownRoute.
  ///
  /// In en, this message translates to:
  /// **'This route is unavailable.'**
  String get unknownRoute;

  /// No description provided for @fetchTrips.
  ///
  /// In en, this message translates to:
  /// **'Unable to fetch trips. Please try again.'**
  String get fetchTrips;

  /// No description provided for @unknownTrip.
  ///
  /// In en, this message translates to:
  /// **'Unknown trip.'**
  String get unknownTrip;

  /// No description provided for @reservationFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm your booking. No seats were reserved.'**
  String get reservationFailed;

  /// No description provided for @stillConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Your booking is still confirmed. No seats were released.'**
  String get stillConfirmed;

  /// No description provided for @unknownBooking.
  ///
  /// In en, this message translates to:
  /// **'Unknown booking.'**
  String get unknownBooking;

  /// No description provided for @alreadyCancelled.
  ///
  /// In en, this message translates to:
  /// **'Booking already cancelled.'**
  String get alreadyCancelled;

  /// No description provided for @alreadyDeparted.
  ///
  /// In en, this message translates to:
  /// **'This shuttle has already departed.'**
  String get alreadyDeparted;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Please try again.'**
  String get tryAgain;

  /// No description provided for @chooseRoute.
  ///
  /// In en, this message translates to:
  /// **'Choose a shuttle route'**
  String get chooseRoute;

  /// No description provided for @chooseDate.
  ///
  /// In en, this message translates to:
  /// **'Choose travel date. Selected: {date}'**
  String chooseDate(String date);

  /// No description provided for @bookTrip.
  ///
  /// In en, this message translates to:
  /// **'Book seats on {route} at {time}'**
  String bookTrip(String route, String time);

  /// No description provided for @fullTrip.
  ///
  /// In en, this message translates to:
  /// **'No seats available on {route} at {time}'**
  String fullTrip(String route, String time);

  /// No description provided for @cancelTrip.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking {id} for {route}, {time}'**
  String cancelTrip(String id, String route, String time);

  /// No description provided for @confirmCancel.
  ///
  /// In en, this message translates to:
  /// **'Confirm cancellation of booking {id}'**
  String confirmCancel(String id);

  /// No description provided for @closeBooking.
  ///
  /// In en, this message translates to:
  /// **'Close the booking form'**
  String get closeBooking;

  /// No description provided for @reloadTrips.
  ///
  /// In en, this message translates to:
  /// **'Retry loading departures'**
  String get reloadTrips;

  /// No description provided for @retryBooking.
  ///
  /// In en, this message translates to:
  /// **'Retry booking these seats'**
  String get retryBooking;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ml'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ml':
      return AppLocalizationsMl();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
