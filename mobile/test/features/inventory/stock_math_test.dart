import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tindako/features/inventory/domain/stock_math.dart';

Matcher throwsStock(StockError e) =>
    throwsA(isA<StockException>().having((x) => x.code, 'code', e));

void main() {
  group('weighted average', () {
    test(
      'plan example: 10 @ ₱200 + 10 @ ₱240, issue 3 → ₱66, 17 left ₱374',
      () {
        var s = StockState.empty.apply(receiveDelta(10, costCentavos: 20000));
        s = s.apply(receiveDelta(10, costCentavos: 24000));
        expect(s, const StockState(quantity: 20, value: 44000));
        expect(s.averageCostOf(1), 2200);
        final issue = issueDelta(s, 3);
        expect(issue.value, -6600);
        s = s.apply(issue);
        expect(s, const StockState(quantity: 17, value: 37400));
      },
    );

    test('fractional averages: ₱10 for 3, issued one by one, conserves', () {
      var s = StockState.empty.apply(receiveDelta(3, costCentavos: 1000));
      final out = <int>[];
      while (s.quantity > 0) {
        final d = issueDelta(s, 1);
        out.add(-d.value);
        s = s.apply(d);
      }
      expect(out, [333, 334, 333]);
      expect(out.reduce((a, b) => a + b), 1000);
      expect(s, StockState.empty);
    });

    test('final depletion takes all remaining value', () {
      var s = StockState.empty.apply(receiveDelta(7, costCentavos: 1001));
      s = s.apply(issueDelta(s, 4));
      final last = issueDelta(s, 3);
      expect(-last.value, s.value);
      expect(s.apply(last), StockState.empty);
    });

    test('repeated small issues never drift (random walk)', () {
      final rnd = Random(7);
      var s = StockState.empty;
      var issuedValue = 0;
      var received = 0;
      for (var i = 0; i < 500; i++) {
        if (s.quantity == 0 || rnd.nextBool()) {
          final c = rnd.nextInt(5000);
          s = s.apply(receiveDelta(1 + rnd.nextInt(50), costCentavos: c));
          received += c;
        } else {
          final d = issueDelta(s, 1 + rnd.nextInt(s.quantity));
          issuedValue -= d.value;
          s = s.apply(d);
        }
        expect(s.isValid, isTrue);
      }
      expect(issuedValue + s.value, received);
    });

    test('zero-cost stock is valued at zero, explicitly', () {
      final s = StockState.empty.apply(receiveDelta(5, costCentavos: 0));
      expect(s.valueIncomplete, isFalse);
      expect(s.averageCostOf(1), 0);
    });

    test('large values stay exact; overflow is refused', () {
      final s = StockState.empty.apply(
        receiveDelta(1000000000, costCentavos: 999999999999),
      );
      expect(issueDelta(s, 1).value, -1000);
      expect(
        () => receiveDelta(maxInventoryAmount + 1, costCentavos: 0),
        throwsStock(StockError.tooLarge),
      );
      expect(
        () => s.apply(receiveDelta(maxInventoryAmount, costCentavos: 0)),
        throwsStock(StockError.tooLarge),
      );
    });

    test('reversal of a receipt restores the exact previous state', () {
      final before = StockState.empty.apply(
        receiveDelta(9, costCentavos: 1000),
      );
      final r = receiveDelta(4, costCentavos: 777);
      expect(before.apply(r).apply(-r), before);
    });

    test('invalid inputs', () {
      expect(
        () => receiveDelta(0, costCentavos: 1),
        throwsStock(StockError.zeroQuantity),
      );
      expect(
        () => receiveDelta(-1, costCentavos: 1),
        throwsStock(StockError.negativeQuantity),
      );
      expect(
        () => receiveDelta(1, costCentavos: -1),
        throwsStock(StockError.negativeCost),
      );
      expect(
        () => issueDelta(const StockState(quantity: 2, value: 10), 3),
        throwsStock(StockError.insufficientStock),
      );
    });
  });

  group('unknown cost', () {
    test('is tracked, never valued as zero, and issued proportionally', () {
      var s = StockState.empty.apply(receiveDelta(10, costCentavos: 1000));
      s = s.apply(receiveDelta(5, costCentavos: null));
      expect(s, const StockState(quantity: 15, unknown: 5, value: 1000));
      expect(s.valueIncomplete, isTrue);
      expect(s.averageCostOf(1), 100, reason: 'average of known part only');
      final d = issueDelta(s, 3);
      expect(d, const StockDelta(quantity: -3, unknown: -1, value: -200));
      s = s.apply(d);
      expect(s, const StockState(quantity: 12, unknown: 4, value: 800));
    });

    test('all-unknown stock issues without value', () {
      final s = StockState.empty.apply(receiveDelta(6, costCentavos: null));
      expect(
        issueDelta(s, 2),
        const StockDelta(quantity: -2, unknown: -2, value: 0),
      );
      expect(s.averageCostOf(1), isNull);
    });
  });

  group('allocation', () {
    test('largest remainder sums exactly and is deterministic', () {
      expect(allocateLargestRemainder(100, [1, 1, 1]), [34, 33, 33]);
      expect(allocateLargestRemainder(10, [3, 0, 7]), [3, 0, 7]);
      expect(allocateLargestRemainder(0, [0, 0]), [0, 0]);
      final r = allocateLargestRemainder(999999, [7, 13, 29, 51]);
      expect(r.reduce((a, b) => a + b), 999999);
    });

    test('unit conversion is exact and bounded', () {
      expect(toBaseUnits(5, 1000), 5000);
      expect(
        () => toBaseUnits(1 << 30, 1 << 30),
        throwsStock(StockError.tooLarge),
      );
      expect(availableUnits(5000, 250), 20);
      expect(availableUnits(4999, 250), 19);
      expect(availableUnits(0, 250), 0);
    });
  });

  group('repack', () {
    test('plan example: 5 L ₱350 → 20 × 250 mL with 20 bottles ₱2 = ₱390', () {
      final oil = StockState.empty.apply(
        receiveDelta(5000, costCentavos: 35000),
      );
      final bottles = StockState.empty.apply(
        receiveDelta(20, costCentavos: 4000),
      );
      final plan = planRepack(
        source: oil,
        sourceQuantity: 5000,
        waste: 0,
        outputs: const [RepackOutput(quantity: 20, sourcePerUnit: 250)],
        inputs: [(bottles, 20)],
      );
      expect(
        plan.source,
        const StockDelta(quantity: -5000, unknown: 0, value: -35000),
      );
      expect(plan.inputs.single.value, -4000);
      expect(
        plan.outputs.single,
        const StockDelta(quantity: 20, unknown: 0, value: 39000),
      );
      expect(plan.wasteValue, 0);
      // Per bottle: ₱17.50 oil + ₱2 bottle = ₱19.50.
      expect(mulDivRound(plan.outputs.single.value, 1, 20), 1950);
    });

    test('waste removes its share; two output sizes conserve value', () {
      final oil = StockState.empty.apply(
        receiveDelta(5000, costCentavos: 35000),
      );
      final plan = planRepack(
        source: oil,
        sourceQuantity: 5000,
        waste: 100,
        outputs: const [
          RepackOutput(quantity: 10, sourcePerUnit: 250),
          RepackOutput(quantity: 4, sourcePerUnit: 600),
        ],
      );
      expect(plan.wasteValue, 700);
      final outValue = plan.outputs.fold<int>(0, (s, d) => s + d.value);
      expect(outValue + plan.wasteValue, 35000);
    });

    test('unexplained loss or overproduction is refused', () {
      final oil = StockState.empty.apply(
        receiveDelta(5000, costCentavos: 35000),
      );
      for (final waste in [0, 250]) {
        expect(
          () => planRepack(
            source: oil,
            sourceQuantity: 5000,
            waste: waste,
            outputs: const [RepackOutput(quantity: 19, sourcePerUnit: 250)],
          ),
          waste == 0 ? throwsStock(StockError.notConserved) : returnsNormally,
        );
      }
      expect(
        () => planRepack(
          source: oil,
          sourceQuantity: 6000,
          waste: 0,
          outputs: const [RepackOutput(quantity: 24, sourcePerUnit: 250)],
        ),
        throwsStock(StockError.insufficientStock),
      );
    });

    test('unknown cost: all-unknown passes through; mixed is refused', () {
      final unknownOil = StockState.empty.apply(
        receiveDelta(1000, costCentavos: null),
      );
      final plan = planRepack(
        source: unknownOil,
        sourceQuantity: 1000,
        waste: 0,
        outputs: const [RepackOutput(quantity: 4, sourcePerUnit: 250)],
      );
      expect(
        plan.outputs.single,
        const StockDelta(quantity: 4, unknown: 4, value: 0),
      );
      final bottles = StockState.empty.apply(
        receiveDelta(4, costCentavos: 800),
      );
      expect(
        () => planRepack(
          source: unknownOil,
          sourceQuantity: 1000,
          waste: 0,
          outputs: const [RepackOutput(quantity: 4, sourcePerUnit: 250)],
          inputs: [(bottles, 4)],
        ),
        throwsStock(StockError.mixedCost),
      );
    });
  });

  test('stock status boundaries', () {
    StockStatus st(bool i, int q, int t) =>
        stockStatusOf(initialized: i, quantity: q, threshold: t);
    expect(st(false, 0, 5), StockStatus.uninitialized);
    expect(st(true, 0, 5), StockStatus.out);
    expect(st(true, 0, 0), StockStatus.out, reason: 'threshold 0 keeps out');
    expect(st(true, 5, 5), StockStatus.low);
    expect(st(true, 6, 5), StockStatus.inStock);
    expect(st(true, 1, 0), StockStatus.inStock, reason: 'low alert off');
  });
}
