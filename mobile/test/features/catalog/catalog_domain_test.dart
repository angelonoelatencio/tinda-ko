import 'package:flutter_test/flutter_test.dart';
import 'package:tindako/features/catalog/domain/addons.dart';
import 'package:tindako/features/catalog/domain/catalog_kinds.dart';
import 'package:tindako/features/catalog/domain/deposits.dart';
import 'package:tindako/features/catalog/domain/line_preview.dart';
import 'package:tindako/features/catalog/domain/service_pricing.dart';
import 'package:tindako/features/catalog/domain/units.dart';
import 'package:tindako/features/products/domain/pricing.dart';

const page = UnitDef(
  id: 'u-page',
  code: 'page',
  dimension: UnitDimension.count,
  factor: 1,
);
const minute = UnitDef(
  id: 'u-min',
  code: 'minute',
  dimension: UnitDimension.time,
  factor: 1,
);
const hour = UnitDef(
  id: 'u-hour',
  code: 'hour',
  dimension: UnitDimension.time,
  factor: 60,
);
const kg = UnitDef(
  id: 'u-kg',
  code: 'kilogram',
  dimension: UnitDimension.mass,
  factor: 1000,
);
const gram = UnitDef(
  id: 'u-g',
  code: 'gram',
  dimension: UnitDimension.mass,
  factor: 1,
);

int quote(
  ServicePricingMode mode,
  int rate, {
  int quantity = 1,
  UnitDef? unit,
  int? manual,
  int? min,
  int? max,
}) => ServiceQuote.compute(
  config: ServicePricingConfig(
    mode: mode,
    unitId: unit?.id,
    manualMinCentavos: min,
    manualMaxCentavos: max,
  ),
  rateCentavos: rate,
  quantity: quantity,
  unit: unit,
  manualAmountCentavos: manual,
).totalCentavos;

