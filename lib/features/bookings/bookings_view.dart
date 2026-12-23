import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/booking_bloc.dart';
import 'data/booking.dart';
import 'data/booking_repository.dart';
import 'mobile_number_field.dart';

class BookingsView extends StatelessWidget {
  const BookingsView({super.key});

  @override
  Widget build(BuildContext context) {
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
          if (state.showCancellationProgress) const Text('Cancelling booking…'),
          if (state.phone != null) ...[
            Text(
              'Bookings for ${state.phone}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (state.bookings.isEmpty &&
                !state.showCancellationProgress &&
                !state.busy)
              const Text('No bookings found.'),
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
    final time = booking.departure;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(),
        Text(
          booking.route.label,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        Text(
          '${MaterialLocalizations.of(context).formatMediumDate(time)} · ${TimeOfDay.fromDateTime(time).format(context)}',
        ),
        Text(
          '${booking.id} · ${booking.request.name} · Seats: ${booking.request.seats}',
        ),
        if (!time.isAfter(context.read<BookingRepository>().now()))
          const Text('Departed')
        else
          TextButton(
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('Cancel ${booking.id}?'),
                  content: Text(
                    '${booking.route.label}\n'
                    '${MaterialLocalizations.of(context).formatMediumDate(time)} · ${TimeOfDay.fromDateTime(time).format(context)}\n\n'
                    'All seats in this booking will be released.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Keep booking'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Yes, cancel'),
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
            child: const Text('Cancel booking'),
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
          FilledButton(
            onPressed: widget.busy ? null : _search,
            child: const Text('Find bookings'),
          ),
        ],
      ),
    );
  }
}
