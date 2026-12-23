import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data/booking_validation.dart';

class MobileNumberField extends StatelessWidget {
  const MobileNumberField({
    super.key,
    required this.onSaved,
    this.initialPhone = '',
    this.enabled = true,
    this.onSearch,
  });

  final ValueChanged<String> onSaved;
  final String initialPhone;
  final bool enabled;
  final VoidCallback? onSearch;

  @override
  Widget build(BuildContext context) {
    const prefix = BookingValidation.countryCode;
    return TextFormField(
      initialValue: initialPhone.startsWith(prefix)
          ? initialPhone.substring(prefix.length)
          : initialPhone,
      enabled: enabled,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      keyboardType: TextInputType.phone,
      textInputAction: onSearch == null
          ? TextInputAction.next
          : TextInputAction.search,
      decoration: const InputDecoration(
        labelText: 'Mobile number',
        floatingLabelBehavior: FloatingLabelBehavior.always,
        prefixText: '$prefix ',
        errorMaxLines: 2,
      ),
      inputFormatters: [
        TextInputFormatter.withFunction((oldValue, newValue) {
          // Accept a pasted Indian number without duplicating the fixed prefix.
          final digits = newValue.text.replaceFirst(RegExp(r'^\+91\s*'), '');
          if (digits == newValue.text) return newValue;
          return TextEditingValue(
            text: digits,
            selection: TextSelection.collapsed(offset: digits.length),
          );
        }),
      ],
      validator: (value) {
        final phone = '$prefix${value ?? ''}';
        return onSearch == null
            ? BookingValidation.phone(phone)
            : BookingValidation.lookupPhone(phone);
      },
      onSaved: (value) => onSaved('$prefix$value'),
      onFieldSubmitted: (_) => onSearch?.call(),
    );
  }
}
