import 'package:flutter_test/flutter_test.dart';
import 'package:tindako/features/catalog/domain/addons.dart';
import 'package:tindako/features/catalog/domain/catalog_kinds.dart';
import 'package:tindako/features/catalog/domain/deposits.dart';
import 'package:tindako/features/catalog/domain/service_pricing.dart';
import 'package:tindako/features/catalog/domain/units.dart';
import 'package:tindako/features/sales/domain/business_date.dart';
import 'package:tindako/features/sales/domain/payment.dart';
import 'package:tindako/features/sales/domain/sale_models.dart';
import 'package:tindako/features/sales/domain/sale_quote.dart';

// Pure arithmetic and rules; synthetic items only.

Matcher _sale(SaleError e) =>
    throwsA(isA<SaleException>().having((x) => x.code, 'code', e));

SellableInfo _item(
  String id, {
  int price = 1500,
  SellableKind kind = SellableKind.merchandise,
  StockPolicy policy = StockPolicy.untracked,
  PoolUse? pool,
  List<PoolUse> supplies = const [],
  ServicePricingConfig? pricing,
  UnitDef? unit,
  DepositRule? deposit,
  PoolUse? container,
  List<AddonOption> addons = const [],
}) => SellableInfo(
  variantId: id,
  productId: 'p-$id',
  productName: id,
  variantLabel: '1',
  sku: id.toUpperCase(),
  kind: kind,
  stockPolicy: policy,
  priceCentavos: price,
  pool: pool,
  supplies: supplies,
  pricing: pricing,
  pricingUnit: unit,
  deposit: deposit,
  container: container,
  addons: addons,
);

PoolInfo _pool(String id, int onHand, {bool initialized = true}) => PoolInfo(
  itemId: id,
  name: id,
  initialized: initialized,
  active: true,
  onHand: onHand,
);

CartLine _line(
  String v, {
  int q = 1,
  Map<String, int> addons = const {},
  int empties = 0,
  int? sq,
  int? manual,
}) => CartLine(
  id: 'l-$v-$q',
  variantId: v,
  quantity: q,
  addons: addons,
  emptiesReturned: empties,
  serviceQuantity: sq,
  manualCentavos: manual,
);

const _page = UnitDef(
  id: 'u-page',
  code: 'page',
  dimension: UnitDimension.count,
  factor: 1,
);
const _hour = UnitDef(
  id: 'u-hour',
  code: 'hour',
  dimension: UnitDimension.time,
  factor: 60,
);

