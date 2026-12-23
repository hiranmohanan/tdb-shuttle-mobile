// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malayalam (`ml`).
class AppLocalizationsMl extends AppLocalizations {
  AppLocalizationsMl([String locale = 'ml']) : super(locale);

  @override
  String get appTitle => 'തീർഥാടകരുടെ ഷട്ടിൽ ബസ്';

  @override
  String get switchLanguage => 'ഭാഷ മാറ്റുക';

  @override
  String get bookSeats => 'സീറ്റ് ബുക്കിങ്';

  @override
  String get myBookings => 'എന്റെ ബുക്കിങ്ങുകൾ';

  @override
  String get route => 'റൂട്ട്';

  @override
  String get reverseRoute => 'യാത്രാദിശ മാറ്റുക';

  @override
  String get todayDepartures => 'ഇന്നത്തെ സർവീസുകൾ';

  @override
  String get scheduledDepartures => 'യാത്രാ സമയങ്ങൾ';

  @override
  String get retry => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String get noToday => 'ഇന്ന് ഇനി സർവീസുകളില്ല';

  @override
  String get noTrips => 'ഈ തീയതിയിൽ സർവീസുകളില്ല';

  @override
  String get chooseAnother => 'മറ്റൊരു റൂട്ടോ തീയതിയോ തിരഞ്ഞെടുക്കുക.';

  @override
  String get tomorrow => 'നാളത്തെ സർവീസുകൾ';

  @override
  String availability(int remaining, int capacity) {
    return 'ആകെ $capacity സീറ്റുകളിൽ $remaining എണ്ണം ലഭ്യമാണ്';
  }

  @override
  String get bookingSeats => 'സീറ്റുകൾ ബുക്ക് ചെയ്യുന്നു';

  @override
  String get full => 'സീറ്റില്ല';

  @override
  String get book => 'ബുക്ക് ചെയ്യുക';

  @override
  String get pilgrimName => 'തീർഥാടകന്റെ പേര്';

  @override
  String get mobile => 'മൊബൈൽ നമ്പർ';

  @override
  String seats(int count) {
    return 'സീറ്റുകൾ (1–$count)';
  }

  @override
  String get bookingFailed => 'ബുക്കിങ് പരാജയപ്പെട്ടു';

  @override
  String get viewTrips => 'യാത്രകൾ കാണുക';

  @override
  String get back => 'തിരികെ';

  @override
  String get booking => 'ബുക്ക് ചെയ്യുന്നു…';

  @override
  String get confirm => 'ബുക്കിങ് ഉറപ്പാക്കുക';

  @override
  String get cancelling => 'ബുക്കിങ് റദ്ദാക്കുന്നു…';

  @override
  String bookingsFor(String phone) {
    return '$phone എന്ന നമ്പറിലെ ബുക്കിങ്ങുകൾ';
  }

  @override
  String get noBookings => 'ബുക്കിങ്ങുകളൊന്നും കണ്ടെത്തിയില്ല.';

  @override
  String details(String id, String name, int count) {
    return '$id · $name · സീറ്റുകൾ: $count';
  }

  @override
  String get departed => 'പുറപ്പെട്ടു';

  @override
  String cancelTitle(String id) {
    return '$id റദ്ദാക്കണോ?';
  }

  @override
  String get releaseSeats =>
      'ഈ ബുക്കിങ്ങിലെ എല്ലാ സീറ്റുകളും മറ്റുള്ളവർക്ക് ലഭ്യമാകും.';

  @override
  String get keep => 'ബുക്കിങ് നിലനിർത്തുക';

  @override
  String get yesCancel => 'അതെ, റദ്ദാക്കുക';

  @override
  String get cancelBooking => 'ബുക്കിങ് റദ്ദാക്കുക';

  @override
  String get findBookings => 'ബുക്കിങ്ങുകൾ തിരയുക';

  @override
  String confirmed(String id) {
    return '$id ബുക്കിങ് സ്ഥിരീകരിച്ചു.';
  }

  @override
  String cancelled(String id) {
    return '$id ബുക്കിങ് റദ്ദാക്കി. സീറ്റുകൾ ഒഴിവായി.';
  }

