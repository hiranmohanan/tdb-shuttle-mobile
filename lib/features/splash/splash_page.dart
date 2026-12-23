import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../home/home_page.dart';
import '../trips/data/trip_link.dart';
import 'bloc/splash_bloc.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key, this.link, required this.onReady});
  final VoidCallback onReady;
  final TripLink? link;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => SplashBloc()..add(const SplashStarted()),
    child: BlocConsumer<SplashBloc, SplashStatus>(
      listener: (_, status) {
        if (status == SplashStatus.ready) onReady();
      },
      builder: (context, status) {
        if (status == SplashStatus.ready) {
          return HomePage(link: link);
        }
        return Scaffold(
          backgroundColor: Theme.of(context).colorScheme.primary,
          body: const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.directions_bus_rounded,
                  size: 72,
                  color: Colors.white,
                ),
                SizedBox(height: 16),
                Text(
                  'Pilgrim Shuttle',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
