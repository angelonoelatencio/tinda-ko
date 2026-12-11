import '../../catalog/domain/catalog_kinds.dart';
import '../../products/domain/pricing.dart' show maxCentavos;

/// Cash-in (customer gives cash, store sends e-wallet money) or cash-out.
enum FinancialDirection {
  cashIn('cash_in'),
  cashOut('cash_out');

  const FinancialDirection(this.code);
  final String code;

  static FinancialDirection fromCode(String code) =>
      values.firstWhere((d) => d.code == code);
}

/// How the store's fee is collected.
enum FeeCollection {
  /// Cash-in: customer hands over principal + fee.
  added('added'),

  /// Cash-out: fee is taken from the cash paid out.
  deducted('deducted'),

  /// Cash-out: full principal paid out; fee paid separately in cash.
  separate('separate');

  const FeeCollection(this.code);
  final String code;

  static FeeCollection fromCode(String code) =>
      values.firstWhere((c) => c.code == code);

  static List<FeeCollection> allowedFor(FinancialDirection d) => switch (d) {
    FinancialDirection.cashIn => const [added],
    FinancialDirection.cashOut => const [deducted, separate],
  };
}

enum FeeMode {
  fixed('fixed'),
  percent('percent');

  const FeeMode(this.code);
  final String code;

  static FeeMode fromCode(String code) =>
      values.firstWhere((m) => m.code == code);
}

enum FeeError {
  blankProvider,
  invalidCollection,
  noTiers,
  invalidBounds,
  overlap,
  gap,
  openTierNotLast,
  invalidFee,
  invalidMinMax,
  invalidPrincipal,
  unavailable,
  feeExceedsPrincipal,
  notFound,
  staleVersion,
}

class FeeException implements Exception {
  const FeeException(this.code);
  final FeeError code;

  @override
  String toString() => 'FeeException(${code.name})';
}

/// One inclusive principal bracket. [upperCentavos] NULL = no upper limit.
class FeeTier {
  const FeeTier({
    required this.lowerCentavos,
    required this.mode,
    this.upperCentavos,
    this.fixedCentavos,
    this.percentBps,
    this.minFeeCentavos,
    this.maxFeeCentavos,
    this.id = '',
  });

  final String id;
  final int lowerCentavos;
  final int? upperCentavos;
  final FeeMode mode;
  final int? fixedCentavos;
  final int? percentBps;
  final int? minFeeCentavos;
  final int? maxFeeCentavos;

  bool contains(int principal) =>
      principal >= lowerCentavos &&
      (upperCentavos == null || principal <= upperCentavos!);
}

abstract final class FeeSchedule {
  /// Rejects empty schedules, bad bounds, overlaps, gaps and an open tier
  /// that is not last. Returns the tiers sorted by lower bound.
  static List<FeeTier> validate(List<FeeTier> tiers) {
    if (tiers.isEmpty) throw const FeeException(FeeError.noTiers);
    final sorted = [...tiers]
      ..sort((a, b) => a.lowerCentavos.compareTo(b.lowerCentavos));
    for (final (i, t) in sorted.indexed) {
      if (t.lowerCentavos <= 0 ||
          t.lowerCentavos > maxCentavos ||
          (t.upperCentavos != null &&
              (t.upperCentavos! < t.lowerCentavos ||
                  t.upperCentavos! > maxCentavos))) {
        throw const FeeException(FeeError.invalidBounds);
      }
      switch (t.mode) {
        case FeeMode.fixed:
          final f = t.fixedCentavos;
          if (f == null || f < 0 || f > maxCentavos) {
            throw const FeeException(FeeError.invalidFee);
          }
        case FeeMode.percent:
          final p = t.percentBps;
          if (p == null || p < 0 || p > 10000) {
            throw const FeeException(FeeError.invalidFee);
          }
      }
      final lo = t.minFeeCentavos;
      final hi = t.maxFeeCentavos;
      if ((lo != null && lo < 0) ||
          (hi != null && hi < 0) ||
          (lo != null && hi != null && lo > hi)) {
        throw const FeeException(FeeError.invalidMinMax);
      }
      if (i == 0) continue;
      final prev = sorted[i - 1];
      if (prev.upperCentavos == null) {
        throw const FeeException(FeeError.openTierNotLast);
      }
      if (t.lowerCentavos <= prev.upperCentavos!) {
        throw const FeeException(FeeError.overlap);
      }
      if (t.lowerCentavos != prev.upperCentavos! + 1) {
        throw const FeeException(FeeError.gap);
      }
    }
    return sorted;
  }

