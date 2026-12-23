import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../l10n/localization.dart';
import '../../widgets/action_hint.dart';
import '../bookings/bloc/booking_bloc.dart';
import '../bookings/booking_form.dart';
import 'bloc/trip_bloc.dart';
import 'data/trip.dart';

class TripsView extends StatelessWidget {
  const TripsView({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.strings;
    final large = MediaQuery.textScalerOf(context).scale(14) > 18;
    final state = context.watch<TripBloc>().state;
    final bloc = context.read<TripBloc>();
    final booking = context.watch<BookingBloc>().state;
    final route = state.route;
    final isToday = DateUtils.isSameDay(state.date, DateTime.now());
    final dates = MaterialLocalizations.of(context);
    final dateLabel = dates.formatFullDate(state.date);
    final dateHint = l.chooseDate(dateLabel);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (route != null) ...[
          Row(
            children: [
              Expanded(
                child: ActionHint(
                  message: l.chooseRoute,
                  child: DropdownButtonFormField<String>(
                    key: ValueKey(route.id),
                    initialValue: route.id,
                    isExpanded: true,
                    itemHeight: null,
                    decoration: InputDecoration(labelText: l.route),
                    items: [
                      for (final r in state.routes.expand(
                        (r) => [r, r.reversed],
                      ))
                        DropdownMenuItem(
                          value: r.id,
                          child: Text(l.routeLabel(r)),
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
              ),
              ActionHint(
                message: l.reverseRoute,
                child: IconButton(
                  onPressed: () =>
                      bloc.add(TripsRequested(route: route.reversed)),
                  icon: Icon(Icons.swap_horiz, semanticLabel: l.reverseRoute),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ActionHint(
            message: dateHint,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.calendar_today_outlined, size: 18),
              label: Text(dateLabel, semanticsLabel: dateHint),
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
          ),
          const SizedBox(height: 20),
          Text(
            isToday ? l.todayDepartures : l.scheduledDepartures,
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
          Text(l.issue(state.error!), textAlign: TextAlign.center),
          ActionHint(
            message: l.reloadTrips,
            child: TextButton(
              onPressed: () => bloc.add(const TripsRequested()),
              child: Text(l.retry, semanticsLabel: l.reloadTrips),
            ),
          ),
        ] else if (state.trips.isEmpty) ...[
          const SizedBox(height: 24),
          const Icon(Icons.event_busy_outlined, size: 36),
          const SizedBox(height: 12),
          Text(
            isToday ? l.noToday : l.noTrips,
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(l.chooseAnother, textAlign: TextAlign.center),
          if (isToday)
            ActionHint(
              message: l.tomorrow,
              child: TextButton(
                onPressed: () => bloc.add(
                  TripsRequested(
                    date: DateUtils.addDaysToDate(DateTime.now(), 1),
                  ),
                ),
                child: Text(l.tomorrow),
              ),
            ),
        ] else
          for (final trip in state.trips)
            _TripRow(
              large: large,
              title: Text(
                TimeOfDay.fromDateTime(trip.departure).format(context),
              ),
              subtitle: Text(
                l.availability(trip.remainingSeats, trip.capacity),
              ),
              trailing: _BookButton(trip: trip, booking: booking),
            ),
      ],
    );
  }
}

class _TripRow extends StatelessWidget {
  const _TripRow({
    required this.large,
    required this.title,
    required this.subtitle,
    required this.trailing,
  });
  final bool large;
  final Widget title;
  final Widget subtitle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    if (!large) {
      return ListTile(
        contentPadding: EdgeInsets.zero,
        title: title,
        subtitle: subtitle,
        trailing: trailing,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        title,
        subtitle,
        const SizedBox(height: 8),
        trailing,
        const Divider(),
      ],
    );
  }
}

class _BookButton extends StatelessWidget {
  const _BookButton({required this.trip, required this.booking});

  final Trip trip;
  final BookingState booking;

  @override
  Widget build(BuildContext context) {
    final l = context.strings;
    final route = l.routeLabel(trip.route);
    final time = TimeOfDay.fromDateTime(trip.departure).format(context);
    final full = trip.remainingSeats == 0;
    final submitting = booking.busy && booking.submission?.tripId == trip.id;
    final label = full ? l.fullTrip(route, time) : l.bookTrip(route, time);
    return ActionHint(
      message: submitting ? l.bookingSeats : label,
      child: FilledButton(
        onPressed: booking.busy || booking.cancelling || full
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
        child: submitting
            ? SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  semanticsLabel: l.bookingSeats,
                ),
              )
            : Text(full ? l.full : l.book, semanticsLabel: label),
      ),
    );
  }
}
