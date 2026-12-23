import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../l10n/localization.dart';
import '../../widgets/action_hint.dart';
import '../settings/bloc/language_bloc.dart';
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
  Widget build(BuildContext context) {
    final l = context.strings;
    final colors = Theme.of(context).colorScheme;
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final large = scale > 1.3;
    final scrollTabs =
        large || l.localeName == 'ml' || MediaQuery.sizeOf(context).width < 360;
    return MultiBlocProvider(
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
            if (state.message != null &&
                (state.submission == null || state.changed)) {
              ScaffoldMessenger.of(context)
                ..removeCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.sizeOf(context).height * 0.45,
                      ),
                      child: SingleChildScrollView(
                        child: Text(state.message!(context.strings)),
                      ),
                    ),
                    duration: Duration(seconds: large ? 10 : 4),
                    showCloseIcon: large,
                    backgroundColor: state.changed
                        ? null
                        : Theme.of(context).colorScheme.error,
                  ),
                );
            }
          },
          child: Scaffold(
            body: Column(
              children: [
                AnnotatedRegion<SystemUiOverlayStyle>(
                  value: SystemUiOverlayStyle.light.copyWith(
                    statusBarColor: Colors.transparent,
                  ),
                  child: Material(
                    color: colors.primary,
                    child: SafeArea(
                      bottom: false,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              if (ModalRoute.of(context)!.isFirst)
                                Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Icon(
                                    Icons.directions_bus_rounded,
                                    color: colors.onPrimary,
                                  ),
                                )
                              else
                                BackButton(color: colors.onPrimary),
                              if (!large)
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8,
                                    ),
                                    child: Text(
                                      l.appTitle,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            color: colors.onPrimary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                )
                              else
                                const Spacer(),
                              ActionHint(
                                message: l.switchLanguage,
                                child: PopupMenuButton<Locale>(
                                  tooltip: '',
                                  icon: Icon(
                                    Icons.translate,
                                    semanticLabel: l.switchLanguage,
                                    color: colors.onPrimary,
                                  ),
                                  position: PopupMenuPosition.under,
                                  onSelected: (locale) {
                                    if (locale.languageCode == l.localeName) {
                                      return;
                                    }
                                    ScaffoldMessenger.of(context)
                                        .clearSnackBars();
                                    context.read<LanguageBloc>().add(
                                      LanguageSelected(locale),
                                    );
                                  },
                                  itemBuilder: (_) => [
                                    for (final language in const {
                                      'en': 'English',
                                      'ml': 'മലയാളം',
                                    }.entries)
                                      CheckedPopupMenuItem<Locale>(
                                        value: Locale(language.key),
                                        checked: l.localeName == language.key,
                                        child: Text(language.value),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          TabBar(
                            labelColor: colors.onPrimary,
                            unselectedLabelColor: colors.onPrimary.withValues(
                              alpha: 0.85,
                            ),
                            indicatorColor: colors.onPrimary,
                            indicatorWeight: 3,
                            dividerColor: Colors.transparent,
                            isScrollable: scrollTabs,
                            tabAlignment: scrollTabs
                                ? TabAlignment.start
                                : TabAlignment.fill,
                            tabs: [
                              Tab(
                                height: large ? 32 * scale + 16 : 48,
                                child: ActionHint(
                                  message: l.bookSeats,
                                  child: Text(l.bookSeats),
                                ),
                              ),
                              Tab(
                                height: large ? 32 * scale + 16 : 48,
                                child: ActionHint(
                                  message: l.myBookings,
                                  child: Text(l.myBookings),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const Expanded(
                  child: SafeArea(
                    top: false,
                    child: Center(
                      child: SizedBox(
                        width: 600,
                        child: TabBarView(
                          children: [TripsView(), BookingsView()],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
