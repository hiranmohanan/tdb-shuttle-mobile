import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tdb_shuttle_mobile/features/trips/data/trip_link.dart';
import 'package:tdb_shuttle_mobile/main.dart';

const link = 'tdbshuttle://tripes?route=NLK-PMB&date=2026-12-27';

Future<void> deliverLink(WidgetTester tester, String url) async {
  final channel = SystemChannels.navigation;
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    channel.name,
    channel.codec.encodeMethodCall(
      MethodCall('pushRouteInformation', {'location': url}),
    ),
    null,
  );
  await tester.pumpAndSettle();
}

void expectSelection(
  WidgetTester tester,
  String route,
  DateTime day, {
  bool canPop = false,
}) {
  final context = tester.element(find.text('Book seats'));
  expect(find.text(route).hitTestable(), findsOneWidget);
  expect(
    find.text(MaterialLocalizations.of(context).formatFullDate(day)),
    findsOneWidget,
  );
  expect(find.text('Book'), findsWidgets);
  expect(Navigator.canPop(context), canPop);
}

void main() {
  test('Rejects malformed dates, duplicate parameters and unrelated links', () {
    for (final url in [
      link.replaceFirst('12-27', '02-30'),
      '$link&route=PMB-NLK',
      link.replaceFirst('tdbshuttle', 'https'),
      link.replaceFirst('tripes', 'other'),
      'tdbshuttle://tripes?route=NLK-PMB',
    ]) {
      expect(TripLink.parse(Uri.parse(url)), isNull);
    }
  });

  testWidgets('Android cold start selects the URL date without a second page', (
    tester,
  ) async {
    tester.platformDispatcher.defaultRouteNameTestValue = link;
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
    await tester.pumpWidget(ShuttleApp(now: () => DateTime(2026, 12, 23)));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expectSelection(tester, 'Nirakkal → Pamba', DateTime(2026, 12, 27));
  });

  testWidgets('Handles links during splash and from the bookings tab', (
    tester,
  ) async {
    await tester.pumpWidget(ShuttleApp(now: () => DateTime(2026, 12, 23)));
    await deliverLink(tester, link);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expectSelection(tester, 'Nirakkal → Pamba', DateTime(2026, 12, 27));
    await tester.tap(find.text('My bookings'));
    await tester.pumpAndSettle();
    await deliverLink(
      tester,
      'tdbshuttle://tripes?route=PMB-NLK&date=2026-12-28',
    );
    expectSelection(
      tester,
      'Pamba → Nirakkal',
      DateTime(2026, 12, 28),
      canPop: true,
    );
    await tester.tap(find.text('Book').first);
    await tester.pumpAndSettle();
    await deliverLink(tester, link);
    expect(find.byType(AlertDialog), findsNothing);
    expectSelection(
      tester,
      'Nirakkal → Pamba',
      DateTime(2026, 12, 27),
      canPop: true,
    );
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Find bookings'), findsOneWidget);
  });

  testWidgets(
    'System Back restores the route and date selected before a warm link',
    (tester) async {
      await tester.pumpWidget(ShuttleApp(now: () => DateTime(2026, 12, 23)));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Reverse route'));
      await tester.pumpAndSettle();
      expectSelection(tester, 'Pamba → Nirakkal', DateTime(2026, 12, 23));
      await deliverLink(tester, link);
      expectSelection(
        tester,
        'Nirakkal → Pamba',
        DateTime(2026, 12, 27),
        canPop: true,
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expectSelection(tester, 'Pamba → Nirakkal', DateTime(2026, 12, 23));
    },
  );
}