  @override
  String cancelFailed(String id, String reason) {
    return '$id റദ്ദാക്കാനായില്ല. $reason';
  }

  @override
  String get nirakkal => 'നിലയ്ക്കൽ';

  @override
  String get pamba => 'പമ്പ';

  @override
  String get pampa => 'പമ്പ';

  @override
  String get adoor => 'അടൂർ';

  @override
  String get pathanthitta => 'പത്തനംതിട്ട';

  @override
  String get unavailable => 'ലഭ്യമല്ല';

  @override
  String get nowhere => 'സ്ഥലമില്ല';

  @override
  String get nameRequired => 'തീർഥാടകന്റെ പേര് നൽകുക';

  @override
  String get invalidName => 'അക്കങ്ങളും ചിഹ്നങ്ങളും ഇല്ലാതെ പേര് നൽകുക';

  @override
  String get phoneRequired => 'മൊബൈൽ നമ്പർ നൽകുക';

  @override
  String get invalidPhone => '+91 ന് ശേഷം 10 അക്കങ്ങൾ നൽകുക';

  @override
  String get seatsRequired => 'സീറ്റുകളുടെ എണ്ണം നൽകുക';

  @override
  String get invalidSeats => 'ഒന്നോ അതിലധികമോ പൂർണസംഖ്യ നൽകുക';

  @override
  String get noSeats => 'സീറ്റുകളില്ല';

  @override
  String seatsLimit(int count) {
    return '$count സീറ്റ് മാത്രമേ ലഭ്യമുള്ളൂ';
  }

  @override
  String get unknownRoute => 'ഈ റൂട്ട് ലഭ്യമല്ല.';

  @override
  String get fetchTrips => 'യാത്രാവിവരങ്ങൾ ലഭിച്ചില്ല. വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get unknownTrip => 'യാത്ര കണ്ടെത്തിയില്ല.';

  @override
  String get reservationFailed =>
      'ബുക്കിങ് സ്ഥിരീകരിക്കാനായില്ല. സീറ്റുകളൊന്നും ബുക്ക് ചെയ്തിട്ടില്ല.';

  @override
  String get stillConfirmed =>
      'നിങ്ങളുടെ ബുക്കിങ് നിലവിലുണ്ട്. സീറ്റുകൾ ഒഴിവാക്കിയിട്ടില്ല.';

  @override
  String get unknownBooking => 'ബുക്കിങ് കണ്ടെത്തിയില്ല.';

  @override
  String get alreadyCancelled => 'ബുക്കിങ് നേരത്തേ റദ്ദാക്കിയതാണ്.';

  @override
  String get alreadyDeparted => 'ഈ ബസ് ഇതിനകം പുറപ്പെട്ടു.';

  @override
  String get tryAgain => 'വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get chooseRoute => 'ബസ് റൂട്ട് തിരഞ്ഞെടുക്കുക';

  @override
  String chooseDate(String date) {
    return 'യാത്രാ തീയതി തിരഞ്ഞെടുക്കുക. തിരഞ്ഞെടുത്ത തീയതി: $date';
  }

  @override
  String bookTrip(String route, String time) {
    return '$time ന് പുറപ്പെടുന്ന $route ബസിൽ സീറ്റ് ബുക്ക് ചെയ്യുക';
  }

  @override
  String fullTrip(String route, String time) {
    return '$time ന് പുറപ്പെടുന്ന $route ബസിൽ സീറ്റുകളില്ല';
  }

  @override
  String cancelTrip(String id, String route, String time) {
    return '$route, $time. ബുക്കിങ് $id റദ്ദാക്കുക';
  }

  @override
  String confirmCancel(String id) {
    return '$id ബുക്കിങ് റദ്ദാക്കുന്നത് സ്ഥിരീകരിക്കുക';
  }

  @override
  String get closeBooking => 'ബുക്കിങ് ഫോം അടയ്ക്കുക';

  @override
  String get reloadTrips => 'യാത്രാ സമയങ്ങൾ വീണ്ടും ലഭ്യമാക്കാൻ ശ്രമിക്കുക';

  @override
  String get retryBooking => 'സീറ്റുകൾ വീണ്ടും ബുക്ക് ചെയ്യാൻ ശ്രമിക്കുക';
}
