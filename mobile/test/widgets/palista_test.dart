import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tindako/features/catalog/domain/catalog_kinds.dart';
import 'package:tindako/features/settings/domain/app_preferences.dart';

import '../support/pump_app.dart';
import '../support/sales_fixture.dart';
import 'pos_test.dart'
    show openPos, openScanner, reveal, tapKey, textOf, typeKey;

// Day 5 Palista widget tests. Synthetic names and amounts only.

/// Demo app (no outbox) with Ana owing ₱24 for two coffees, opened on
/// the palista list.
Future<({SalesFixture f, String ana})> openPalista(
  WidgetTester tester, {
  DisplayMode mode = DisplayMode.owner,
  AppLanguage language = AppLanguage.english,
}) async {
  final app = await pumpTindaKo(tester, mode: mode, language: language);
  final f = SalesFixture(app.db, app.identity);
  final kape = await f.item(
    'TK Kape',
    price: 1200,
    policy: StockPolicy.untracked,
  );
  final ana = await f.customer('Ana Santos', term: 7);
  await f.sellOnCredit(ana, [f.line(kape.v, q: 2)]);
  await settle(tester);
  final tile = language == AppLanguage.english ? 'Credit' : 'Palista';
  await scrollTo(tester, find.text(tile), 'home-list');
  await tester.tap(find.text(tile));
  await settle(tester);
  return (f: f, ana: ana);
}

Future<void> _addKape(WidgetTester tester, {int times = 1}) async {
  await tapKey(tester, 'pos-search');
  await typeKey(tester, 'pos-search-field', 'tk kape');
  await tester.pump(const Duration(milliseconds: 300));
  await settle(tester);
  for (var i = 0; i < times; i++) {
    await tester.tap(await reveal(tester, find.textContaining('TK Kape ·')));
    await settle(tester);
    if (i < times - 1) {
      await tapKey(tester, 'pos-search');
      await typeKey(tester, 'pos-search-field', 'tk kape');
      await tester.pump(const Duration(milliseconds: 300));
      await settle(tester);
    }
  }
}

/// Scrolls a keyed text into view, then reads it.
Future<String> shown(WidgetTester tester, String key) async {
  await reveal(tester, find.byKey(Key(key)));
  return textOf(tester, key);
}

