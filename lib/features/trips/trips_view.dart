import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bookings/bloc/booking_bloc.dart';
import '../bookings/booking_form.dart';
import 'bloc/trip_bloc.dart';

class TripsView extends StatelessWidget {
  const TripsView({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TripBloc>().state;
    final bloc = context.read<TripBloc>();
    final booking = context.watch<BookingBloc>().state;
    final route = state.route;
    final isToday = DateUtils.isSameDay(state.date, DateTime.now());
    final dates = MaterialLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (route != null) ...[
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  key: ValueKey(route.id),
                  initialValue: route.id,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Route'),
                  items: [
                    for (final r in state.routes.expand((r) => [r, r.reversed]))
                      DropdownMenuItem(
                        value: r.id,
                        child: Text(r.label, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (value) => bloc.add(
                    TripsRequested(
                      route: state.routes
                          .expand((r) => [r, r.reversed])
                          .firstWhere((r) => r.id == value),
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Reverse route',
                onPressed: () =>
                    bloc.add(TripsRequested(route: route.reversed)),
                icon: const Icon(Icons.swap_horiz),
              ),
            ],
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            icon: const Icon(Icons.calendar_today_outlined, size: 18),
            label: Text(dates.formatFullDate(state.date)),
            onPressed: () async {
              final today = DateUtils.dateOnly(DateTime.now());
              final limit = DateTime(today.year + 1, today.month, today.day);
              final date = await showDatePicker(
                context: context,
                firstDate: today,
                initialDate: state.date.isBefore(today) ? today : state.date,
                lastDate: state.date.isAfter(limit) ? state.date : limit,
              );
              if (date != null && context.mounted) {
                bloc.add(TripsRequested(date: date));
              }
            },
          ),
          const SizedBox(height: 20),
          Text(
            isToday ? 'Today’s departures' : 'Scheduled departures',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const Divider(),
        ],
        if (state.loading)
          const LinearProgressIndicator()
        else if (state.error != null) ...[
          const SizedBox(height: 24),
          Icon(
            Icons.cloud_off_outlined,
            size: 36,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: 12),
          Text(state.error!, textAlign: TextAlign.center),
          TextButton(
            onPressed: () => bloc.add(const TripsRequested()),
            child: const Text('Retry'),
          ),
        ] else if (state.trips.isEmpty) ...[
          const SizedBox(height: 24),
          const Icon(Icons.event_busy_outlined, size: 36),
          const SizedBox(height: 12),
          Text(
            isToday
                ? 'No upcoming trips today'
                : 'No trips available for this date',
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          const Text(
            'Choose another route or date.',
            textAlign: TextAlign.center,
          ),
          if (isToday)
            TextButton(
              onPressed: () => bloc.add(
                TripsRequested(
                  date: DateUtils.addDaysToDate(DateTime.now(), 1),
                ),
              ),
              child: const Text('Show tomorrow'),
            ),
        ] else
          for (final trip in state.trips)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                TimeOfDay.fromDateTime(trip.departure).format(context),
              ),
              subtitle: Text(
                '${trip.remainingSeats} of ${trip.capacity} seats available',
              ),
              trailing: FilledButton(
                onPressed:
                    booking.busy ||
                        booking.cancelling ||
                        trip.remainingSeats == 0
                    ? null
                    : () {
                        final bookingBloc = context.read<BookingBloc>();
                        showDialog<void>(
                          context: context,
                          barrierDismissible: false,
                          builder: (_) => BlocProvider.value(
                            value: bookingBloc,
                            child: BookingForm(trip: trip),
                          ),
                        );
                      },
                child: booking.busy && booking.submission?.tripId == trip.id
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          semanticsLabel: 'Booking seats',
                        ),
                      )
                    : Text(trip.remainingSeats == 0 ? 'Full' : 'Book'),
              ),
            ),
      ],
    );
  }
}
