import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/pump_app.dart';

Future<void> openPrices(WidgetTester tester) async {
  await tester.tap(find.text('Presyo'));
  await settle(tester);
}

Future<void> search(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await settle(tester);
}

void main() {
  testWidgets('empty search shows the whole demo catalog', (tester) async {
    await pumpTindaKo(tester);
    await openPrices(tester);

    for (final name in ['Cooking Oil', 'Egg', 'Pancit Canton', 'Rice']) {
      await scrollTo(tester, find.text(name), 'price-results');
      expect(find.text(name), findsOneWidget);
    }
  });

  testWidgets('mantika shows three barcode-free variant prices', (
    tester,
  ) async {
    await pumpTindaKo(tester);
    await openPrices(tester);
    await search(tester, 'mantika');

    expect(find.text('Cooking Oil'), findsOneWidget);
    expect(find.text('100 mL'), findsOneWidget);
    expect(find.text('250 mL'), findsOneWidget);
    expect(find.text('500 mL'), findsOneWidget);
    expect(find.text('₱10.00'), findsOneWidget);
    expect(find.text('₱23.00'), findsOneWidget);
    expect(find.text('₱45.00'), findsOneWidget);
    expect(find.text('Rice'), findsNothing);

    // Screen readers hear size and price together.
    expect(find.bySemanticsLabel('250 mL, ₱23.00'), findsOneWidget);
  });

  testWidgets('bigas, SKU and synthetic barcode searches work', (tester) async {
    await pumpTindaKo(tester);
    await openPrices(tester);

    await search(tester, 'Bigas');
    expect(find.text('Rice'), findsOneWidget);
    expect(find.text('₱55.00'), findsOneWidget);

    await search(tester, 'oil-001');
    expect(find.text('Cooking Oil'), findsOneWidget);

    await search(tester, 'DEMO-NOODLE-001');
    expect(find.text('Pancit Canton'), findsOneWidget);
    expect(find.text('₱15.00'), findsOneWidget);
  });

  testWidgets('unknown product shows a localized no-results message', (
    tester,
  ) async {
    await pumpTindaKo(tester);
    await openPrices(tester);
    await search(tester, 'sardinas');

    expect(
      find.textContaining('Walang nahanap para sa "sardinas"'),
      findsOneWidget,
    );
  });

  testWidgets('clear button restores the full catalog', (tester) async {
    await pumpTindaKo(tester);
    await openPrices(tester);
    await search(tester, 'bigas');
    expect(find.text('Cooking Oil'), findsNothing);

    await tester.tap(find.byTooltip('Burahin ang hinahanap'));
    await settle(tester);

    expect(find.text('Cooking Oil'), findsOneWidget);
    expect(find.byTooltip('Burahin ang hinahanap'), findsNothing);
  });

  testWidgets('three-dot menu opens the read-only detail drawer', (
    tester,
  ) async {
    await pumpTindaKo(tester);
    await openPrices(tester);
    await search(tester, 'mantika');

    await tester.tap(find.byTooltip('Iba pang aksyon para sa Cooking Oil'));
    await settle(tester);
    await tester.tap(find.text('Tingnan ang detalye'));
    await settle(tester);

    expect(find.byType(Drawer), findsOneWidget);
    expect(find.text('Detalye ng paninda'), findsOneWidget);
    // Day 4.1: the product code is owner-only; simple mode hides it.
    expect(find.text('OIL-001'), findsNothing);
    expect(find.text('mililitro'), findsOneWidget);
    // The drawer list is lazy; at least the visible rows show no barcode.
    expect(find.text('Barcode: Walang barcode'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('Wala pang bilang ng stock sa ngayon.'),
      100,
      scrollable: find.descendant(
        of: find.byType(Drawer),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('Wala pang bilang ng stock sa ngayon.'), findsOneWidget);

    // Scroll back to the top of the drawer to reach the close button.
    await tester.drag(find.byType(Drawer), const Offset(0, 2000));
    await settle(tester);
    await tester.tap(find.byTooltip('Isara'));
    await settle(tester);
    expect(find.byType(Drawer), findsNothing);
  });
}
