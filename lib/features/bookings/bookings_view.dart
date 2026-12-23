import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/booking_bloc.dart';
import 'data/booking.dart';

class BookingsView extends StatelessWidget {
  const BookingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BookingBloc>().state;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _SearchForm(
          key: ValueKey(state.phone),
          phone: state.phone ?? '',
          busy: state.busy,
        ),

        const SizedBox(height: 16),
        if (state.busy)
          const LinearProgressIndicator()
        else if (state.phone != null) ...[
          Text(
            'Bookings for ${state.phone}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (state.bookings.isEmpty) const Text('No bookings found.'),
          for (final booking in state.bookings) _BookingTile(booking),
        ],
      ],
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
        if (booking.cancelled)
          const Text('Cancelled')
        else if (!time.isAfter(DateTime.now()))
          const Text('Departed')
        else
          TextButton(
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('Cancel ${booking.id}?'),
                  content: const Text(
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
  late String phone = widget.phone;
  @override
  Widget build(BuildContext context) {
    final bloc = context.read<BookingBloc>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          initialValue: phone,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.search,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onFieldSubmitted: (value) => bloc.add(BookingsRequested(value)),
          decoration: const InputDecoration(labelText: 'Mobile number'),
          enabled: !widget.busy,
          onChanged: (value) => phone = value,
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: widget.busy
              ? null
              : () => bloc.add(BookingsRequested(phone)),
          child: const Text('Find bookings'),
        ),
      ],
    );
  }
}
