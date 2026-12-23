import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../l10n/localization.dart';
import '../../widgets/action_hint.dart';
import '../trips/data/trip.dart';
import 'bloc/booking_bloc.dart';
import 'booking_dialog.dart';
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
    final l = context.strings;
    final trip = widget.trip;
    final separateLabel = context.separateFieldLabels;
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
        final closeLabel = departed ? l.viewTrips : l.closeBooking;
        final submitLabel = state.busy
            ? l.booking
            : failed
            ? l.retryBooking
            : l.confirm;
        return BookingDialog(
          title: Text(l.routeLabel(trip.route)),
          content: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(context.tripTime(trip.departure)),
                const SizedBox(height: 4),
                Text(l.availability(trip.remainingSeats, trip.capacity)),
                const SizedBox(height: 20),
                if (separateLabel) Text(l.pilgrimName),
                TextFormField(
                  enabled: !state.busy,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  decoration: InputDecoration(
                    errorMaxLines: 12,
                    labelText: separateLabel ? null : l.pilgrimName,
                  ),
                  textCapitalization: TextCapitalization.words,
                  validator: (value) =>
                      l.validation(BookingValidation.name(value)),
                  onSaved: (value) => name = value!.trim(),
                ),
                const SizedBox(height: 16),
                MobileNumberField(
                  enabled: !state.busy,
                  onSaved: (value) => phone = value,
                ),
                const SizedBox(height: 16),
                if (separateLabel) Text(l.seats(trip.remainingSeats)),
                TextFormField(
                  enabled: !state.busy,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  initialValue: '1',
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    errorMaxLines: 12,
                    labelText: separateLabel
                        ? null
                        : l.seats(trip.remainingSeats),
                  ),
                  validator: (value) => l.validation(
                    BookingValidation.seats(value, trip.remainingSeats),
                    available: trip.remainingSeats,
                  ),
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
                          l.bookingFailed,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(state.message!(context.strings)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            ActionHint(
              message: closeLabel,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  departed ? l.viewTrips : l.back,
                  semanticsLabel: closeLabel,
                ),
              ),
            ),
            if (!departed)
              ActionHint(
                message: submitLabel,
                child: FilledButton(
                  onPressed: state.busy ? null : _submit,
                  child: Text(
                    state.busy
                        ? l.booking
                        : failed
                        ? l.retry
                        : l.confirm,
                    semanticsLabel: submitLabel,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
