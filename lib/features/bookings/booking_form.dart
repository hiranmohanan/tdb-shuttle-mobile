import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../trips/data/trip.dart';
import 'bloc/booking_bloc.dart';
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
  BookingRequest? _submitted;

  void _submit() {
    if (ModalRoute.isCurrentOf(context) != true ||
        !_form.currentState!.validate()) {
      return;
    }
    _form.currentState!.save();
    FocusScope.of(context).unfocus();
    final request = BookingRequest(
      tripId: widget.trip.id,
      name: name,
      phone: phone,
      seats: seats,
    );
    _submitted = request;
    context.read<BookingBloc>().add(BookingSubmitted(request));
  }

  @override
  Widget build(BuildContext context) {
    final trip = widget.trip;
    return BlocConsumer<BookingBloc, BookingState>(
      listenWhen: (_, state) =>
          state.changed &&
          _submitted != null &&
          identical(state.submission, _submitted),
      listener: (context, state) {
        final route = ModalRoute.of(context)!;
        if (route.isCurrent) {
          Navigator.pop(context);
        } else if (route.isActive) {
          // A deep link may have opened a new page above this dialog.
          Navigator.of(context).removeRoute(route);
        }
      },
      builder: (context, state) {
        final failed =
            _submitted != null &&
            identical(state.submission, _submitted) &&
            !state.busy &&
            !state.changed;
        final departed = failed && state.tripDeparted;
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
                Text(
                  '${trip.remainingSeats} of ${trip.capacity} seats available',
                ),
                const SizedBox(height: 20),
                TextFormField(
                  enabled: !state.busy,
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
                MobileNumberField(
                  enabled: !state.busy,
                  onSaved: (value) => phone = value,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  enabled: !state.busy,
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
                if (failed) const SizedBox(height: 12),
                if (failed)
                  Semantics(
                    liveRegion: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Booking failed',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(state.message!),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(departed ? 'View trips' : 'Back'),
            ),
            if (!departed)
              FilledButton(
                onPressed: state.busy ? null : _submit,
                child: Text(
                  state.busy
                      ? 'Booking…'
                      : failed
                      ? 'Retry'
                      : 'Confirm booking',
                ),
              ),
          ],
        );
      },
    );
  }
}
