import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bookings/bloc/booking_bloc.dart';
import '../bookings/bookings_view.dart';
import '../bookings/data/booking_repository.dart';
import '../trips/bloc/trip_bloc.dart';
import '../trips/data/trip_repository.dart';
import '../trips/data/trip_link.dart';
import '../trips/trips_view.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, this.link});
  final TripLink? link;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) => TripBloc(context.read<TripRepository>())
          ..add(TripsRequested(routeCode: link?.routeCode, date: link?.date)),
      ),
      BlocProvider(
        create: (context) => BookingBloc(context.read<BookingRepository>()),
      ),
    ],
    child: DefaultTabController(
      length: 2,
      child: BlocListener<BookingBloc, BookingState>(
        listener: (context, state) {
          if (state.changed || state.tripDeparted) {
            context.read<TripBloc>().add(const TripsRequested());
          }
          if (state.tripDeparted) {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            showDialog<void>(
              context: context,
              builder: (dialogContext) => AlertDialog(
                icon: const Icon(Icons.departure_board_outlined),
                title: const Text('Booking failed'),
                content: Text(
                  '${state.message} No seats were booked. Please choose another departure.',
                ),
                actions: [
                  FilledButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                      DefaultTabController.of(context).animateTo(0);
                    },
                    child: const Text('View trips'),
                  ),
                ],
              ),
            );
          } else if (state.message != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.message!)));
          }
        },
        child: Scaffold(
          appBar: AppBar(
            leading: ModalRoute.of(context)!.isFirst
                ? const Icon(Icons.directions_bus_rounded)
                : const BackButton(),
            title: const Text('Pilgrim Shuttle'),
            centerTitle: false,
            bottom: const TabBar(
              tabs: [
                Tab(text: 'Book seats'),
                Tab(text: 'My bookings'),
              ],
            ),
          ),
          body: const SafeArea(
            child: Center(
              child: SizedBox(
                width: 600,
                child: TabBarView(children: [TripsView(), BookingsView()]),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
