import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'api/api_service.dart';
import 'api/mock_api_service.dart';
import 'features/bookings/data/booking_repository.dart';
import 'features/splash/splash_page.dart';
import 'features/trips/data/trip_repository.dart';

void main() => runApp(const ShuttleApp());

class ShuttleApp extends StatelessWidget {
  const ShuttleApp({super.key, this.api, this.now});
  final ApiService? api;
  final DateTime Function()? now;

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider<ApiService>(
        create: (_) => api ?? MockApiService(now: now),
      ),
      RepositoryProvider(
        create: (context) =>
            TripRepository(context.read<ApiService>(), now: now),
      ),
      RepositoryProvider(
        create: (context) => BookingRepository(context.read<ApiService>()),
      ),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pilgrim Shuttle',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff135747)),
        scaffoldBackgroundColor: Colors.white,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: const SplashPage(),
    ),
  );
}
