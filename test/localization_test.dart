import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tdb_shuttle_mobile/main.dart';

void expectUnclippedText(WidgetTester tester) {
  for (final paragraph in tester.renderObjectList<RenderParagraph>(
    find.byType(RichText),
  )) {
    expect(
      paragraph.didExceedMaxLines,
      isFalse,
      reason: paragraph.text.toPlainText(),
    );
  }
}

Future<void> chooseLanguage(WidgetTester tester, String language) async {
  expect(find.text(language), findsNothing);
  await tester.tap(find.byIcon(Icons.translate));
  await tester.pumpAndSettle();
  expect(find.text('മലയാളം'), findsOneWidget);
  expect(find.text('English'), findsOneWidget);
  expectUnclippedText(tester);
  await tester.tap(find.widgetWithText(CheckedPopupMenuItem<Locale>, language));
}

void main() {
  testWidgets(
    'Language changes keep the selection, use localized times and persist',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime(2030, 1, 2);
      await tester.pumpWidget(ShuttleApp(preferences: prefs, now: () => now));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Reverse route'));
      await tester.pumpAndSettle();
      await chooseLanguage(tester, 'മലയാളം');
      await tester.pumpAndSettle();
      expect(find.text('പമ്പ → നിലയ്ക്കൽ').hitTestable(), findsOneWidget);
      expect(find.textContaining('ജനുവരി'), findsOneWidget);
      expect(find.text('7:15'), findsOneWidget);
      expect(prefs.getString('language'), 'ml');
      // The date picker uses the same Material localization as the trip list.
      await tester.tap(find.byIcon(Icons.calendar_today_outlined));
      await tester.pumpAndSettle();
      expect(find.byType(DatePickerDialog), findsOneWidget);
      final picker = tester.element(find.byType(DatePickerDialog));
      expect(Localizations.localeOf(picker).languageCode, 'ml');
      await tester.tap(
        find.text(MaterialLocalizations.of(picker).cancelButtonLabel),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('ബുക്ക് ചെയ്യുക').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('ബുക്കിങ് ഉറപ്പാക്കുക'));
      await tester.pumpAndSettle();
      expect(find.text('തീർഥാടകന്റെ പേര് നൽകുക'), findsOneWidget);
      await tester.tap(find.text('തിരികെ'));
      await tester.pumpAndSettle();
      await chooseLanguage(tester, 'English');
      await tester.pumpAndSettle();
      expect(find.text('Pamba → Nirakkal').hitTestable(), findsOneWidget);
      expect(prefs.getString('language'), 'en');
    },
  );

  testWidgets('Malayalam lookup, cancellation and API errors at large text', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 3.2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({'language': 'ml'});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ShuttleApp(preferences: prefs, now: () => DateTime(2030, 1, 2)),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(TabBarView), const Offset(-320, 0));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '987654322');
    Future<void> tapLabel(String label) async {
      final finder = find.text(label);
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tapLabel('ബുക്കിങ്ങുകൾ തിരയുക');
    await tester.scrollUntilVisible(
      find.text('ബുക്കിങ് റദ്ദാക്കുക'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tapLabel('ബുക്കിങ് റദ്ദാക്കുക');
    expectUnclippedText(tester);
    await tapLabel('അതെ, റദ്ദാക്കുക');
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.textContaining('റദ്ദാക്കാനായില്ല'), findsOneWidget);
    expectUnclippedText(tester);
  });

  for (final scale in [0.8, 1.0, 1.3, 2.0, 3.2]) {
    testWidgets('Narrow screen in both languages at scale $scale', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.binding.setSurfaceSize(const Size(360, 740));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        ShuttleApp(now: () => DateUtils.dateOnly(DateTime.now())),
      );
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      for (final ml in [false, true]) {
        if (ml) {
          await chooseLanguage(tester, 'മലയാളം');
          await tester.pumpAndSettle();
        }
        expectUnclippedText(tester);
        final buttons = find.text(ml ? 'ബുക്ക് ചെയ്യുക' : 'Book');
        for (var i = 0; i < 12 && buttons.evaluate().isEmpty; i++) {
          await tester.drag(find.byType(ListView).first, const Offset(0, -250));
          await tester.pumpAndSettle();
        }
        final button = buttons.first;
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);
        final confirm = find.text(
          ml ? 'ബുക്കിങ് ഉറപ്പാക്കുക' : 'Confirm booking',
        );
        await tester.ensureVisible(confirm);
        await tester.pumpAndSettle();
        await tester.tap(confirm);
        await tester.pumpAndSettle();
        expectUnclippedText(tester);
        final back = find.text(ml ? 'തിരികെ' : 'Back');
        await tester.ensureVisible(back);
        await tester.pumpAndSettle();
        await tester.tap(back);
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsNothing);
      }
    });
  }
}
