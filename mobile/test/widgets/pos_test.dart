import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tindako/core/database/app_database.dart';
import 'package:tindako/core/identity/local_identity.dart';
import 'package:tindako/features/catalog/domain/catalog_kinds.dart';
import 'package:tindako/features/scanner/domain/scan_feedback.dart';
import 'package:tindako/features/scanner/presentation/scanner_providers.dart';
import 'package:tindako/features/settings/domain/app_preferences.dart';

import '../support/fake_camera.dart';
import '../support/fake_scan_feedback.dart';
import '../support/pump_app.dart';
import '../support/sales_fixture.dart';

// Synthetic items with test-only barcodes. Codes are Code 128 text.

const _lists = [
  'pos-list',
  'cart-line-form',
  'checkout-form',
  'sales-list',
  'sale-detail',
  'refund-form',
  'reversal-form',
  'scan-panel',
  'pos-search-results',
  'return-form',
  'opening-list',
  'opening-form',
  'opening-action-form',
  'review-list',
  'pool-form',
  'setup-list',
  'palista-list',
  'customer-form',
  'customer-detail',
  'debt-form',
  'repay-done',
];

Future<Finder> reveal(WidgetTester tester, Finder f) async {
  search:
  for (final key in _lists.reversed) {
    if (f.evaluate().isNotEmpty) break;
    final l = find.byKey(Key(key));
    if (l.evaluate().isEmpty) continue;
    for (final delta in const [200.0, -200.0]) {
      try {
        await tester.scrollUntilVisible(
          f,
          delta,
          maxScrolls: 40,
          scrollable: find
              .descendant(of: l, matching: find.byType(Scrollable))
              .first,
        );
        break search;
      } on StateError {
        continue;
      }
    }
  }
  await tester.ensureVisible(f.first);
  await tester.pumpAndSettle();
  return f.first;
}

Future<void> tapKey(WidgetTester tester, String key) async {
  await tester.tap(await reveal(tester, find.byKey(Key(key))));
  await settle(tester);
}

Future<void> typeKey(WidgetTester tester, String key, String text) async {
  await tester.enterText(await reveal(tester, find.byKey(Key(key))), text);
  await settle(tester);
}

String textOf(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(Key(key))).data!;

class PosHarness {
  PosHarness(this.db, this.identity, this.camera, this.feedback)
    : f = SalesFixture(db, identity);
  final AppDatabase db;
  final LocalIdentity identity;
  final FakeCamera camera;
  final RecordingScanFeedback feedback;
  final SalesFixture f;

  Future<void> frame(WidgetTester tester, [String? code]) async {
    code == null ? camera.emitNone() : camera.emit(code);
    await tester.pump();
    await settle(tester);
  }
}

/// Demo-store app (no outbox) with: Kape ₱12 (untracked, TK-KAPE),
/// Sardinas ₱25 (5 in stock, TK-SARD), Softdrink ₱15 with a ₱5 bottle
/// deposit (24 in stock, TK-COKE).
Future<PosHarness> openPos(
  WidgetTester tester, {
  AppLanguage language = AppLanguage.english,
  DisplayMode? mode,
}) async {
  final camera = FakeCamera();
  final feedback = RecordingScanFeedback();
  final app = await pumpTindaKo(
    tester,
    language: language,
    mode: mode,
    scanFeedback: feedback,
    overrides: [barcodeCameraFactoryProvider.overrideWithValue(() => camera)],
  );
  final p = PosHarness(app.db, app.identity, camera, feedback);
  await p.f.item(
    'TK Kape',
    price: 1200,
    policy: StockPolicy.untracked,
    barcode: 'TK-KAPE',
  );
  final sard = await p.f.item(
    'TK Sardinas',
    price: 2500,
    policy: StockPolicy.tracked,
    barcode: 'TK-SARD',
  );
  await p.f.open(await p.f.pool(sard), 5, cost: 10000);
  final coke = await p.f.item(
    'TK Softdrink',
    policy: StockPolicy.tracked,
    barcode: 'TK-COKE',
  );
  await p.f.open(await p.f.pool(coke), 24, cost: 24000);
  final empties = await p.f.containerPool('Bote');
  await p.f.open(empties, 0);
  await p.f.deposit(coke.v, empties);
  final sell = language == AppLanguage.english ? 'Sell' : 'Magbenta';
  await scrollTo(tester, find.text(sell), 'home-list');
  await tester.tap(find.text(sell));
  await settle(tester);
  return p;
}

