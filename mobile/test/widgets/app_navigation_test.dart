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
      'Imbentaryo',
      'Mga Benta',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(find.text('Magandang araw!'), findsOneWidget);
    expect(find.text('Offline mode — naka-save sa phone'), findsOneWidget);
    expect(find.textContaining('DEMO MODE'), findsOneWidget);
    // The unavailable module is labeled as such, not by color alone.
    // (Day 4: Magbenta and Mga Benta are available; only Palista is not.)
    expect(find.text('Hindi pa available'), findsOneWidget);
  });

  testWidgets('Sell and Sales tiles open the POS and the sales list', (
    tester,
  ) async {
    await pumpTindaKo(tester);
    await scrollTo(tester, find.text('Magbenta'), 'home-list');
    await tester.tap(find.text('Magbenta'));
    await settle(tester);
    expect(find.byKey(const Key('pos-scan')), findsOneWidget);
    expect(find.byKey(const Key('pos-empty')), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    await scrollTo(tester, find.text('Mga Benta'), 'home-list');
    await tester.tap(find.text('Mga Benta'));
    await settle(tester);
    expect(find.byKey(const Key('sales-daily')), findsOneWidget);
    expect(find.byKey(const Key('sales-empty')), findsOneWidget);
  });

  testWidgets('Inventory tile opens the stock list', (tester) async {
    await pumpTindaKo(tester);
    await scrollTo(tester, find.text('Imbentaryo'), 'home-list');
    await tester.tap(find.text('Imbentaryo'));
    await settle(tester);
    expect(find.byKey(const Key('inventory-list')), findsOneWidget);
    expect(find.byKey(const Key('inv-stock-in-scan')), findsOneWidget);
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

    for (final label in ['Palista']) {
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
