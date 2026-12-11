import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets('home shows seven labeled tiles in Filipino by default', (
    tester,
  ) async {
    await pumpTindaKo(tester);

    for (final label in [
      'Magbenta',
      'Presyo',
      'Paborito',
      'Palista',
      'Paninda',
      'Dagdag Stock',
      'Mga Benta',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(find.text('Magandang araw!'), findsOneWidget);
    expect(find.text('Offline mode — naka-save sa phone'), findsOneWidget);
    expect(find.textContaining('DEMO MODE'), findsOneWidget);
    // Four unavailable modules are labeled as such, not by color alone.
    // (Day 2: Paninda is now available.)
    expect(find.text('Hindi pa available'), findsNWidgets(4));
  });

  testWidgets('Prices tile opens the price lookup', (tester) async {
    await pumpTindaKo(tester);

    await tester.tap(find.text('Presyo'));
    await settle(tester);

    expect(find.text('Maghanap ng paninda'), findsOneWidget);
    expect(find.text('Cooking Oil'), findsOneWidget);
  });

  testWidgets('Settings opens and Android back returns home', (tester) async {
    await pumpTindaKo(tester);

    await tester.tap(find.byKey(const Key('home-settings')));
    await settle(tester);
    expect(find.text('Wika'), findsOneWidget);

    final popped = await tester.binding.handlePopRoute();
    await settle(tester);
    expect(popped, isTrue);
    expect(find.text('Magandang araw!'), findsOneWidget);
  });

  testWidgets('Products tile opens the product list', (tester) async {
    await pumpTindaKo(tester);

    await scrollTo(tester, find.text('Paninda'), 'home-list');
    await tester.tap(find.text('Paninda'));
    await settle(tester);

    expect(find.byKey(const Key('product-list')), findsOneWidget);
    expect(find.text('Dagdag Paninda'), findsOneWidget);
  });

  testWidgets('unavailable modules show a coming-soon page with back button', (
    tester,
  ) async {
    await pumpTindaKo(tester);

    for (final label in ['Magbenta', 'Palista', 'Dagdag Stock', 'Mga Benta']) {
      await scrollTo(tester, find.text(label), 'home-list');
      await tester.tap(find.text(label));
      await settle(tester);

      expect(find.text('Hindi pa available'), findsOneWidget, reason: label);
      expect(find.textContaining('hindi pa magagamit'), findsOneWidget);
      // No numbers or totals are shown on placeholder pages.
      expect(find.textContaining('₱'), findsNothing);

      await tester.tap(find.widgetWithText(FilledButton, 'Bumalik'));
      await settle(tester);
      expect(find.byKey(const Key('home-list')), findsOneWidget);
    }
  });
}