void main() {
  group('kinds and accounting', () {
    test('defaults and revenue classification', () {
      expect(SellableKind.fromCode('unknown'), SellableKind.merchandise);
      expect(
        StockPolicy.defaultFor(SellableKind.service),
        StockPolicy.untracked,
      );
      expect(AccountingCategory.depositLiability.isRevenue, isFalse);
      expect(AccountingCategory.financialPrincipal.isRevenue, isFalse);
      expect(AccountingCategory.chargeRevenue.isRevenue, isTrue);
    });
  });

  group('units', () {
    test('exact conversions', () {
      expect(UnitMath.toBase(2, hour), 120);
      expect(UnitMath.convert(3, kg, gram), 3000);
      expect(UnitMath.convert(120, minute, hour), 2);
    });

    test(
      'rejects cross-dimension, inexact precision, bad factors, overflow',
      () {
        expect(
          () => UnitMath.convert(1, kg, hour),
          throwsA(
            isA<UnitException>().having(
              (e) => e.code,
              'code',
              UnitError.crossDimension,
            ),
          ),
        );
        expect(
          () => UnitMath.convert(90, minute, hour),
          throwsA(
            isA<UnitException>().having(
              (e) => e.code,
              'code',
              UnitError.unsupportedPrecision,
            ),
          ),
        );
        expect(() => UnitMath.checkFactor(0), throwsA(isA<UnitException>()));
        expect(
          () => UnitMath.toBase(1 << 40, kg),
          throwsA(
            isA<UnitException>().having(
              (e) => e.code,
              'code',
              UnitError.quantityTooLarge,
            ),
          ),
        );
      },
    );
  });

  group('service pricing (sample scenarios)', () {
    test('B&W printing ₱3/page × 5 = ₱15; photocopy ₱2 × 5 = ₱10', () {
      expect(
        quote(ServicePricingMode.perQuantity, 300, quantity: 5, unit: page),
        1500,
      );
      expect(
        quote(ServicePricingMode.perQuantity, 200, quantity: 5, unit: page),
        1000,
      );
    });

    test('charging ₱10/hour × 30 minutes = ₱5', () {
      expect(
        quote(ServicePricingMode.perDuration, 1000, quantity: 30, unit: hour),
        500,
      );
    });

    test('paluto ₱5/pack × 2 = ₱10; patimpla ₱5 per cup', () {
      expect(quote(ServicePricingMode.fixed, 500, quantity: 2), 1000);
      expect(quote(ServicePricingMode.fixed, 500), 500);
    });

    test('fractional duration rounds half up to the centavo', () {
      // ₱10/hour × 1 minute = 16.666… centavos → 17.
      final q = ServiceQuote.compute(
        config: const ServicePricingConfig(
          mode: ServicePricingMode.perDuration,
          unitId: 'u-hour',
        ),
        rateCentavos: 1000,
        quantity: 1,
        unit: hour,
      );
      expect(q.totalCentavos, 17);
      expect(q.exact, isFalse);
      // ₱1 per hour × 30 min = 50 centavos exactly.
      expect(
        quote(ServicePricingMode.perDuration, 100, quantity: 30, unit: hour),
        50,
      );
    });

    test(
      'manual amount within bounds; never negative; out of range refused',
      () {
        expect(
          quote(
            ServicePricingMode.manual,
            0,
            manual: 2500,
            min: 1000,
            max: 5000,
          ),
          2500,
        );
        for (final bad in [-1, 999, 5001]) {
          expect(
            () => quote(
              ServicePricingMode.manual,
              0,
              manual: bad,
              min: 1000,
              max: 5000,
            ),
            throwsA(isA<ServicePricingException>()),
            reason: '$bad',
          );
        }
        expect(
          () => quote(ServicePricingMode.manual, 0, manual: -5),
          throwsA(isA<ServicePricingException>()),
        );
      },
    );

    test(
      'invalid inputs: missing/wrong unit, zero quantity, overflow, bounds',
      () {
        expect(
          () => quote(ServicePricingMode.perQuantity, 300, quantity: 5),
          throwsA(
            isA<ServicePricingException>().having(
              (e) => e.code,
              'code',
              ServicePricingError.missingUnit,
            ),
          ),
        );
        expect(
          () => quote(
            ServicePricingMode.perDuration,
            300,
            quantity: 5,
            unit: page,
          ),
          throwsA(
            isA<ServicePricingException>().having(
              (e) => e.code,
              'code',
              ServicePricingError.wrongUnitDimension,
            ),
          ),
        );
        expect(
          () => quote(ServicePricingMode.fixed, 300, quantity: 0),
          throwsA(isA<ServicePricingException>()),
        );
        expect(
          () => quote(
            ServicePricingMode.perQuantity,
            maxCentavos,
            quantity: 100000,
            unit: page,
          ),
          throwsA(
            isA<ServicePricingException>().having(
              (e) => e.code,
              'code',
              ServicePricingError.amountTooLarge,
            ),
          ),
        );
        expect(
          () => const ServicePricingConfig(
            mode: ServicePricingMode.manual,
            manualMinCentavos: 500,
            manualMaxCentavos: 100,
          ).validate(),
          throwsA(isA<ServicePricingException>()),
        );
      },
    );
  });

  group('add-ons', () {
    const productRule = AddonRule(
      id: 'a',
      parentProductId: 'canton',
      addonVariantId: 'paluto',
      maxQuantity: 1,
    );
    const variantOverride = AddonRule(
      id: 'b',
      parentProductId: 'canton',
      parentVariantId: 'canton-big',
      addonVariantId: 'paluto',
      required: true,
      minQuantity: 1,
      defaultQuantity: 1,
      maxQuantity: 2,
    );

    test('variant rule overrides the product rule for the same add-on', () {
      final small = AddonResolver.effective(
        [productRule, variantOverride],
        productId: 'canton',
        variantId: 'canton-small',
      );
      final big = AddonResolver.effective(
        [productRule, variantOverride],
        productId: 'canton',
        variantId: 'canton-big',
      );
      expect(small.single.id, 'a');
      expect(big.single.id, 'b');
    });

    test('inactive rules are ignored', () {
      expect(
        AddonResolver.effective(
          [
            const AddonRule(
              parentProductId: 'p',
              addonVariantId: 'x',
              active: false,
            ),
          ],
          productId: 'p',
          variantId: 'v',
        ),
        isEmpty,
      );
    });

    test('cycle detection: self, direct and indirect', () {
      final edges = {
        'canton': {'paluto'},
        'paluto': {'plate'},
      };
      expect(
        AddonResolver.createsCycle(
          edges,
          parentProductId: 'x',
          targetProductId: 'x',
        ),
        isTrue,
      );
      expect(
        AddonResolver.createsCycle(
          edges,
          parentProductId: 'plate',
          targetProductId: 'canton',
        ),
        isTrue,
      );
      expect(
        AddonResolver.createsCycle(
          edges,
          parentProductId: 'canton',
          targetProductId: 'plate',
        ),
        isFalse,
      );
    });

    test('bounds: min ≤ default ≤ max; required needs min ≥ 1', () {
      expect(
        () => const AddonRule(
          parentProductId: 'p',
          addonVariantId: 'x',
          minQuantity: 2,
          maxQuantity: 1,
        ).validateBounds(),
        throwsA(
          isA<AddonException>().having(
            (e) => e.code,
            'code',
            AddonError.invalidBounds,
          ),
        ),
      );
      expect(
        () => const AddonRule(
          parentProductId: 'p',
          addonVariantId: 'x',
          required: true,
        ).validateBounds(),
        throwsA(
          isA<AddonException>().having(
            (e) => e.code,
            'code',
            AddonError.requiredNeedsMinimum,
          ),
        ),
      );
      productRule.validateBounds();
      variantOverride.validateBounds();
    });

    test('preview: Pancit Canton ₱15 + paluto ₱5 + plate ₱2 = ₱22', () {
      const palutoRule = AddonRule(
        parentProductId: 'canton',
        addonVariantId: 'paluto',
      );
      const plateRule = AddonRule(
        parentProductId: 'canton',
        addonVariantId: 'plate',
      );
      final p = LinePreview.build(
        label: 'Pancit Canton',
        kind: SellableKind.merchandise,
        priceCentavos: 1500,
        quantity: 1,
        rules: const [palutoRule, plateRule],
        addons: const [
          AddonChoice(
            rule: palutoRule,
            label: 'Paluto',
            kind: SellableKind.service,
            priceCentavos: 500,
            quantity: 1,
          ),
          AddonChoice(
            rule: plateRule,
            label: 'Plato',
            kind: SellableKind.merchandise,
            priceCentavos: 200,
            quantity: 1,
          ),
        ],
      );
      expect(p.totalCentavos, 2200);
      expect(p.lines.map((l) => l.category), [
        AccountingCategory.merchandiseRevenue,
        AccountingCategory.serviceRevenue,
        AccountingCategory.merchandiseRevenue,
      ]);
    });

    test('per-unit vs per-line charging; required add-on must be chosen', () {
      const perUnit = AddonRule(
        parentProductId: 'p',
        addonVariantId: 'a',
        maxQuantity: 3,
      );
      const perLine = AddonRule(
        parentProductId: 'p',
        addonVariantId: 'b',
        chargePer: ChargePer.line,
      );
      final p = LinePreview.build(
        label: 'P',
        kind: SellableKind.merchandise,
        priceCentavos: 1000,
        quantity: 3,
        addons: const [
          AddonChoice(
            rule: perUnit,
            label: 'A',
            kind: SellableKind.service,
            priceCentavos: 100,
            quantity: 1,
          ),
          AddonChoice(
            rule: perLine,
            label: 'B',
            kind: SellableKind.charge,
            priceCentavos: 200,
            quantity: 1,
          ),
        ],
      );
      expect(p.lines[1].quantity, 3);
      expect(p.lines[2].quantity, 1);
      expect(p.totalCentavos, 3000 + 300 + 200);

      const required = AddonRule(
        parentProductId: 'p',
        addonVariantId: 'r',
        required: true,
        minQuantity: 1,
        defaultQuantity: 1,
      );
      expect(
        () => LinePreview.build(
          label: 'P',
          kind: SellableKind.merchandise,
          priceCentavos: 1000,
          quantity: 1,
          rules: const [required],
        ),
        throwsA(isA<AddonException>()),
      );
      expect(
        () => LinePreview.build(
          label: 'P',
          kind: SellableKind.merchandise,
          priceCentavos: 1000,
          quantity: 1,
          addons: const [
            AddonChoice(
              rule: perUnit,
              label: 'A',
              kind: SellableKind.service,
              priceCentavos: 1,
              quantity: 4,
            ),
          ],
        ),
        throwsA(isA<AddonException>()),
      );
    });
  });

  group('packaging charge vs cost', () {
    const bottleRule = AddonRule(
      parentProductId: 'ice',
      addonVariantId: 'bottle',
    );
    AddonChoice bottle() => AddonChoice(
      rule: bottleRule,
      label: 'Bagong bote',
      kind: SellableKind.charge,
      chargeClass: ChargeClass.packaging,
      priceCentavos: 200,
      quantity: 1,
      exactCost: Rational.ofInt(150),
    );

    test('the charge is non-refundable revenue, not a deposit', () {
      final p = LinePreview.build(
        label: 'Ice tubig',
        kind: SellableKind.merchandise,
        priceCentavos: 1000,
        quantity: 1,
        addons: [bottle()],
      );
      expect(p.lines.last.category, AccountingCategory.chargeRevenue);
      expect(p.depositCentavos, 0);
      expect(p.revenueCentavos, 1200);
    });

    test('packaging cost is counted once', () {
      // Parent cost already includes ₱1.50 packaging: do not add again.
      final included = LinePreview.build(
        label: 'Ice tubig',
        kind: SellableKind.merchandise,
        priceCentavos: 1000,
        quantity: 1,
        addons: [bottle()],
        parentExactCost: Rational.ofInt(650),
        parentPackagingCostCentavos: 150,
      );
      expect(included.estimatedCost, Rational.ofInt(650));
      // Parent cost without packaging: the bottle's cost is added once.
      final separate = LinePreview.build(
        label: 'Ice tubig',
        kind: SellableKind.merchandise,
        priceCentavos: 1000,
        quantity: 1,
        addons: [bottle()],
        parentExactCost: Rational.ofInt(500),
      );
      expect(separate.estimatedCost, Rational.ofInt(650));
    });
  });

  group('bottle deposits', () {
    const rule = DepositRule(
      variantId: 'coke',
      containerLabel: 'Bote',
      depositCentavos: 500,
    );

    test('two softdrinks ₱15, one empty returned → ₱30 + ₱5 = ₱35', () {
      final p = LinePreview.build(
        label: 'Softdrink',
        kind: SellableKind.merchandise,
        priceCentavos: 1500,
        quantity: 2,
        deposit: rule,
        depositLabel: 'Deposito',
        returnedContainers: 1,
      );
      expect(p.totalCentavos, 3500);
      expect(p.revenueCentavos, 3000, reason: 'deposits are not revenue');
      expect(p.depositCentavos, 500);
      expect(p.lines.last.category, AccountingCategory.depositLiability);
    });

    test('zero, partial and full exchange; multiple containers per unit', () {
      int amount(int sold, int back, {int per = 1}) => DepositPreview.compute(
        rule: DepositRule(
          variantId: 'v',
          containerLabel: 'B',
          depositCentavos: 500,
          containersPerUnit: per,
        ),
        unitsSold: sold,
        returnedEligible: back,
      ).amountCentavos;
      expect(amount(2, 0), 1000);
      expect(amount(2, 1), 500);
      expect(amount(2, 2), 0);
      expect(amount(1, 1, per: 2), 500);
    });

    test('excess or negative returns are rejected', () {
      expect(
        () => DepositPreview.compute(
          rule: rule,
          unitsSold: 1,
          returnedEligible: 2,
        ),
        throwsA(
          isA<DepositException>().having(
            (e) => e.code,
            'code',
            DepositError.excessReturn,
          ),
        ),
      );
      expect(
        () => DepositPreview.compute(
          rule: rule,
          unitsSold: 1,
          returnedEligible: -1,
        ),
        throwsA(isA<DepositException>()),
      );
    });
  });
}
