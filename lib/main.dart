import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api/api_service.dart';
import 'api/mock_api_service.dart';
import 'features/bookings/data/booking_repository.dart';
import 'features/home/home_page.dart';
import 'features/settings/bloc/language_bloc.dart';
import 'features/splash/splash_page.dart';
import 'features/trips/data/trip_link.dart';
import 'features/trips/data/trip_repository.dart';
import 'l10n/generated/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  runApp(ShuttleApp(preferences: preferences));
}

class ShuttleApp extends StatefulWidget {
  const ShuttleApp({super.key, this.api, this.now, this.preferences});
  final SharedPreferences? preferences;
  final ApiService? api;
  final DateTime Function()? now;

  @override
  State<ShuttleApp> createState() => _ShuttleAppState();
}

// Register before MaterialApp to handle both the native initial route and
// subsequent navigation messages, including iOS links during splash.
class _ShuttleAppState extends State<ShuttleApp> with WidgetsBindingObserver {
  final _navigator = GlobalKey<NavigatorState>();
  TripLink? _initialLink;
  bool _homeReady = false;

  @override
  void initState() {
    super.initState();
    final binding = WidgetsBinding.instance;
    binding.addObserver(this);
    final initial = Uri.tryParse(binding.platformDispatcher.defaultRouteName);
    if (initial != null) _initialLink = TripLink.parse(initial);
  }

  @override
  Future<bool> didPushRouteInformation(RouteInformation information) async {
    final uri = information.uri;
    if (uri.scheme != 'tdbshuttle') return false;
    final link = TripLink.parse(uri);
    if (link == null) return true;
    final navigator = _navigator.currentState;
    if (!_homeReady || navigator == null) {
      setState(() => _initialLink = link);
    } else {
      // Keep the user's selected route, tab and any booking draft underneath.
      navigator.push<void>(
        MaterialPageRoute(builder: (_) => HomePage(link: link)),
      );
    }
    return true;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider<ApiService>(
        create: (_) => widget.api ?? MockApiService(now: widget.now),
      ),
      RepositoryProvider(
        create: (context) =>
            TripRepository(context.read<ApiService>(), now: widget.now),
      ),
      RepositoryProvider(
        create: (context) =>
            BookingRepository(context.read<ApiService>(), now: widget.now),
      ),
    ],
    child: BlocProvider(
      create: (_) => LanguageBloc(widget.preferences),
      child: BlocBuilder<LanguageBloc, Locale?>(
        builder: (context, locale) => MaterialApp(
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          debugShowCheckedModeBanner: false,
          onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xff135747),
            ),
            scaffoldBackgroundColor: Colors.white,
            inputDecorationTheme: const InputDecorationTheme(
              border: OutlineInputBorder(),
            ),
          ),
          navigatorKey: _navigator,
          home: SplashPage(
            link: _initialLink,
            onReady: () => _homeReady = true,
          ),
        ),
      ),
    ),
  );
}
