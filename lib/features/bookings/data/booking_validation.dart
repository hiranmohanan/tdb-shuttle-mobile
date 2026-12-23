import '../../../api/app_issue.dart';

abstract final class BookingValidation {
  // Allow local scripts, combining marks, initials and common name separators.
  static final _name = RegExp(
    r"^\p{L}[\p{L}\p{M}\u200C\u200D .’'-]*$",
    unicode: true,
  );
  static const countryCode = '+91';
  static final _phone = RegExp(r'^\+91[0-9]{10}$');

  static AppIssue? name(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return AppIssue.nameRequired;
    if (!_name.hasMatch(text)) {
      return AppIssue.invalidName;
    }
    return null;
  }

  static AppIssue? phone(String? value) {
    final text = value ?? '';
    if (text.isEmpty || text == countryCode) return AppIssue.phoneRequired;
    if (!_phone.hasMatch(text)) return AppIssue.invalidPhone;
    return null;
  }

  // This nine-digit fixture is accepted only by My bookings.
  static const cancellationDemoNumber = '987654322';
  static bool isCancellationDemo(String phone) =>
      phone == cancellationDemoNumber ||
      phone == '$countryCode$cancellationDemoNumber';

  static AppIssue? lookupPhone(String value) =>
      isCancellationDemo(value) ? null : phone(value);

  static AppIssue? seats(String? value, int available) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return AppIssue.seatsRequired;
    final count = int.tryParse(text, radix: 10);
    if (count == null || count < 1 || !RegExp(r'^[0-9]+$').hasMatch(text)) {
      return AppIssue.invalidSeats;
    }
    if (available == 0) return AppIssue.noSeats;
    if (count > available) {
      return AppIssue.seatsLimit;
    }
    return null;
  }
}
