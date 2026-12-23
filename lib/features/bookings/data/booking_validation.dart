abstract final class BookingValidation {
  // Allow local scripts, combining marks, initials and common name separators.
  static final _name = RegExp(
    r"^\p{L}[\p{L}\p{M}\u200C\u200D .’'-]*$",
    unicode: true,
  );
  static const countryCode = '+91';
  static final _phone = RegExp(r'^\+91[0-9]{10}$');

  static String? name(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter the pilgrim’s name';
    if (!_name.hasMatch(text)) {
      return 'Enter a valid name without digits or symbols';
    }
    return null;
  }

  static String? phone(String? value) {
    final text = value ?? '';
    if (text.isEmpty || text == countryCode) return 'Enter a mobile number';
    if (!_phone.hasMatch(text)) return 'Enter 10 digits after +91';
    return null;
  }

  // This nine-digit fixture is accepted only by My bookings.
  static const cancellationDemoNumber = '987654322';
  static bool isCancellationDemo(String phone) =>
      phone == cancellationDemoNumber ||
      phone == '$countryCode$cancellationDemoNumber';

  static String? lookupPhone(String value) =>
      isCancellationDemo(value) ? null : phone(value);

  static String? seats(String? value, int available) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter the number of seats';
    final count = int.tryParse(text, radix: 10);
    if (count == null || count < 1 || !RegExp(r'^[0-9]+$').hasMatch(text)) {
      return 'Enter a whole number of at least 1';
    }
    if (available == 0) return 'No seats available';
    if (count > available) {
      return 'Only $available ${available == 1 ? "seat" : "seats"} available';
    }
    return null;
  }
}
