/// What a catalog item is (schema v3 `products.kind`).
///
/// Financial services (GCash cash-in/out) are deliberately NOT a kind: they
/// move principal, not goods, and have their own configuration.
enum SellableKind {
  /// Goods: canned goods, ice tubig, yelo, tinging plato.
  merchandise('merchandise'),

  /// Work done for the customer: printing, photocopy, charging, paluto.
  service('service'),

  /// A non-refundable fee line, e.g. a new plastic bottle.
  charge('charge');

  const SellableKind(this.code);
  final String code;

  static SellableKind fromCode(String code) =>
      values.firstWhere((k) => k.code == code, orElse: () => merchandise);
}

/// How stock will be handled once inventory exists (Day 3). Metadata only
/// on Day 2: nothing is counted or deducted.
enum StockPolicy {
  /// Counted per piece/pack.
  tracked('tracked'),

  /// Sizes share one bulk pool (oil sold by 250 mL from a 5 L container).
  bulkShared('bulk_shared'),

  /// Made or repacked in the store (ice tubig, yelo, repacked sugar).
  prepared('prepared'),

  /// Not counted (most services and fees).
  untracked('untracked'),

  /// A service that may later consume supplies (paper, ink).
  optionalSupplies('optional_supplies');

  const StockPolicy(this.code);
  final String code;

  static StockPolicy fromCode(String code) =>
      values.firstWhere((k) => k.code == code, orElse: () => tracked);

  /// Sensible default for a new item of [kind].
  static StockPolicy defaultFor(SellableKind kind) => switch (kind) {
    SellableKind.merchandise => tracked,
    SellableKind.service || SellableKind.charge => untracked,
  };
}

/// Classification of a `charge` item.
enum ChargeClass {
  /// Non-refundable container/packaging fee (customer revenue). Not the
  /// same as the packaging *cost* in a variant's cost basis.
  packaging('packaging'),
  other('other');

  const ChargeClass(this.code);
  final String code;

  static ChargeClass? fromCode(String? code) =>
      code == null ? null : values.firstWhere((c) => c.code == code);
}

/// Accounting categories future transactions (Day 4–7) will post to.
/// Defined now so previews label every amount correctly; nothing is posted
/// on Day 2.
enum AccountingCategory {
  merchandiseRevenue,
  serviceRevenue,

  /// Non-refundable charges such as a new bottle.
  chargeRevenue,

  /// Refundable bottle deposits: owed back to the customer, not income.
  depositLiability,

  /// Money moved for a customer (GCash principal): never revenue.
  financialPrincipal,

  /// Fee the store earns on a financial service.
  financialFeeRevenue,
  cashAsset,
  walletAsset,

  /// Fee the store pays a provider: an expense, not principal.
  providerFeeExpense;

  /// Only these count as sales/income in reports.
  bool get isRevenue => switch (this) {
    merchandiseRevenue ||
    serviceRevenue ||
    chargeRevenue ||
    financialFeeRevenue => true,
    _ => false,
  };

  static AccountingCategory revenueFor(SellableKind kind) => switch (kind) {
    SellableKind.merchandise => merchandiseRevenue,
    SellableKind.service => serviceRevenue,
    SellableKind.charge => chargeRevenue,
  };
}
