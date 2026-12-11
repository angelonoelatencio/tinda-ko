import 'package:flutter_test/flutter_test.dart';
import 'package:tindako/features/catalog/domain/catalog_kinds.dart';
import 'package:tindako/features/financial/domain/fees.dart';

// Illustrative fixtures only — NOT official GCash rates.
const tiers = [
  FeeTier(
    lowerCentavos: 100,
    upperCentavos: 50000,
    mode: FeeMode.fixed,
    fixedCentavos: 1000,
  ),
  FeeTier(
    lowerCentavos: 50001,
    upperCentavos: 100000,
    mode: FeeMode.fixed,
    fixedCentavos: 2000,
  ),
  FeeTier(
    lowerCentavos: 100001,
    mode: FeeMode.percent,
    percentBps: 200,
    minFeeCentavos: 2500,
    maxFeeCentavos: 10000,
  ),
];

void main() {
  group('fee tiers', () {
    test('inclusive boundaries pick the right tier', () {
      expect(FeeSchedule.feeFor(100, tiers), 1000);
      expect(FeeSchedule.feeFor(50000, tiers), 1000);
      expect(FeeSchedule.feeFor(50001, tiers), 2000);
      expect(FeeSchedule.feeFor(100000, tiers), 2000);
    });

    test('percent rounds half up, then min/max apply', () {
      expect(FeeSchedule.feeFor(100001, tiers), 2500, reason: 'min');
      expect(FeeSchedule.feeFor(200025, tiers), 4001, reason: '4000.5 → 4001');
      expect(FeeSchedule.feeFor(900000, tiers), 10000, reason: 'max');
    });

    test('outside every tier is unavailable; principal must be positive', () {
      expect(
        () => FeeSchedule.feeFor(99, tiers),
        throwsA(
          isA<FeeException>().having(
            (e) => e.code,
            'code',
            FeeError.unavailable,
          ),
        ),
      );
      expect(() => FeeSchedule.feeFor(0, tiers), throwsA(isA<FeeException>()));
    });

    test('overlaps, gaps, open tier not last and bad values are rejected', () {
      FeeError err(List<FeeTier> t) {
        try {
          FeeSchedule.validate(t);
        } on FeeException catch (e) {
          return e.code;
        }
        fail('accepted');
      }

      expect(err(const []), FeeError.noTiers);
      expect(
        err(const [
          FeeTier(
            lowerCentavos: 100,
            upperCentavos: 500,
            mode: FeeMode.fixed,
            fixedCentavos: 1,
          ),
          FeeTier(
            lowerCentavos: 500,
            upperCentavos: 900,
            mode: FeeMode.fixed,
            fixedCentavos: 1,
          ),
        ]),
        FeeError.overlap,
      );
      expect(
        err(const [
          FeeTier(
            lowerCentavos: 100,
            upperCentavos: 500,
            mode: FeeMode.fixed,
            fixedCentavos: 1,
          ),
          FeeTier(
            lowerCentavos: 600,
            upperCentavos: 900,
            mode: FeeMode.fixed,
            fixedCentavos: 1,
          ),
        ]),
        FeeError.gap,
      );
      expect(
        err(const [
          FeeTier(lowerCentavos: 100, mode: FeeMode.fixed, fixedCentavos: 1),
          FeeTier(
            lowerCentavos: 600,
            upperCentavos: 900,
            mode: FeeMode.fixed,
            fixedCentavos: 1,
          ),
        ]),
        FeeError.openTierNotLast,
      );
      expect(
        err(const [FeeTier(lowerCentavos: 100, mode: FeeMode.percent)]),
        FeeError.invalidFee,
      );
      expect(
        err(const [
          FeeTier(lowerCentavos: 100, mode: FeeMode.percent, percentBps: 10001),
        ]),
        FeeError.invalidFee,
      );
      expect(
        err(const [
          FeeTier(
            lowerCentavos: 100,
            mode: FeeMode.fixed,
            fixedCentavos: 1,
            minFeeCentavos: 5,
            maxFeeCentavos: 1,
          ),
        ]),
        FeeError.invalidMinMax,
      );
      expect(
        err(const [
          FeeTier(lowerCentavos: 0, mode: FeeMode.fixed, fixedCentavos: 1),
        ]),
        FeeError.invalidBounds,
      );
    });
  });

  group('cash-in / cash-out preview (plan table)', () {
    test('cash-in ₱500, fee ₱10: cash +510, wallet −500, revenue 10', () {
      final p = FinancialPreview.compute(
        direction: FinancialDirection.cashIn,
        collection: FeeCollection.added,
        principalCentavos: 50000,
        feeCentavos: 1000,
      );
      expect(p.cashDeltaCentavos, 51000);
      expect(p.walletDeltaCentavos, -50000);
      expect(p.feeRevenueCentavos, 1000);
    });

    test('cash-out, fee deducted: cash −490, wallet +500, revenue 10', () {
      final p = FinancialPreview.compute(
        direction: FinancialDirection.cashOut,
        collection: FeeCollection.deducted,
        principalCentavos: 50000,
        feeCentavos: 1000,
      );
      expect(p.cashPaidOutCentavos, 49000);
      expect(p.cashDeltaCentavos, -49000);
      expect(p.walletDeltaCentavos, 50000);
      expect(p.feeRevenueCentavos, 1000);
    });

    test('cash-out, fee separate: pay 500, receive 10, net −490', () {
      final p = FinancialPreview.compute(
        direction: FinancialDirection.cashOut,
        collection: FeeCollection.separate,
        principalCentavos: 50000,
        feeCentavos: 1000,
      );
      expect(p.cashPaidOutCentavos, 50000);
      expect(p.cashReceivedCentavos, 1000);
      expect(p.cashDeltaCentavos, -49000);
    });

    test('principal is never revenue', () {
      final p = FinancialPreview.compute(
        direction: FinancialDirection.cashIn,
        collection: FeeCollection.added,
        principalCentavos: 50000,
        feeCentavos: 1000,
      );
      final revenue = p.postings.entries
          .where((e) => e.key.isRevenue)
          .fold(0, (s, e) => s + e.value);
      expect(revenue, 1000);
      expect(AccountingCategory.financialPrincipal.isRevenue, isFalse);
    });

    test('deducted fee above principal and wrong collection are rejected', () {
      expect(
        () => FinancialPreview.compute(
          direction: FinancialDirection.cashOut,
          collection: FeeCollection.deducted,
          principalCentavos: 500,
          feeCentavos: 1000,
        ),
        throwsA(
          isA<FeeException>().having(
            (e) => e.code,
            'code',
            FeeError.feeExceedsPrincipal,
          ),
        ),
      );
      expect(
        () => FinancialPreview.compute(
          direction: FinancialDirection.cashIn,
          collection: FeeCollection.deducted,
          principalCentavos: 500,
          feeCentavos: 10,
        ),
        throwsA(
          isA<FeeException>().having(
            (e) => e.code,
            'code',
            FeeError.invalidCollection,
          ),
        ),
      );
    });
  });
}