  /// Fee for [principalCentavos]. Percent fees round half up to the
  /// centavo, then min/max apply. Outside every tier → unavailable.
  static int feeFor(int principalCentavos, List<FeeTier> tiers) {
    if (principalCentavos <= 0 || principalCentavos > maxCentavos) {
      throw const FeeException(FeeError.invalidPrincipal);
    }
    final tier = validate(tiers).where((t) => t.contains(principalCentavos));
    if (tier.isEmpty) throw const FeeException(FeeError.unavailable);
    final t = tier.single;
    var fee = switch (t.mode) {
      FeeMode.fixed => t.fixedCentavos!,
      // principal × bps / 10000, half up (all values non-negative).
      FeeMode.percent =>
        ((BigInt.from(principalCentavos) * BigInt.from(t.percentBps!) +
                    BigInt.from(5000)) ~/
                BigInt.from(10000))
            .toInt(),
    };
    if (t.minFeeCentavos != null && fee < t.minFeeCentavos!) {
      fee = t.minFeeCentavos!;
    }
    if (t.maxFeeCentavos != null && fee > t.maxFeeCentavos!) {
      fee = t.maxFeeCentavos!;
    }
    return fee;
  }
}

/// What a cash-in/out would do to the drawer and the wallet. A preview
/// only: it is not proof of payment and records nothing.
class FinancialPreview {
  const FinancialPreview._({
    required this.direction,
    required this.collection,
    required this.principalCentavos,
    required this.feeCentavos,
    required this.cashReceivedCentavos,
    required this.cashPaidOutCentavos,
    required this.walletDeltaCentavos,
  });

  final FinancialDirection direction;
  final FeeCollection collection;
  final int principalCentavos;
  final int feeCentavos;

  /// Cash the customer hands over (principal + fee, or the separate fee).
  final int cashReceivedCentavos;

  /// Cash the store hands to the customer.
  final int cashPaidOutCentavos;
  final int walletDeltaCentavos;

  int get cashDeltaCentavos => cashReceivedCentavos - cashPaidOutCentavos;

  /// The store's income: the fee only, never the principal.
  int get feeRevenueCentavos => feeCentavos;

  /// Future postings, by category (positive = increase).
  Map<AccountingCategory, int> get postings => {
    AccountingCategory.cashAsset: cashDeltaCentavos,
    AccountingCategory.walletAsset: walletDeltaCentavos,
    AccountingCategory.financialPrincipal: principalCentavos,
    AccountingCategory.financialFeeRevenue: feeCentavos,
  };

  factory FinancialPreview.compute({
    required FinancialDirection direction,
    required FeeCollection collection,
    required int principalCentavos,
    required int feeCentavos,
  }) {
    if (principalCentavos <= 0 || principalCentavos > maxCentavos) {
      throw const FeeException(FeeError.invalidPrincipal);
    }
    if (feeCentavos < 0 || feeCentavos > maxCentavos) {
      throw const FeeException(FeeError.invalidFee);
    }
    if (!FeeCollection.allowedFor(direction).contains(collection)) {
      throw const FeeException(FeeError.invalidCollection);
    }
    switch (direction) {
      case FinancialDirection.cashIn:
        return FinancialPreview._(
          direction: direction,
          collection: collection,
          principalCentavos: principalCentavos,
          feeCentavos: feeCentavos,
          cashReceivedCentavos: principalCentavos + feeCentavos,
          cashPaidOutCentavos: 0,
          walletDeltaCentavos: -principalCentavos,
        );
      case FinancialDirection.cashOut:
        final deducted = collection == FeeCollection.deducted;
        if (deducted && feeCentavos > principalCentavos) {
          throw const FeeException(FeeError.feeExceedsPrincipal);
        }
        return FinancialPreview._(
          direction: direction,
          collection: collection,
          principalCentavos: principalCentavos,
          feeCentavos: feeCentavos,
          cashReceivedCentavos: deducted ? 0 : feeCentavos,
          cashPaidOutCentavos: deducted
              ? principalCentavos - feeCentavos
              : principalCentavos,
          walletDeltaCentavos: principalCentavos,
        );
    }
  }
}
