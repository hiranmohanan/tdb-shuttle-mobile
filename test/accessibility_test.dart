import 'dart:ui' show SemanticsAction;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tdb_shuttle_mobile/widgets/action_hint.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tdb_shuttle_mobile/main.dart';

void main() {
  Future<void> openApp(WidgetTester tester) async {
    await tester.pumpWidget(ShuttleApp(now: () => DateTime(2030, 1, 1)));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'On iOS a long press sends a supported accessibility announcement',
    (tester) async {
      final events = <Object?>[];
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockDecodedMessageHandler<Object?>(
        SystemChannels.accessibility,
        (event) async {
          events.add(event);
          return null;
        },
      );
      addTearDown(
        () => messenger.setMockDecodedMessageHandler<Object?>(
          SystemChannels.accessibility,
          null,
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: TargetPlatform.iOS),
          home: MediaQuery(
            data: const MediaQueryData(supportsAnnounce: true),
            child: Scaffold(
              body: ActionHint(
                message: 'Choose a shuttle route',
                child: TextButton(
                  onPressed: () => fail('Long press triggered tap'),
                  child: const Text('Route'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.longPress(find.text('Route'));
      await tester.pump();
      final announcements = events.whereType<Map>().where(
        (e) => e['type'] == 'announce',
      );
      expect(announcements.single['data']['message'], 'Choose a shuttle route');
    },
  );

  testWidgets('Departure labels are distinct and long presses never book', (
    tester,
  ) async {
    await openApp(tester);
    final buttons = find.text('Book');
    final first = tester.getSemantics(buttons.first);
    final second = tester.getSemantics(buttons.at(1));
    expect(first.label, contains('Nirakkal → Pamba'));
    expect(first.label, isNot(second.label));
    expect(first.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    await tester.longPress(buttons.first);
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text(first.label), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    await tester.pumpAndSettle();
    await tester.tap(buttons.first);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Anu');
    await tester.enterText(find.byType(TextFormField).at(1), '9876543210');
    await tester.longPress(find.text('Confirm booking'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Confirm booking'), findsNWidgets(2));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Anu'), findsOneWidget);
    await tester.tap(find.text('Confirm booking'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets(
    'Language and reverse controls expose localized long-press labels',
    (tester) async {
      await openApp(tester);
      await tester.longPress(find.byIcon(Icons.translate));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('Change language'), findsOneWidget);
      expect(find.text('മലയാളം'), findsNothing);
      await tester.tap(find.byIcon(Icons.translate));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(CheckedPopupMenuItem<Locale>).last);
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.byIcon(Icons.swap_horiz)).label,
        'യാത്രാദിശ മാറ്റുക',
      );
      await tester.longPress(find.byIcon(Icons.swap_horiz));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('യാത്രാദിശ മാറ്റുക'), findsOneWidget);
      expect(find.text('നിലയ്ക്കൽ → പമ്പ').hitTestable(), findsOneWidget);
      expect(
        tester.getSemantics(find.text('ബുക്ക് ചെയ്യുക').first).label,
        contains('നിലയ്ക്കൽ → പമ്പ'),
      );
    },
  );

  testWidgets('Holding cancellation controls leaves the booking untouched', (
    tester,
  ) async {
    await openApp(tester);
    await tester.tap(find.text('My bookings'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '987654322');
    await tester.tap(find.text('Find bookings'));
    await tester.pumpAndSettle();
    final cancel = find.text('Cancel booking');
    final label = tester.getSemantics(cancel).label;
    expect(label, contains('TDB-DEMO-1'));
    await tester.longPress(cancel);
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text(label), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    await tester.tap(cancel);
    await tester.pumpAndSettle();
    await tester.longPress(find.text('Yes, cancel'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(
      find.text('Confirm cancellation of booking TDB-DEMO-1'),
      findsOneWidget,
    );
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.text('Keep booking'));
    await tester.pumpAndSettle();
    expect(cancel, findsOneWidget);
  });
}
