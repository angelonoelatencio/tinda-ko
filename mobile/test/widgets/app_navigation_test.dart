import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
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
    // Day 5: every module is available (Palista included).
    expect(find.text('Hindi pa available'), findsNothing);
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

  testWidgets('Palista tile opens the customer list (Day 5)', (tester) async {
    await pumpTindaKo(tester);

    await scrollTo(tester, find.text('Palista'), 'home-list');
    expect(find.text('Hindi pa available'), findsNothing);
    await tester.tap(find.text('Palista'));
    await settle(tester);

    expect(find.byKey(const Key('palista-list')), findsOneWidget);
    expect(find.byKey(const Key('palista-add')), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    expect(find.byKey(const Key('home-list')), findsOneWidget);
  });

  testWidgets('the coming-soon page still works for a future module', (
    tester,
  ) async {
    await pumpTindaKo(tester);
    final context = tester.element(find.byKey(const Key('home-list')));
    GoRouter.of(context).push('/coming-soon/credit');
    await settle(tester);
    expect(find.textContaining('hindi pa magagamit'), findsOneWidget);
    expect(find.textContaining('₱'), findsNothing);
    await tester.tap(find.widgetWithText(FilledButton, 'Bumalik'));
    await settle(tester);
    expect(find.byKey(const Key('home-list')), findsOneWidget);
  });
}
