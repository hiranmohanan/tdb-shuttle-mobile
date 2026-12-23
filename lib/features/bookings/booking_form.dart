import 'package:flutter/material.dart';

import '../trips/data/trip.dart';
import 'data/booking.dart';
import 'data/booking_validation.dart';
import 'mobile_number_field.dart';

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
              autovalidateMode: AutovalidateMode.onUserInteraction,
              decoration: const InputDecoration(
                errorMaxLines: 3,
                labelText: 'Pilgrim name',
              ),
              textCapitalization: TextCapitalization.words,
              validator: BookingValidation.name,
              onSaved: (value) => name = value!.trim(),
            ),
            const SizedBox(height: 16),
            MobileNumberField(onSaved: (value) => phone = value),
            const SizedBox(height: 16),
            TextFormField(
              autovalidateMode: AutovalidateMode.onUserInteraction,
              initialValue: '1',
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                errorMaxLines: 3,
                labelText: 'Seats (1–${trip.remainingSeats})',
              ),
              validator: (value) =>
                  BookingValidation.seats(value, trip.remainingSeats),
              onSaved: (value) => seats = int.parse(value!.trim()),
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
            if (ModalRoute.isCurrentOf(context) != true ||
                !_form.currentState!.validate()) {
              return;
            }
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