void main() {
  testWidgets('dashboard tile shows what customers owe', (tester) async {
    final p = await openPalista(tester);
    expect(find.byKey(Key('palista-row-${p.ana}')), findsOneWidget);
    expect(textOf(tester, 'palista-status-${p.ana}'), 'Owes ₱24.00');
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    await scrollTo(tester, find.text('Credit'), 'home-list');
    expect(find.text('₱24.00 owed · 1 customers'), findsOneWidget);
  });

  testWidgets('credit checkout: quick-add customer, debt shown, history '
      'labels it', (tester) async {
    await openPos(tester);
    await _addKape(tester);
    await tapKey(tester, 'pos-pay');
    await tester.tap(find.text('On credit').first);
    await settle(tester);
    expect(
      tester
          .widget<ButtonStyleButton>(find.byKey(const Key('checkout-complete')))
          .onPressed,
      isNull,
      reason: 'a customer must be chosen first',
    );
    await typeKey(tester, 'credit-search', 'Ben Cruz');
    expect(find.text('No customer found'), findsOneWidget);
    await tapKey(tester, 'credit-quick-add');
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('customer-name')))
          .controller!
          .text,
      'Ben Cruz',
    );
    await tapKey(tester, 'customer-save');
    expect(textOf(tester, 'credit-customer-name'), 'Ben Cruz');
    expect(textOf(tester, 'credit-new-debt'), 'New debt: ₱12.00');
    expect(textOf(tester, 'credit-resulting'), 'Total debt after: ₱12.00');
    await typeKey(tester, 'credit-paid', '5');
    expect(textOf(tester, 'credit-new-debt'), 'New debt: ₱7.00');
    await typeKey(tester, 'credit-cash', '10');
    expect(textOf(tester, 'credit-change'), 'Change: ₱5.00');
    await tapKey(tester, 'checkout-complete');

    expect(find.byKey(const Key('sale-done')), findsOneWidget);
    expect(textOf(tester, 'sale-done-credit'), 'New debt: ₱7.00');
    expect(textOf(tester, 'sale-done-change'), 'Give change: ₱5.00');
    await tapKey(tester, 'sale-new');

    await tapKey(tester, 'pos-history');
    expect(
      find.textContaining('On credit · Ben Cruz · TK Kape'),
      findsOneWidget,
    );
    await tapKey(tester, 'sales-filter-credit');
    expect(find.byKey(const Key('sale-row-1')), findsOneWidget);
    await tapKey(tester, 'sale-row-menu-1');
    await tapKey(tester, 'sale-action-details');
    expect(textOf(tester, 'sale-detail-customer'), 'Customer: Ben Cruz');
    expect(
      textOf(tester, 'sale-detail-credit'),
      'On credit ₱7.00 · ₱7.00 left',
    );
  });

  testWidgets('a credit limit blocks new credit with a plain message', (
    tester,
  ) async {
    final p = await openPos(tester);
    await p.f.customer('Carlo Reyes', limit: 1000);
    await _addKape(tester);
    await tapKey(tester, 'pos-pay');
    await tester.tap(find.text('On credit').first);
    await settle(tester);
    await typeKey(tester, 'credit-search', 'carlo');
    await tester.tap(find.text('Carlo Reyes'));
    await settle(tester);
    expect(find.textContaining('Can still borrow ₱10.00'), findsOneWidget);
    expect(find.byKey(const Key('credit-over-limit')), findsOneWidget);
    await tapKey(tester, 'checkout-complete');
    expect(find.byKey(const Key('sale-done')), findsNothing);
    expect(
      find.textContaining("over the customer's credit limit"),
      findsWidgets,
    );
    // Paying ₱2 now keeps the new debt within the limit.
    await typeKey(tester, 'credit-paid', '2');
    await tapKey(tester, 'checkout-complete');
    expect(find.byKey(const Key('sale-done')), findsOneWidget);
  });

  testWidgets('receive a payment: oldest first, change, then undo (owner)', (
    tester,
  ) async {
    final p = await openPalista(tester);
    await tapKey(tester, 'palista-menu-${p.ana}');
    await tapKey(tester, 'palista-action-repay');
    expect(textOf(tester, 'repay-balance'), 'Remaining debt: ₱24.00');
    await typeKey(tester, 'repay-amount', '10');
    expect(await shown(tester, 'debt-after'), 'Remaining debt after: ₱14.00');
    expect(find.textContaining('₱14.00 of ₱24.00 left'), findsOneWidget);
    await typeKey(tester, 'repay-cash', '20');
    expect(textOf(tester, 'repay-change'), 'Change: ₱10.00');
    await tapKey(tester, 'debt-save');
    expect(find.byKey(const Key('repay-done')), findsOneWidget);
    expect(
      find.text('Received ₱10.00 (Cash). Remaining debt ₱14.00.'),
      findsOneWidget,
    );
    expect(textOf(tester, 'repay-done-change'), 'Give change: ₱10.00');
    await tapKey(tester, 'repay-done-close');
    expect(textOf(tester, 'palista-status-${p.ana}'), 'Owes ₱14.00');

    // Statement and undo (owner mode).
    await tester.tap(find.byKey(Key('palista-row-${p.ana}')));
    await settle(tester);
    expect(await shown(tester, 'customer-balance'), '₱14.00');
    final undo = find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith('statement-undo-'),
    );
    await reveal(tester, undo);
    await tester.tap(undo);
    await settle(tester);
    await typeKey(tester, 'undo-reason', 'Mali ang halaga');
    await tapKey(tester, 'undo-money-back');
    await tapKey(tester, 'debt-save');
    await reveal(tester, find.byKey(const Key('customer-balance')));
    expect(await shown(tester, 'customer-balance'), '₱24.00');
    expect(await reveal(tester, find.textContaining('Undone')), findsOneWidget);
  });

  testWidgets('simple mode hides limits, corrections and undo', (tester) async {
    final p = await openPalista(tester, mode: DisplayMode.simple);
    await tester.tap(find.byKey(Key('palista-row-${p.ana}')));
    await settle(tester);
    expect(find.byKey(const Key('customer-limit-shown')), findsNothing);
    expect(find.byKey(const Key('customer-correct')), findsNothing);
    expect(find.byKey(const Key('customer-opening')), findsNothing);
    await tapKey(tester, 'customer-edit');
    expect(find.byKey(const Key('customer-limit')), findsNothing);
  });

  testWidgets('owner: opening debt once, then a correction with a reason', (
    tester,
  ) async {
    final p = await openPalista(tester);
    await tester.tap(find.byKey(Key('palista-row-${p.ana}')));
    await settle(tester);
    await tapKey(tester, 'customer-opening');
    await typeKey(tester, 'debt-opening-amount', '50');
    await tapKey(tester, 'debt-save');
    expect(
      find.byKey(const Key('debt-form')),
      findsOneWidget,
      reason: 'needs the notebook confirmation',
    );
    await tapKey(tester, 'debt-opening-confirm');
    await tapKey(tester, 'debt-save');
    expect(await shown(tester, 'customer-balance'), '₱74.00');
    expect(find.byKey(const Key('customer-opening')), findsNothing);

    await tapKey(tester, 'customer-correct');
    await tester.tap(find.text('Reduce'));
    await settle(tester);
    await typeKey(tester, 'correct-amount', '4');
    expect(await shown(tester, 'debt-after'), 'Remaining debt after: ₱70.00');
    await tapKey(tester, 'debt-save');
    expect(find.byKey(const Key('debt-form')), findsOneWidget);
    await typeKey(tester, 'correct-reason', 'Mali ang sulat');
    await tapKey(tester, 'debt-save');
    await reveal(tester, find.byKey(const Key('customer-balance')));
    expect(await shown(tester, 'customer-balance'), '₱70.00');
  });

  testWidgets('archive only when paid up; a duplicate name warns', (
    tester,
  ) async {
    final p = await openPalista(tester);
    await tapKey(tester, 'palista-menu-${p.ana}');
    expect(find.byKey(const Key('palista-action-archive')), findsNothing);
    await tester.tapAt(const Offset(5, 5));
    await settle(tester);

    await tapKey(tester, 'palista-add');
    await typeKey(tester, 'customer-name', 'ana santos');
    expect(find.byKey(const Key('customer-duplicate')), findsOneWidget);
    await typeKey(tester, 'customer-alias', 'Ate Ana');
    await tapKey(tester, 'customer-save');
    expect(find.text('ana santos (Ate Ana)'), findsOneWidget);
  });

  group('320 dp, 200% text', () {
    testWidgets('Filipino palista, detail, repayment and form fit', (
      tester,
    ) async {
      useNarrowPhone(tester);
      final p = await openPalista(tester, language: AppLanguage.filipino);
      expect(textOf(tester, 'palista-status-${p.ana}'), 'May utang na ₱24.00');
      // Large text: lift the row above the floating add button.
      await tester.drag(
        find.byKey(const Key('palista-list')),
        const Offset(0, -300),
      );
      await settle(tester);
      await tester.tap(find.byKey(Key('palista-row-${p.ana}')));
      await settle(tester);
      expect(tester.takeException(), isNull);
      await tapKey(tester, 'customer-repay');
      await typeKey(tester, 'repay-amount', '24');
      await reveal(tester, find.byKey(const Key('debt-after')));
      expect(await shown(tester, 'debt-after'), 'Matitirang utang: ₱0.00');
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('Isara').last);
      await settle(tester);
      await tapKey(tester, 'customer-edit');
      expect(tester.takeException(), isNull);
    });

    testWidgets('Filipino checkout on credit fits', (tester) async {
      useNarrowPhone(tester);
      final p = await openPos(tester, language: AppLanguage.filipino);
      await openScanner(tester);
      await p.frame(tester, 'TK-KAPE');
      await tapKey(tester, 'pos-scan-done');
      await tapKey(tester, 'pos-pay');
      await tester.tap(await reveal(tester, find.text('Utang')));
      await settle(tester);
      await tapKey(tester, 'credit-quick-add');
      await typeKey(tester, 'customer-name', 'Dina');
      await tapKey(tester, 'customer-save');
      await reveal(tester, find.byKey(const Key('credit-new-debt')));
      expect(tester.takeException(), isNull);
      await tapKey(tester, 'checkout-complete');
      expect(find.byKey(const Key('sale-done')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