void main() {
  group('business date (Asia/Manila, UTC+8)', () {
    test('midnight in Manila is 16:00 UTC the day before', () {
      expect(
        BusinessDate.of(DateTime.utc(2026, 12, 11, 15, 59, 59)),
        '2026-12-11',
      );
      expect(BusinessDate.of(DateTime.utc(2026, 12, 11, 16)), '2026-12-12');
      expect(BusinessDate.of(DateTime.utc(2026, 12, 31, 16)), '2027-01-01');
    });

    test('the phone time zone does not matter', () {
      final instant = DateTime.utc(2026, 6, 30, 20);
      expect(BusinessDate.of(instant.toLocal()), BusinessDate.of(instant));
      expect(
        BusinessDate.ofMillis(instant.millisecondsSinceEpoch),
        '2026-07-01',
      );
    });

    test('previous day', () {
      expect(BusinessDate.previous('2026-03-01'), '2026-02-28');
      expect(BusinessDate.previous('2027-01-01'), '2026-12-31');
    });
  });

  group('payment', () {
    test('cash ₱100 for ₱35: change ₱65, net ₱35', () {
      final p = SettledPayment.settle(3500, const CashInput(10000));
      expect(
        (p.method, p.tenderedCentavos, p.changeCentavos, p.netCentavos),
        (PaymentMethod.cash, 10000, 6500, 3500),
      );
    });

    test('exact cash gives zero change; short cash is refused', () {
      expect(
        SettledPayment.settle(3500, const CashInput(3500)).changeCentavos,
        0,
      );
      expect(
        () => SettledPayment.settle(3500, const CashInput(3499)),
        _sale(SaleError.paymentInsufficient),
      );
    });

    test('GCash: exact amount, no change, attendant must confirm', () {
      final p = SettledPayment.settle(
        3500,
        const GcashInput(confirmed: true, reference: '  1234 5678  '),
      );
      expect(
        (p.method, p.netCentavos, p.tenderedCentavos, p.changeCentavos),
        (PaymentMethod.gcash, 3500, null, null),
      );
      expect(p.reference, '1234 5678');
      expect(
        () => SettledPayment.settle(3500, const GcashInput(confirmed: false)),
        _sale(SaleError.gcashNotConfirmed),
      );
      expect(
        () => SettledPayment.settle(
          3500,
          GcashInput(confirmed: true, reference: 'x' * 41),
        ),
        _sale(SaleError.textTooLong),
      );
    });

    test('a zero total needs explicit confirmation', () {
      expect(
        () => SettledPayment.settle(0, const CashInput(0)),
        _sale(SaleError.zeroTotalNotConfirmed),
      );
      expect(
        SettledPayment.settle(
          0,
          const CashInput(0),
          zeroConfirmed: true,
        ).netCentavos,
        0,
      );
    });

    test('amounts beyond the limit are refused', () {
      expect(
        () => SettledPayment.settle(
          100,
          const CashInput(SaleLimits.maxTotalCentavos + 1),
        ),
        _sale(SaleError.amountTooLarge),
      );
    });

    test('quick cash buttons: exact, then bills that cover the total', () {
      expect(SettledPayment.quickTenders(3500), [3500, 5000, 10000, 20000]);
      expect(SettledPayment.quickTenders(150000), [150000]);
    });
  });

  group('cart line', () {
    test('JSON round trip keeps every choice', () {
      const l = CartLine(
        id: 'a',
        variantId: 'v',
        quantity: 2,
        serviceQuantity: 30,
        manualCentavos: 1000,
        addons: {'x': 1},
        emptiesReturned: 1,
        seenAmountCentavos: 4400,
      );
      final back = CartLine.fromJson(l.toJson());
      expect(back.toJson(), l.toJson());
    });

    test('lines merge only with the same configuration', () {
      final a = _line('v', addons: {'paluto': 1});
      expect(
        a.sameConfiguration(_line('v', q: 3, addons: {'paluto': 1})),
        isTrue,
      );
      expect(a.sameConfiguration(_line('v', addons: {'paluto': 0})), isFalse);
      expect(
        a.sameConfiguration(_line('v', addons: {'paluto': 1}, empties: 1)),
        isFalse,
      );
      expect(
        _line('v').sameConfiguration(_line('v', addons: {'x': 0})),
        isTrue,
      );
    });
  });

  group('quote', () {
    test(
      'Pancit Canton ₱15 + paluto ₱5 + plate ₱2 = ₱22, plate taken once',
      () {
        final paluto = _item('paluto', price: 500, kind: SellableKind.service);
        final plate = _item(
          'plate',
          price: 200,
          policy: StockPolicy.tracked,
          pool: const PoolUse('plates', 1),
        );
        final pancit = _item(
          'pancit',
          policy: StockPolicy.tracked,
          pool: const PoolUse('pancit', 1),
          addons: [
            AddonOption(
              rule: const AddonRule(
                parentProductId: 'p-pancit',
                addonVariantId: 'paluto',
                maxQuantity: 1,
                defaultQuantity: 1,
              ),
              target: paluto,
            ),
            AddonOption(
              rule: const AddonRule(
                parentProductId: 'p-pancit',
                addonVariantId: 'plate',
                maxQuantity: 1,
                defaultQuantity: 1,
              ),
              target: plate,
            ),
          ],
        );
        final q = SaleQuote.build(
          [
            _line('pancit', addons: {'paluto': 1, 'plate': 1}),
          ],
          CatalogSnapshot(
            sellables: {'pancit': pancit},
            pools: {
              'pancit': _pool('pancit', 10),
              'plates': _pool('plates', 10),
            },
          ),
        );
        expect(q.totalCentavos, 2200);
        expect(
          (q.merchandiseCentavos, q.serviceCentavos, q.chargeCentavos),
          (1700, 500, 0),
        );
        expect(q.need, {'pancit': 1, 'plates': 1});
      },
    );

    test('printing 3 pages × ₱5 = ₱15 and takes 3 sheets of paper', () {
      final printing = _item(
        'print',
        price: 500,
        kind: SellableKind.service,
        pricing: const ServicePricingConfig(
          mode: ServicePricingMode.perQuantity,
          unitId: 'u-page',
        ),
        unit: _page,
        supplies: const [PoolUse('paper', 1)],
      );
      final q = SaleQuote.build(
        [_line('print', sq: 3)],
        CatalogSnapshot(
          sellables: {'print': printing},
          pools: {'paper': _pool('paper', 100)},
        ),
      );
      expect(q.totalCentavos, 1500);
      expect(q.serviceCentavos, 1500);
      expect(q.need, {'paper': 3});
    });

    test('charging ₱10/hour × 30 minutes = ₱5', () {
      final charging = _item(
        'charge',
        price: 1000,
        kind: SellableKind.service,
        pricing: const ServicePricingConfig(
          mode: ServicePricingMode.perDuration,
          unitId: 'u-hour',
        ),
        unit: _hour,
      );
      final snap = CatalogSnapshot(
        sellables: {'charge': charging},
        pools: const {},
      );
      expect(
        SaleQuote.build([_line('charge', sq: 30)], snap).totalCentavos,
        500,
      );
      expect(
        () => SaleQuote.build([_line('charge')], snap),
        _sale(SaleError.serviceInputRequired),
      );
      expect(
        () => SaleQuote.build([_line('charge', q: 2, sq: 30)], snap),
        _sale(SaleError.invalidQuantity),
      );
    });

    test('a supply on a per-duration service is refused, not guessed', () {
      final charging = _item(
        'charge',
        price: 1000,
        kind: SellableKind.service,
        pricing: const ServicePricingConfig(
          mode: ServicePricingMode.perDuration,
          unitId: 'u-hour',
        ),
        unit: _hour,
        supplies: const [PoolUse('cable', 1)],
      );
      expect(
        () => SaleQuote.build(
          [_line('charge', sq: 30)],
          CatalogSnapshot(
            sellables: {'charge': charging},
            pools: {'cable': _pool('cable', 5)},
          ),
        ),
        _sale(SaleError.ambiguousSupply),
      );
    });

    test('a manual price must be within the configured range', () {
      final repair = _item(
        'repair',
        kind: SellableKind.service,
        pricing: const ServicePricingConfig(
          mode: ServicePricingMode.manual,
          manualMinCentavos: 2000,
          manualMaxCentavos: 10000,
        ),
      );
      final snap = CatalogSnapshot(
        sellables: {'repair': repair},
        pools: const {},
      );
      expect(
        SaleQuote.build([_line('repair', manual: 5000)], snap).totalCentavos,
        5000,
      );
      expect(
        () => SaleQuote.build([_line('repair', manual: 1999)], snap),
        _sale(SaleError.manualOutOfRange),
      );
      expect(
        () => SaleQuote.build([_line('repair')], snap),
        _sale(SaleError.serviceInputRequired),
      );
    });

    test(
      'two drinks ₱15 with one empty: revenue ₱30, deposit ₱5, total ₱35',
      () {
        final drink = _item(
          'coke',
          policy: StockPolicy.tracked,
          pool: const PoolUse('full', 1),
          deposit: const DepositRule(
            variantId: 'coke',
            containerLabel: 'Bote',
            depositCentavos: 500,
          ),
          container: const PoolUse('empties', 1),
        );
        final snap = CatalogSnapshot(
          sellables: {'coke': drink},
          pools: {'full': _pool('full', 24), 'empties': _pool('empties', 0)},
        );
        final q = SaleQuote.build([_line('coke', q: 2, empties: 1)], snap);
        expect(
          (q.revenueCentavos, q.depositCentavos, q.totalCentavos),
          (3000, 500, 3500),
        );
        final l = q.lines.single;
        expect(
          (l.containersRequired, l.emptiesAccepted, l.containersCharged),
          (2, 1, 1),
        );
        expect(q.need, {'full': 2});
        expect(q.receipts.single.quantity, 1);
        expect(
          () => SaleQuote.build([_line('coke', q: 2, empties: 3)], snap),
          _sale(SaleError.excessEmpties),
        );
      },
    );

    test('a deposit item without a matching empty-bottle pool is refused', () {
      final drink = _item(
        'coke',
        deposit: const DepositRule(
          variantId: 'coke',
          containerLabel: 'Bote',
          depositCentavos: 500,
        ),
      );
      expect(
        () => SaleQuote.build([
          _line('coke'),
        ], CatalogSnapshot(sellables: {'coke': drink}, pools: const {})),
        _sale(SaleError.depositSetupNeeded),
      );
    });

    test('shared oil: 2 × 250 mL + 1 × 500 mL takes 1,000 mL once', () {
      final s250 = _item(
        'o250',
        policy: StockPolicy.bulkShared,
        pool: const PoolUse('oil', 250),
      );
      final s500 = _item(
        'o500',
        policy: StockPolicy.bulkShared,
        pool: const PoolUse('oil', 500),
      );
      final snap = CatalogSnapshot(
        sellables: {'o250': s250, 'o500': s500},
        pools: {'oil': _pool('oil', 5000)},
      );
      final q = SaleQuote.build([_line('o250', q: 2), _line('o500')], snap);
      expect(q.need, {'oil': 1000});
      // 5,000 mL cannot cover 21 × 250 mL: the sizes are alternatives.
      expect(
        () => SaleQuote.build([_line('o250', q: 20), _line('o500')], snap),
        _sale(SaleError.insufficientStock),
      );
    });

    test('a tracked item without stock set up cannot be sold', () {
      final noPool = _item('a', policy: StockPolicy.tracked);
      expect(
        () => SaleQuote.build([
          _line('a'),
        ], CatalogSnapshot(sellables: {'a': noPool}, pools: const {})),
        _sale(SaleError.stockSetupNeeded),
      );
      final uninit = _item(
        'b',
        policy: StockPolicy.tracked,
        pool: const PoolUse('b', 1),
      );
      expect(
        () => SaleQuote.build(
          [_line('b')],
          CatalogSnapshot(
            sellables: {'b': uninit},
            pools: {'b': _pool('b', 0, initialized: false)},
          ),
        ),
        _sale(SaleError.stockSetupNeeded),
      );
    });

    test('one line reaching a pool twice is a double deduction', () {
      final plate = _item(
        'plate',
        price: 200,
        policy: StockPolicy.tracked,
        pool: const PoolUse('plates', 1),
      );
      final pancit = _item(
        'pancit',
        supplies: const [PoolUse('plates', 1)],
        addons: [
          AddonOption(
            rule: const AddonRule(
              parentProductId: 'p-pancit',
              addonVariantId: 'plate',
              defaultQuantity: 1,
            ),
            target: plate,
          ),
        ],
      );
      expect(
        () => SaleQuote.build(
          [
            _line('pancit', addons: {'plate': 1}),
          ],
          CatalogSnapshot(
            sellables: {'pancit': pancit},
            pools: {'plates': _pool('plates', 10)},
          ),
        ),
        _sale(SaleError.duplicateConsumption),
      );
    });

    test('two lines using the same pool legitimately add up', () {
      final a = _item(
        'a',
        policy: StockPolicy.tracked,
        pool: const PoolUse('rice', 1000),
      );
      final b = _item(
        'b',
        policy: StockPolicy.tracked,
        pool: const PoolUse('rice', 500),
      );
      final q = SaleQuote.build(
        [_line('a'), _line('b', q: 2)],
        CatalogSnapshot(
          sellables: {'a': a, 'b': b},
          pools: {'rice': _pool('rice', 2000)},
        ),
      );
      expect(q.need, {'rice': 2000});
      expect(q.intents, hasLength(2));
    });

    test('required add-ons cannot be dropped; bounds are enforced', () {
      final cup = _item('cup', price: 100);
      final coffee = _item(
        'coffee',
        addons: [
          AddonOption(
            rule: const AddonRule(
              parentProductId: 'p-coffee',
              addonVariantId: 'cup',
              required: true,
              minQuantity: 1,
              defaultQuantity: 1,
              maxQuantity: 2,
            ),
            target: cup,
          ),
        ],
      );
      final snap = CatalogSnapshot(
        sellables: {'coffee': coffee},
        pools: const {},
      );
      expect(
        () => SaleQuote.build([_line('coffee')], snap),
        _sale(SaleError.addonInvalid),
      );
      expect(
        () => SaleQuote.build([
          _line('coffee', addons: {'cup': 3}),
        ], snap),
        _sale(SaleError.addonInvalid),
      );
      expect(
        () => SaleQuote.build([
          _line('coffee', addons: {'cup': 1, 'ghost': 1}),
        ], snap),
        _sale(SaleError.addonInvalid),
      );
      // Per-unit add-on: 2 coffees → 2 cups.
      final q = SaleQuote.build([
        _line('coffee', q: 2, addons: {'cup': 1}),
      ], snap);
      expect(q.lines.single.addons.single.units, 2);
      expect(q.totalCentavos, 2 * 1500 + 2 * 100);
    });

    test('a per-line add-on is charged once whatever the quantity', () {
      final bag = _item('bag', price: 300, kind: SellableKind.charge);
      final eggs = _item(
        'eggs',
        price: 900,
        addons: [
          AddonOption(
            rule: const AddonRule(
              parentProductId: 'p-eggs',
              addonVariantId: 'bag',
              chargePer: ChargePer.line,
              defaultQuantity: 1,
            ),
            target: bag,
          ),
        ],
      );
      final q = SaleQuote.build([
        _line('eggs', q: 6, addons: {'bag': 1}),
      ], CatalogSnapshot(sellables: {'eggs': eggs}, pools: const {}));
      expect((q.merchandiseCentavos, q.chargeCentavos), (5400, 300));
    });

    test('deleted items, empty carts and overflow are refused', () {
      final snap = CatalogSnapshot(
        sellables: {'a': _item('a')},
        pools: const {},
      );
      expect(() => SaleQuote.build([], snap), _sale(SaleError.emptyCart));
      expect(
        () => SaleQuote.build([_line('gone')], snap),
        _sale(SaleError.unavailable),
      );
      expect(
        () => SaleQuote.build([_line('a', q: 0)], snap),
        _sale(SaleError.invalidQuantity),
      );
      final dear = _item('dear', price: 900000000);
      expect(
        () => SaleQuote.build([
          _line('dear', q: 2),
        ], CatalogSnapshot(sellables: {'dear': dear}, pools: const {})),
        _sale(SaleError.amountTooLarge),
      );
    });
  });
}
