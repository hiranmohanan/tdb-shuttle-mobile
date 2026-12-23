import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../l10n/localization.dart';
import '../../widgets/action_hint.dart';
import 'bloc/booking_bloc.dart';
import 'booking_dialog.dart';
import 'data/booking.dart';
import 'data/booking_repository.dart';
import 'mobile_number_field.dart';

class BookingsView extends StatelessWidget {
  const BookingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.strings;
    final state = context.watch<BookingBloc>().state;

    return RefreshIndicator(
      onRefresh: () async {
        final bloc = context.read<BookingBloc>();
        final phone = bloc.state.phone;
        if (phone == null || bloc.state.busy) return;
        bloc.add(BookingsRequested(phone));
        await bloc.stream.where((s) => !s.busy).take(1).drain<void>();
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          _SearchForm(
            key: ValueKey(state.phone),
            phone: state.phone ?? '',
            busy: state.busy,
          ),

          const SizedBox(height: 16),
          if (state.busy || state.showCancellationProgress)
            const LinearProgressIndicator(),
          if (state.showCancellationProgress) Text(l.cancelling),
          if (state.phone != null) ...[
            Text(
              l.bookingsFor(state.phone!),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (state.bookings.isEmpty &&
                !state.showCancellationProgress &&
                !state.busy)
              Text(l.noBookings),
            for (final booking in state.bookings) _BookingTile(booking),
          ],
        ],
      ),
    );
  }
}

class _BookingTile extends StatelessWidget {
  const _BookingTile(this.booking);
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final l = context.strings;
    final time = booking.departure;
    final cancelLabel = l.cancelTrip(
      booking.id,
      l.routeLabel(booking.route),
      context.tripTime(time),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(),
        Text(
          l.routeLabel(booking.route),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        Text(context.tripTime(time)),
        Text(
          l.details(booking.id, booking.request.name, booking.request.seats),
        ),
        if (!time.isAfter(context.read<BookingRepository>().now()))
          Text(l.departed)
        else
          ActionHint(
            message: cancelLabel,
            child: TextButton(
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => BookingDialog(
                    title: Text(l.cancelTitle(booking.id)),
                    content: Text(
                      '${l.routeLabel(booking.route)}\n'
                      '${context.tripTime(time)}\n\n'
                      '${l.releaseSeats}',
                    ),
                    actions: [
                      ActionHint(
                        message: l.keep,
                        child: TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(l.keep),
                        ),
                      ),
                      ActionHint(
                        message: l.confirmCancel(booking.id),
                        child: FilledButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: Text(
                            l.yesCancel,
                            semanticsLabel: l.confirmCancel(booking.id),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
                if (confirmed == true && context.mounted) {
                  context.read<BookingBloc>().add(
                    BookingCancellationRequested(booking.id),
                  );
                }
              },
              child: Text(l.cancelBooking, semanticsLabel: cancelLabel),
            ),
          ),
      ],
    );
  }
}

class _SearchForm extends StatefulWidget {
  const _SearchForm({super.key, required this.phone, required this.busy});
  final String phone;
  final bool busy;
  @override
  State<_SearchForm> createState() => _SearchFormState();
}

class _SearchFormState extends State<_SearchForm> {
  final _form = GlobalKey<FormState>();
  late String phone;

  void _search() {
    if (widget.busy || !_form.currentState!.validate()) return;
    _form.currentState!.save();
    context.read<BookingBloc>().add(BookingsRequested(phone));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.strings;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MobileNumberField(
            initialPhone: widget.phone,
            enabled: !widget.busy,
            onSaved: (value) => phone = value,
            onSearch: _search,
          ),
          const SizedBox(height: 12),
          ActionHint(
            message: l.findBookings,
            child: FilledButton(
              onPressed: widget.busy ? null : _search,
              child: Text(l.findBookings),
            ),
          ),
        ],
      ),
    );
  }
}
