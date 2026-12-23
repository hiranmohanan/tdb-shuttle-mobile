import 'package:flutter/material.dart';
import 'package:tdb_shuttle_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tdb_shuttle_mobile/api/mock_api_service.dart';
import 'package:tdb_shuttle_mobile/features/bookings/bloc/booking_bloc.dart';
import 'package:tdb_shuttle_mobile/features/bookings/data/booking_repository.dart';
import 'package:tdb_shuttle_mobile/features/bookings/booking_form.dart';
import 'package:tdb_shuttle_mobile/features/bookings/data/booking_validation.dart';
import 'package:tdb_shuttle_mobile/features/trips/data/trip.dart';

void main() {
  test(
    'Names support local scripts and seat counts must be available integers',
    () {
      for (final name in ['അനു', 'A. K. Nair', 'Anne-Marie', "O'Brien"]) {
        expect(BookingValidation.name(name), isNull);
      }
      for (final name in [' ', '123', 'Anu1', '---']) {
        expect(BookingValidation.name(name), isNotNull);
      }
      for (final value in ['', '0', '-1', '1.5', '3', '2a']) {
        expect(BookingValidation.seats(value, 2), isNotNull);
      }
      expect(BookingValidation.seats('2', 2), isNull);
      for (final number in [
        '9876543210',
        '+91987654321',
        '+9198765432100',
        '+441234567890',
        '+91987654321a',
      ]) {
        expect(BookingValidation.phone(number), isNotNull);
      }
      expect(BookingValidation.phone('+919876543210'), isNull);
    },
  );

  testWidgets('Invalid entries block confirmation and show inline errors', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: BlocProvider(
            create: (_) => BookingBloc(BookingRepository(MockApiService())),
            child: BookingForm(
              trip: Trip(
                id: '1',
                route: const ShuttleRoute('1', 'Nirakkal', 'Pamba'),
                departure: DateTime(2030),
                capacity: 40,
                remainingSeats: 2,
              ),
            ),
          ),
        ),
      ),
    );
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '123');
    await tester.enterText(fields.at(1), '98765');
    await tester.enterText(fields.at(2), '3');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm booking'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Enter a valid name'), findsOneWidget);
    expect(find.text('Enter 10 digits after +91'), findsOneWidget);
    expect(find.text('Only 2 seats available'), findsOneWidget);
    await tester.enterText(fields.at(1), '+919876543210');
    await tester.pumpAndSettle();
    expect(find.text('9876543210'), findsOneWidget);
    expect(find.text('Enter 10 digits after +91'), findsNothing);
  });
}
