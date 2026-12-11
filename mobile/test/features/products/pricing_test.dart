import 'package:flutter_test/flutter_test.dart';
import 'package:tindako/core/money/centavos.dart';
import 'package:tindako/features/products/domain/pricing.dart';

Matcher _pricingError(PricingError code) =>
    throwsA(isA<PricingException>().having((e) => e.code, 'code', code));

void main() {
  group('plan example as literally stated: ₱350 / 5 L, 250 mL + ₱2', () {
    // C×q/Q + P = 35000×250/5000 + 200 = 1750 + 200 = ₱19.50. The plan text
    // says ₱19.00; its later figures all derive from ₱19.00 (next group).
    final cost = PortionCost.fromBulk(
      bulkCostCentavos: 35000,
      bulkQuantity: 5000,
      portionQuantity: 250,
      packagingCentavos: 200,
    );

    test('portion cost is ₱19.50', () => expect(cost, Rational.ofInt(1950)));
    test('20% markup → ₱23.40 → whole peso ₱24.00; 20% margin → ₱24.38', () {
      expect(PriceSuggestion.fromMarkup(cost, 2000), 2340);
      expect(
        PriceSuggestion.fromMarkup(cost, 2000, rounding: PriceRounding.peso),
        2400,
      );
      expect(PriceSuggestion.fromMargin(cost, 2000), 2438);
      final e = ProfitEstimate.of(sellingPriceCentavos: 2300, exactCost: cost);
      expect((e.profitCentavos, e.marginBasisPoints), (350, 1522));
    });
  });

  group(
    'plan figures from a ₱19.00 portion cost (₱17.50 oil + ₱1.50 bottle)',
    () {
      final cost = PortionCost.fromBulk(
        bulkCostCentavos: 35000,
        bulkQuantity: 5000,
        portionQuantity: 250,
        packagingCentavos: 150,
      );

      test('portion cost is exactly ₱19.00', () {
        expect(cost, Rational.ofInt(1900));
      });

      test('20% markup → ₱22.80; whole-peso rounding → ₱23.00', () {
        expect(PriceSuggestion.fromMarkup(cost, 2000), 2280);
        expect(
          PriceSuggestion.fromMarkup(cost, 2000, rounding: PriceRounding.peso),
          2300,
        );
        expect(
          PriceSuggestion.fromMarkup(
            cost,
            2000,
            rounding: PriceRounding.fivePesos,
          ),
          2500,
        );
      });

      test('at ₱23.00: profit ₱4.00, margin 17.39%, markup 21.05%', () {
        final e = ProfitEstimate.of(
          sellingPriceCentavos: 2300,
          exactCost: cost,
        );
        expect(e.costCentavos, 1900);
        expect(e.profitCentavos, 400);
        expect(e.marginBasisPoints, 1739);
        expect(formatBasisPoints(e.marginBasisPoints!), '17.39%');
        expect(e.markupBasisPoints, 2105);
        expect(e.belowCost, isFalse);
      });

      test('20% margin target → ₱23.75 (markup and margin differ)', () {
        expect(PriceSuggestion.fromMargin(cost, 2000), 2375);
        expect(
          PriceSuggestion.fromMargin(cost, 2000),
          isNot(PriceSuggestion.fromMarkup(cost, 2000)),
        );
      });
    },
  );

  group('exact rational rounding', () {
    test('₱1 for 3 pieces: no double rounding', () {
      final cost = PortionCost.fromBulk(
        bulkCostCentavos: 100,
        bulkQuantity: 3,
        portionQuantity: 1,
      );
      expect(cost, Rational(BigInt.from(100), BigInt.from(3)));
      // Displayed cost rounds half-up once: 33.33… → 33.
      expect(
        ProfitEstimate.of(
          sellingPriceCentavos: 0,
          exactCost: cost,
        ).costCentavos,
        33,
      );
      // 0% markup still rounds the exact cost UP: 33.33… → 34.
      expect(PriceSuggestion.fromMarkup(cost, 0), 34);
      // 50% markup: 33.33… × 1.5 = 50 exactly (rounding the cost first
      // to 33 would give 49.5 → 50 too, but 34 would give 51).
      expect(PriceSuggestion.fromMarkup(cost, 5000), 50);
    });

    test('rounding boundaries are exact', () {
      expect(PriceSuggestion.fromMarkup(Rational.ofInt(1000), 0), 1000);
      expect(
        PriceSuggestion.fromMarkup(
          Rational.ofInt(1000),
          0,
          rounding: PriceRounding.peso,
        ),
        1000,
      );
      expect(
        PriceSuggestion.fromMarkup(
          Rational.ofInt(1001),
          0,
          rounding: PriceRounding.peso,
        ),
        1100,
      );
      final half = Rational(BigInt.from(5), BigInt.two); // 2.5
      expect(half.roundHalfAwayFromZero(), BigInt.from(3));
      final negHalf = Rational(BigInt.from(-5), BigInt.two);
      expect(negHalf.roundHalfAwayFromZero(), BigInt.from(-3));
      expect(half.ceil(), BigInt.from(3));
      expect(negHalf.ceil(), BigInt.from(-2));
    });

    test('negative profit rounds half away from zero', () {
      // cost 100.5, price 100 → profit −0.5 → −1.
      final e = ProfitEstimate.of(
        sellingPriceCentavos: 100,
        exactCost: Rational(BigInt.from(201), BigInt.two),
      );
      expect(e.profitCentavos, -1);
      expect(e.belowCost, isTrue);
    });
  });

  group('undefined and unknown values', () {
    test('unknown cost: profit and margin unavailable, not zero', () {
      final e = ProfitEstimate.of(sellingPriceCentavos: 2300, exactCost: null);
      expect(e.costKnown, isFalse);
      expect(e.profitCentavos, isNull);
      expect(e.marginBasisPoints, isNull);
      expect(e.markupBasisPoints, isNull);
    });

    test('zero cost: markup undefined, margin 100%', () {
      final e = ProfitEstimate.of(
        sellingPriceCentavos: 500,
        exactCost: Rational.ofInt(0),
      );
      expect(e.profitCentavos, 500);
      expect(e.markupBasisPoints, isNull);
      expect(e.marginBasisPoints, 10000);
      expect(PriceSuggestion.fromMarkup(Rational.ofInt(0), 2000), 0);
    });

    test('zero selling price: margin undefined, below cost flagged', () {
      final e = ProfitEstimate.of(
        sellingPriceCentavos: 0,
        exactCost: Rational.ofInt(1900),
      );
      expect(e.marginBasisPoints, isNull);
      expect(e.profitCentavos, -1900);
      expect(e.belowCost, isTrue);
    });

    test('high margin: 99.99% allowed, 100% and above rejected', () {
      expect(PriceSuggestion.fromMargin(Rational.ofInt(100), 9999), 1000000);
      expect(
        () => PriceSuggestion.fromMargin(Rational.ofInt(100), 10000),
        _pricingError(PricingError.marginTooHigh),
      );
      expect(
        () => PriceSuggestion.fromMargin(Rational.ofInt(100), 15000),
        _pricingError(PricingError.marginTooHigh),
      );
    });
  });

  group('invalid inputs and overflow', () {
    test('rejects zero/negative quantities and negative money', () {
      expect(
        () => PortionCost.fromBulk(
          bulkCostCentavos: 100,
          bulkQuantity: 0,
          portionQuantity: 1,
        ),
        _pricingError(PricingError.zeroQuantity),
      );
      expect(
        () => PortionCost.fromBulk(
          bulkCostCentavos: -1,
          bulkQuantity: 5,
          portionQuantity: 1,
        ),
        _pricingError(PricingError.negativeAmount),
      );
      expect(
        () => PortionCost.unit(unitCostCentavos: 100, packagingCentavos: -1),
        _pricingError(PricingError.negativeAmount),
      );
      expect(
        () => PriceSuggestion.fromMarkup(Rational.ofInt(1), -1),
        _pricingError(PricingError.negativePercent),
      );
    });

    test('portion larger than the bulk purchase is rejected', () {
      expect(
        () => PortionCost.fromBulk(
          bulkCostCentavos: 100,
          bulkQuantity: 250,
          portionQuantity: 500,
        ),
        _pricingError(PricingError.portionExceedsBulk),
      );
    });

    test('results beyond the money limit are rejected, not wrapped', () {
      expect(
        () => PortionCost.unit(unitCostCentavos: maxCentavos + 1),
        _pricingError(PricingError.amountTooLarge),
      );
      expect(
        () => PriceSuggestion.fromMargin(Rational.ofInt(maxCentavos), 9999),
        _pricingError(PricingError.amountTooLarge),
      );
      expect(
        () => PriceSuggestion.fromMarkup(Rational.ofInt(maxCentavos), 100000),
        _pricingError(PricingError.amountTooLarge),
      );
    });
  });

  group('typed input parsing (no floating point)', () {
    test('pesos', () {
      expect(Centavos.tryParsePeso('23'), 2300);
      expect(Centavos.tryParsePeso('23.5'), 2350);
      expect(Centavos.tryParsePeso('₱1,234.56'), 123456);
      expect(Centavos.tryParsePeso('0.10'), 10);
      expect(Centavos.tryParsePeso('1.234'), isNull);
      expect(Centavos.tryParsePeso('-1'), isNull);
      expect(Centavos.tryParsePeso('abc'), isNull);
      expect(Centavos.toInputText(2350), '23.50');
    });

    test('percent', () {
      expect(parsePercentToBps('20'), 2000);
      expect(parsePercentToBps('17.39'), 1739);
      expect(parsePercentToBps('17.5%'), 1750);
      expect(parsePercentToBps('1.234'), isNull);
      expect(parsePercentToBps(''), isNull);
    });
  });
}
