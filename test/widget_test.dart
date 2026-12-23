import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tdb_shuttle_mobile/main.dart';

void main() {
  testWidgets('Splash lasts two seconds and home supports both directions', (
    tester,
  ) async {
    await tester.pumpWidget(const ShuttleApp());
    await tester.pump(const Duration(milliseconds: 1999));
    expect(find.text('Book seats'), findsNothing);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump();
    expect(find.text('Book seats'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Nirakkal → Pamba').hitTestable(), findsOneWidget);
    expect(find.text('Today’s departures'), findsOneWidget);
    await tester.tap(find.byTooltip('Reverse route'));
    await tester.pumpAndSettle();
    expect(find.text('Pamba → Nirakkal').hitTestable(), findsOneWidget);
    if (find.text('Show tomorrow').evaluate().isNotEmpty) {
      await tester.tap(find.text('Show tomorrow'));
      await tester.pumpAndSettle();
    }
    final trip = tester.widget<ListTile>(find.byType(ListTile).first);
    final departure = (trip.title! as Text).data!;
    final availability = (trip.subtitle! as Text).data!;
    await tester.tap(find.text('Book').first);
    await tester.pumpAndSettle();
    final dialog = find.byType(AlertDialog);
    expect(
      find.descendant(of: dialog, matching: find.textContaining(departure)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.text(availability)),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextFormField).at(0), 'Anu');
    await tester.enterText(find.byType(TextFormField).at(1), '9876543210');
    await tester.tap(find.text('Confirm booking'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My bookings'));
    await tester.pumpAndSettle();
    expect(find.text('Bookings for +919876543210'), findsOneWidget);
    expect(find.textContaining('Anu'), findsOneWidget);
    await tester.tap(find.text('Cancel booking'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yes, cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Cancelled'), findsOneWidget);
  });
}
