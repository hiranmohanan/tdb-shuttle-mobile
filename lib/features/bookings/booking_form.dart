import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../trips/data/trip.dart';
import 'data/booking.dart';

class BookingForm extends StatefulWidget {
  const BookingForm({super.key, required this.trip});
  final Trip trip;

  @override
  State<BookingForm> createState() => _BookingFormState();
}

class _BookingFormState extends State<BookingForm> {
  final _form = GlobalKey<FormState>();
  String name = '';
  String phone = '';
  int seats = 1;

  @override
  Widget build(BuildContext context) {
    final trip = widget.trip;
    return AlertDialog(
      scrollable: true,
      title: Text(trip.route.label),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${MaterialLocalizations.of(context).formatMediumDate(trip.departure)} · ${TimeOfDay.fromDateTime(trip.departure).format(context)}',
            ),
            const SizedBox(height: 4),
            Text('${trip.remainingSeats} of ${trip.capacity} seats available'),
            const SizedBox(height: 20),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Pilgrim name'),
              textCapitalization: TextCapitalization.words,
              validator: (value) =>
                  value!.trim().isEmpty ? 'Enter a name' : null,
              onSaved: (value) => name = value!.trim(),
            ),
            const SizedBox(height: 16),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Mobile number'),
              keyboardType: TextInputType.phone,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (value) =>
                  BookingRequest.validPhone(value!) ? null : 'Enter 10 digits',
              onSaved: (value) => phone = value!,
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: '1',
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Seats (1–${trip.remainingSeats})',
              ),
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (value) {
                final count = int.tryParse(value!) ?? 0;
                return count < 1 || count > trip.remainingSeats
                    ? 'Check seat count'
                    : null;
              },
              onSaved: (value) => seats = int.parse(value!),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Back'),
        ),
        FilledButton(
          onPressed: () {
            if (!_form.currentState!.validate()) return;
            _form.currentState!.save();
            Navigator.pop(
              context,
              BookingRequest(
                tripId: trip.id,
                name: name,
                phone: phone,
                seats: seats,
              ),
            );
          },
          child: const Text('Confirm booking'),
        ),
      ],
    );
  }
}