Future<void> openScanner(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('pos-scan')));
  await settle(tester);
}

void main() {
  testWidgets('continuous scanning: held code counts once, '
      'moved-away code and other codes are added at once', (tester) async {
    final p = await openPos(tester);
    await openScanner(tester);

    await p.frame(tester, 'TK-KAPE');
    expect(find.byKey(const Key('pos-scan-added')), findsOneWidget);
    expect(textOf(tester, 'pos-scan-line-qty'), '× 1');
    expect(p.feedback.tones, [ScanTone.found]);

    // Still under the camera: ignored, no beep.
    for (var i = 0; i < 5; i++) {
      await p.frame(tester, 'TK-KAPE');
    }
    expect(textOf(tester, 'pos-scan-line-qty'), '× 1');
    expect(p.feedback.tones, hasLength(1));

    // Moved away and scanned again: a deliberate second scan.
    await p.frame(tester);
    await p.frame(tester, 'TK-KAPE');
    expect(textOf(tester, 'pos-scan-line-qty'), '× 2');
    expect(p.feedback.tones, [ScanTone.found, ScanTone.found]);

    // A different item is added at once.
    await p.frame(tester, 'TK-SARD');
    expect(find.text('Added: TK Sardinas · 1 pc'), findsOneWidget);
    expect(p.feedback.tones, hasLength(3));

    // Explicit +1 for the item on screen.
    await tapKey(tester, 'pos-scan-plus');
    expect(textOf(tester, 'pos-scan-line-qty'), '× 2');
    expect(p.feedback.tones, hasLength(4));
    expect(find.byKey(const Key('pos-scan-summary')), findsOneWidget);
    expect(textOf(tester, 'pos-scan-summary'), '4 items · Total: ₱74.00');

    await tapKey(tester, 'pos-scan-done');
    expect(find.byKey(const Key('pos-list')), findsOneWidget);
    expect(textOf(tester, 'pos-total'), '₱74.00');
  });

  testWidgets('not enough stock: double beep, nothing added', (tester) async {
    final p = await openPos(tester);
    await openScanner(tester);
    for (var i = 0; i < 5; i++) {
      await p.frame(tester, 'TK-SARD');
      await p.frame(tester);
    }
    expect(p.feedback.tones, List.filled(5, ScanTone.found));
    await p.frame(tester, 'TK-SARD');
    expect(find.byKey(const Key('pos-panel-blocked')), findsOneWidget);
    expect(find.textContaining('Not enough stock'), findsOneWidget);
    expect(p.feedback.tones.last, ScanTone.unknown);
    await tapKey(tester, 'pos-scan-done');
    expect(textOf(tester, 'pos-total'), '₱125.00');
  });

  testWidgets('unknown code: double beep; search instead, explicit add', (
    tester,
  ) async {
    final p = await openPos(tester);
    await openScanner(tester);
    await p.frame(tester, 'TK-NEW-0001');
    expect(find.byKey(const Key('pos-scan-unknown')), findsOneWidget);
    expect(find.byKey(const Key('scan-register')), findsOneWidget);
    expect(find.byKey(const Key('scan-link')), findsOneWidget);
    expect(p.feedback.tones, [ScanTone.unknown]);

    // Search instead: nothing is added until the attendant taps Add.
    await tapKey(tester, 'pos-scan-search');
    await typeKey(tester, 'pos-search-field', 'tk kape');
    await tester.pump(const Duration(milliseconds: 300));
    await settle(tester);
    await tester.tap(find.textContaining('TK Kape ·'));
    await settle(tester);
    expect(find.byKey(const Key('pos-panel-ready')), findsOneWidget);
    expect(p.feedback.tones, [ScanTone.unknown]);
    await tapKey(tester, 'pos-scan-add');
    expect(find.byKey(const Key('pos-scan-added')), findsOneWidget);
    expect(p.feedback.tones, [ScanTone.unknown, ScanTone.found]);
    await tapKey(tester, 'pos-scan-done');
    expect(textOf(tester, 'pos-total'), '₱12.00');
  });

  testWidgets('deposit item waits for choices; beep only once added', (
    tester,
  ) async {
    final p = await openPos(tester);
    await openScanner(tester);
    await p.frame(tester, 'TK-COKE');
    expect(find.byKey(const Key('pos-panel-needsChoices')), findsOneWidget);
    expect(p.feedback.tones, isEmpty);

    await tapKey(tester, 'pos-scan-choose');
    await tapKey(tester, 'line-qty-plus');
    await tapKey(tester, 'line-empties-plus');
    expect(textOf(tester, 'line-total'), 'Line total: ₱35.00');
    await tapKey(tester, 'line-save');
    expect(p.feedback.tones, [ScanTone.found]);
    expect(find.byKey(const Key('pos-scan-added')), findsOneWidget);

    await tapKey(tester, 'pos-scan-done');
    expect(textOf(tester, 'pos-total'), '₱35.00');
    expect(find.text('Deposit: 1 × ₱5.00 (refundable)'), findsOneWidget);
    expect(find.text('Empty bottles returned: 1'), findsOneWidget);
  });

  testWidgets('search, cash checkout with change, history and totals', (
    tester,
  ) async {
    final p = await openPos(tester);
    await tapKey(tester, 'pos-search');
    await typeKey(tester, 'pos-search-field', 'tk sardinas');
    await tester.pump(const Duration(milliseconds: 300));
    await settle(tester);
    expect(find.text('5 left'), findsOneWidget);
    await tester.tap(find.textContaining('TK Sardinas ·'));
    await settle(tester);
    await tapKey(tester, 'cart-line-plus-${await _firstLineId(tester)}');
    expect(textOf(tester, 'pos-total'), '₱50.00');

    await tapKey(tester, 'pos-pay');
    await typeKey(tester, 'checkout-cash', '40');
    expect(find.text('Not enough: ₱10.00 more needed'), findsOneWidget);
    await tapKey(tester, 'tender-10000');
    expect(textOf(tester, 'checkout-change'), '₱50.00');
    await tapKey(tester, 'checkout-complete');

    expect(find.byKey(const Key('sale-done')), findsOneWidget);
    expect(find.text('Receipt 000001'), findsOneWidget);
    expect(textOf(tester, 'sale-done-change'), 'Give change: ₱50.00');
    expect(find.textContaining('not an official receipt'), findsOneWidget);
    await tapKey(tester, 'sale-view-receipt');
    expect(find.byKey(const Key('sale-detail-store')), findsOneWidget);
    expect(find.textContaining('TK Sardinas · 1 pc × 2'), findsOneWidget);
    await tester.tap(find.byTooltip('Close').last);
    await settle(tester);
    await tapKey(tester, 'sale-new');
    expect(find.byKey(const Key('pos-empty')), findsOneWidget);
    final stock = (await p.db.select(p.db.inventoryBalances).get())
        .map((b) => b.quantity)
        .toList();
    expect(stock, contains(3));

    await tapKey(tester, 'pos-history');
    expect(find.byKey(const Key('sale-row-1')), findsOneWidget);
    expect(textOf(tester, 'sales-daily-net'), '₱50.00');
    expect(textOf(tester, 'sales-daily-cash'), '₱50.00');
    await tapKey(tester, 'sale-row-menu-1');
    await tapKey(tester, 'sale-action-details');
    expect(textOf(tester, 'sale-detail-total'), '₱50.00');
    expect(find.text('₱100.00'), findsOneWidget, reason: 'cash received');
  });

  testWidgets('GCash needs the attendant to confirm the payment', (
    tester,
  ) async {
    await openPos(tester);
    await tapKey(tester, 'pos-search');
    await typeKey(tester, 'pos-search-field', 'tk kape');
    await tester.pump(const Duration(milliseconds: 300));
    await settle(tester);
    await tester.tap(find.textContaining('TK Kape ·'));
    await settle(tester);
    await tapKey(tester, 'pos-pay');
    await tester.tap(find.text('GCash'));
    await settle(tester);
    final complete = find.byKey(const Key('checkout-complete'));
    await tapKey(tester, 'checkout-complete');
    expect(
      await reveal(
        tester,
        find.text('Confirm that the GCash payment was received.'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('sale-done')), findsNothing);
    await tapKey(tester, 'checkout-gcash-confirm');
    await typeKey(tester, 'checkout-reference', '1001 2345');
    await tester.tap(complete);
    await settle(tester);
    expect(find.byKey(const Key('sale-done')), findsOneWidget);
    expect(find.byKey(const Key('sale-done-change')), findsNothing);
  });

  testWidgets('the cart is kept when leaving and can be cleared', (
    tester,
  ) async {
    final p = await openPos(tester);
    await openScanner(tester);
    await p.frame(tester, 'TK-KAPE');
    await tapKey(tester, 'pos-scan-done');
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    await tester.tap(find.text('Sell'));
    await settle(tester);
    expect(textOf(tester, 'pos-total'), '₱12.00');

    await tapKey(tester, 'pos-clear');
    await tester.tap(find.widgetWithText(FilledButton, 'Clear cart'));
    await settle(tester);
    expect(find.byKey(const Key('pos-empty')), findsOneWidget);
    final sales = await p.db.select(p.db.sales).get();
    expect(sales, isEmpty);
  });

  testWidgets('refund a bottle and reverse from the history menu', (
    tester,
  ) async {
    final p = await openPos(tester);
    final coke = (await p.db.select(p.db.productVariants).get())
        .firstWhere((v) => v.barcode == 'TK-COKE')
        .id;
    await p.f.sell([p.f.line(coke, q: 2)]);
    await settle(tester);
    await tapKey(tester, 'pos-history');
    expect(textOf(tester, 'sales-daily-deposits'), '₱10.00');

    await tapKey(tester, 'sale-row-menu-1');
    await tapKey(tester, 'sale-action-refund');
    expect(find.text('2 bottle(s) can still be refunded'), findsOneWidget);
    expect(textOf(tester, 'refund-amount'), 'Give back: ₱5.00');
    await tapKey(tester, 'refund-bottles');
    await tapKey(tester, 'refund-money');
    await tapKey(tester, 'refund-save');
    expect(textOf(tester, 'sales-daily-deposits'), '₱5.00');

    // A sale with a refund in effect cannot be reversed yet.
    await tapKey(tester, 'sale-row-menu-1');
    await tapKey(tester, 'sale-action-reverse');
    await typeKey(tester, 'reversal-reason', 'Wrong item');
    await tapKey(tester, 'reversal-goods');
    await tapKey(tester, 'reversal-money');
    await tapKey(tester, 'reversal-save');
    expect(
      find.text('Undo the deposit refunds of this sale first.'),
      findsOneWidget,
    );
  });

  testWidgets('Filipino labels and a 320 dp phone at 200% text', (
    tester,
  ) async {
    useNarrowPhone(tester);
    final p = await openPos(tester, language: AppLanguage.filipino);
    expect(find.text('I-scan ang paninda'), findsOneWidget);
    await openScanner(tester);
    await p.frame(tester, 'TK-COKE');
    await tapKey(tester, 'pos-scan-choose');
    await tapKey(tester, 'line-save');
    await tapKey(tester, 'pos-scan-done');
    expect(find.text('Bayaran'), findsOneWidget);
    await tapKey(tester, 'pos-pay');
    expect(
      await reveal(tester, find.text('Tinanggap na pera')),
      findsOneWidget,
    );
    await tapKey(tester, 'tender-2000');
    await tapKey(tester, 'checkout-complete');
    expect(find.text('Tapos ang benta'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('I-set ang Stock from the scan: pool, count, then explicit add', (
    tester,
  ) async {
    final p = await openPos(tester);
    final gatas = await p.f.item(
      'TK Gatas',
      price: 4000,
      policy: StockPolicy.tracked,
      barcode: 'TK-GATAS',
    );
    await openScanner(tester);
    await p.frame(tester, 'TK-GATAS');
    expect(find.byKey(const Key('pos-panel-blocked')), findsOneWidget);
    await tapKey(tester, 'pos-scan-setup');
    // The pool form opens on this product; own stock, chosen by the seller.
    expect(find.byKey(const Key('pool-form')), findsOneWidget);
    expect(find.byKey(Key('pool-size-${gatas.v}')), findsOneWidget);
    await tapKey(tester, 'inv-save');
    // Then its first count.
    await typeKey(tester, 'inv-qty', '6');
    await typeKey(tester, 'inv-cost', '180');
    await tapKey(tester, 'inv-save');
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(FilledButton),
      ),
    );
    await settle(tester);
    // Ready, but never added by itself: the seller taps Add.
    expect(find.byKey(const Key('pos-panel-ready')), findsOneWidget);
    expect(find.byKey(const Key('pos-total')), findsNothing);
    await tapKey(tester, 'pos-scan-add');
    await tapKey(tester, 'pos-scan-done');
    expect(textOf(tester, 'pos-total'), '₱40.00');
    expect(await p.f.inv.setupFor(gatas.v), isNull);
    expect(await p.f.inv.reconcile(), isEmpty);
  });

  testWidgets('setup queue at 320 dp and 200% text (Filipino)', (tester) async {
    useNarrowPhone(tester);
    final p = await openPos(tester, language: AppLanguage.filipino);
    await p.f.item('TK Gatas', policy: StockPolicy.tracked);
    final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
    router.push('/inventory/setup');
    await settle(tester);
    expect(find.text('I-set ang Stock'), findsWidgets);
    expect(
      await reveal(tester, find.textContaining('Wala pang stock')),
      findsOneWidget,
    );
    await tapKey(tester, 'setup-menu-0');
    expect(find.byKey(const Key('setup-action-run')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  group('Day 4.1 corrections and review', () {
    Future<String> variant(PosHarness p, String code) async =>
        (await p.db.select(p.db.productVariants).get())
            .firstWhere((v) => v.barcode == code)
            .id;

    testWidgets('Return Sale: reversal offered first, disposition required', (
      tester,
    ) async {
      final p = await openPos(tester, mode: DisplayMode.owner);
      final sard = await variant(p, 'TK-SARD');
      await p.f.sell([p.f.line(sard, q: 2)], tendered: 5000);
      await settle(tester);
      await tapKey(tester, 'pos-history');
      await tapKey(tester, 'sale-row-menu-1');
      await tapKey(tester, 'sale-action-return');
      // Nothing moved since: the exact reversal is explained first.
      expect(find.byKey(const Key('return-reverse-hint')), findsOneWidget);
      expect(textOf(tester, 'return-money-text'), 'Give back ₱50.00 by Cash.');
      await typeKey(tester, 'return-reason', 'Expired');
      await tapKey(tester, 'return-goods');
      await tapKey(tester, 'return-money');
      // No choice of stock yet: cannot save.
      final save = await reveal(tester, find.byKey(const Key('return-save')));
      expect(tester.widget<FilledButton>(save).onPressed, isNull);
      final pool = (await p.f.sales.returnPlan(
        (await p.db.select(p.db.sales).getSingle()).id,
      )).stock.single.itemId;
      await tapKey(tester, 'return-restock-$pool');
      await tapKey(tester, 'return-save');
      expect(find.byKey(const Key('return-form')), findsNothing);
      expect(textOf(tester, 'sales-daily-returns'), '-₱50.00');
      expect(find.textContaining('Returned'), findsWidgets);
      // A returned sale offers no more corrections.
      await tapKey(tester, 'sale-row-menu-1');
      expect(find.byKey(const Key('sale-action-return')), findsNothing);
      expect(find.byKey(const Key('sale-action-reverse')), findsNothing);
      await tester.tapAt(const Offset(5, 5));
      await settle(tester);
      await tapKey(tester, 'sale-row-1');
      expect(find.byKey(const Key('sale-detail-returned')), findsOneWidget);
      expect(find.byKey(const Key('sale-detail-return-cost')), findsOneWidget);
      expect(await p.f.sales.reconcile(), isEmpty);
    });

    testWidgets('opening deposits: enter, refund, review (owner)', (
      tester,
    ) async {
      await openPos(tester, mode: DisplayMode.owner);
      await tapKey(tester, 'pos-history');
      await tapKey(tester, 'sales-opening-deposits');
      expect(find.byKey(const Key('opening-empty')), findsOneWidget);
      await tapKey(tester, 'opening-new');
      await tester.tap(find.byKey(const Key('opening-pool-0')));
      await settle(tester);
      await tester.tap(find.text('Bote').last);
      await settle(tester);
      await typeKey(tester, 'opening-rate-0', '5');
      await typeKey(tester, 'opening-count-0', '12');
      expect(textOf(tester, 'opening-total'), 'Total owed: ₱60.00');
      await tapKey(tester, 'opening-confirm');
      await tapKey(tester, 'opening-save');
      expect(
        textOf(tester, 'opening-outstanding-1'),
        'Remaining Deposit: 12 · ₱60.00',
      );
      expect(find.byKey(const Key('opening-new')), findsNothing);

      await tapKey(tester, 'opening-menu-1');
      await tapKey(tester, 'opening-action-refund');
      await typeKey(tester, 'opening-refund-count', '3');
      expect(textOf(tester, 'opening-refund-amount'), 'Pay back ₱15.00');
      await tapKey(tester, 'opening-refund-bottles');
      await tapKey(tester, 'opening-refund-money');
      await tapKey(tester, 'opening-action-save');
      expect(
        textOf(tester, 'opening-outstanding-1'),
        'Remaining Deposit: 9 · ₱45.00',
      );

      // Read-only review: opening money is not sales.
      await tester.pageBack();
      await settle(tester);
      await tapKey(tester, 'sales-review');
      expect(textOf(tester, 'review-net'), '₱0.00');
      expect(textOf(tester, 'review-cash-movement'), '-₱15.00');
      await reveal(tester, find.byKey(const Key('review-owed-opening')));
      expect(textOf(tester, 'review-owed-opening'), '₱45.00');
      await reveal(tester, find.byKey(const Key('review-checks-text')));
      expect(
        textOf(tester, 'review-checks-text'),
        'No problems found in the records.',
      );
    });

    testWidgets('simple mode hides opening deposits', (tester) async {
      await openPos(tester, mode: DisplayMode.simple);
      await tapKey(tester, 'pos-history');
      expect(find.byKey(const Key('sales-review')), findsOneWidget);
      expect(find.byKey(const Key('sales-opening-deposits')), findsNothing);
    });

    testWidgets('Filipino review and return at 320 dp, 200% text', (
      tester,
    ) async {
      useNarrowPhone(tester);
      final p = await openPos(
        tester,
        language: AppLanguage.filipino,
        mode: DisplayMode.owner,
      );
      await p.f.sell([p.f.line(await variant(p, 'TK-SARD'))], tendered: 2500);
      await settle(tester);
      await tapKey(tester, 'pos-history');
      await tapKey(tester, 'sale-row-menu-1');
      await tapKey(tester, 'sale-action-return');
      expect(find.text('Ibalik ang Binili'), findsWidgets);
      expect(
        await reveal(tester, find.text('Maibabalik sa Stock')),
        findsOneWidget,
      );
      expect(find.text('Hindi na Maibabalik sa Stock'), findsOneWidget);
      await tester.tap(find.byTooltip('Isara').last);
      await settle(tester);
      await tapKey(tester, 'sales-review');
      expect(find.text('Suriin ang mga Benta'), findsOneWidget);
      expect(
        await reveal(tester, find.byKey(const Key('review-checks'))),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  });
}

Future<String> _firstLineId(WidgetTester tester) async {
  final card = find.byWidgetPredicate(
    (w) =>
        w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith('cart-line-qty-'),
  );
  final key = tester.widget(card.first).key! as ValueKey<String>;
  return key.value.substring('cart-line-qty-'.length);
}
