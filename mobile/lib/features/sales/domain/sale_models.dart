import '../../catalog/domain/addons.dart';
import '../../catalog/domain/catalog_kinds.dart';
import '../../catalog/domain/deposits.dart';
import '../../catalog/domain/service_pricing.dart';
import '../../catalog/domain/units.dart';

/// Why a cart, checkout, refund or reversal was refused. Nothing is written
/// when any of these is thrown.
enum SaleError {
  emptyCart,
  tooManyLines,

  /// The item was deleted or is no longer in the catalog.
  unavailable,
  invalidQuantity,

  /// A quoted service needs its pages/minutes, or a manual amount.
  serviceInputRequired,
  manualOutOfRange,

  /// A required add-on is missing or an add-on quantity is out of bounds.
  addonInvalid,

  /// One sale would take the same stock twice (supply vs add-on overlap).
  duplicateConsumption,

  /// A supply link on a per-duration service: per minute or per session is
  /// not defined, so the sale is refused rather than guessed.
  ambiguousSupply,

  /// A tracked item has no stock pool, or its pool has no opening stock or
  /// is inactive: set it up in Imbentaryo first.
  stockSetupNeeded,
  insufficientStock,

  /// A bottle deposit item without a matching empty-bottle pool.
  depositSetupNeeded,

  /// More empties than the bottles being bought.
  excessEmpties,

  /// The total changed since the attendant saw it: show it again.
  quoteChanged,
  amountTooLarge,

  paymentInsufficient,
  gcashNotConfirmed,
  zeroTotalNotConfirmed,

  /// The same operation ID was used for different content.
  operationConflict,
  notFound,
  alreadyReversed,

  /// Stock moved after the sale (or refund): an exact undo is unsafe.
  reversalUnsafe,

  /// Undo the deposit refunds of this sale first.
  hasRefunds,
  nothingToRefund,
  refundExceedsRemaining,

  /// The seller must confirm the goods, bottles and money were returned.
  confirmationRequired,
  reasonRequired,
  textTooLong,

  // Day 4.1
  /// The sale was already returned (compensating return).
  alreadyReturned,

  /// Say for each stock item whether it goes back on the shelf.
  dispositionRequired,

  /// Supplies and consumables can never be put back in stock.
  cannotRestock,

  /// This sale's stock cannot be returned safely (explained to the seller).
  returnUnsupported,

  /// The store's opening deposits were already entered.
  openingExists,

  /// The change would make the bottles owed less than zero.
  liabilityNegative,
}

class SaleException implements Exception {
  const SaleException(this.code, {this.itemName});
  final SaleError code;

  /// The item or stock the problem is about, when there is one.
  final String? itemName;

  @override
  String toString() =>
      'SaleException(${code.name}${itemName == null ? '' : ', $itemName'})';
}

/// Limits that keep every amount far inside 64-bit integers.
abstract final class SaleLimits {
  static const maxLines = 100;
  static const maxQuantity = 9999;
  static const maxServiceQuantity = 100000;
  static const maxTotalCentavos = 1000000000; // ₱10,000,000
}

/// Payment method (one per sale in the MVP).
enum PaymentMethod {
  cash('cash'),

  /// A manual GCash transfer to the store's own account, confirmed by the
  /// attendant. The app never contacts GCash.
  gcash('gcash');

  const PaymentMethod(this.code);
  final String code;

  static PaymentMethod fromCode(String code) =>
      values.firstWhere((m) => m.code == code);
}

/// One line of the cart being rung up. Holds only what the attendant chose;
/// prices are always re-quoted from the catalog.
class CartLine {
  const CartLine({
    required this.id,
    required this.variantId,
    this.quantity = 1,
    this.serviceQuantity,
    this.manualCentavos,
    this.addons = const {},
    this.emptiesReturned = 0,
    this.seenAmountCentavos,
  });

  final String id;
  final String variantId;

  /// Selling units (1 for a quoted service).
  final int quantity;

  /// Pages/pieces (per-quantity) or minutes (per-duration) of a service.
  final int? serviceQuantity;

  /// Amount typed for a manually priced service.
  final int? manualCentavos;

  /// Chosen add-on quantities by add-on size.
  final Map<String, int> addons;

  /// Eligible empty bottles the customer handed over at this sale.
  final int emptiesReturned;

  /// The line total the attendant last saw (detects price changes).
  final int? seenAmountCentavos;

  /// Lines merge only when everything but the quantity is the same.
  bool sameConfiguration(CartLine o) =>
      o.variantId == variantId &&
      o.serviceQuantity == serviceQuantity &&
      o.manualCentavos == manualCentavos &&
      o.emptiesReturned == emptiesReturned &&
      _sameAddons(o.addons, addons);

  static bool _sameAddons(Map<String, int> a, Map<String, int> b) {
    final ka = {
      for (final e in a.entries)
        if (e.value != 0) e.key: e.value,
    };
    final kb = {
      for (final e in b.entries)
        if (e.value != 0) e.key: e.value,
    };
    if (ka.length != kb.length) return false;
    for (final e in ka.entries) {
      if (kb[e.key] != e.value) return false;
    }
    return true;
  }

  CartLine copyWith({
    int? quantity,
    int? Function()? serviceQuantity,
    int? Function()? manualCentavos,
    Map<String, int>? addons,
    int? emptiesReturned,
    int? Function()? seenAmountCentavos,
  }) => CartLine(
    id: id,
    variantId: variantId,
    quantity: quantity ?? this.quantity,
    serviceQuantity: serviceQuantity == null
        ? this.serviceQuantity
        : serviceQuantity(),
    manualCentavos: manualCentavos == null
        ? this.manualCentavos
        : manualCentavos(),
    addons: addons ?? this.addons,
    emptiesReturned: emptiesReturned ?? this.emptiesReturned,
    seenAmountCentavos: seenAmountCentavos == null
        ? this.seenAmountCentavos
        : seenAmountCentavos(),
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'v': variantId,
    'q': quantity,
    if (serviceQuantity != null) 'sq': serviceQuantity,
    if (manualCentavos != null) 'm': manualCentavos,
    if (addons.isNotEmpty) 'a': addons,
    if (emptiesReturned != 0) 'e': emptiesReturned,
    if (seenAmountCentavos != null) 'seen': seenAmountCentavos,
  };

  /// The part that defines what is sold (for the checkout hash): no line
  /// ID, no display state; add-ons sorted, zeros dropped.
  Map<String, Object?> toCommandJson() => {
    'v': variantId,
    'q': quantity,
    'sq': serviceQuantity,
    'm': manualCentavos,
    'a': [
      for (final k in (addons.keys.toList()..sort()))
        if (addons[k] != 0) [k, addons[k]],
    ],
    'e': emptiesReturned,
  };

  static CartLine fromJson(Map<String, Object?> j) => CartLine(
    id: j['id']! as String,
    variantId: j['v']! as String,
    quantity: j['q']! as int,
    serviceQuantity: j['sq'] as int?,
    manualCentavos: j['m'] as int?,
    addons: {
      for (final e in ((j['a'] as Map?) ?? const {}).entries)
        e.key as String: e.value as int,
    },
    emptiesReturned: (j['e'] as int?) ?? 0,
    seenAmountCentavos: j['seen'] as int?,
  );
}

/// A stock pool as the quote sees it.
class PoolInfo {
  const PoolInfo({
    required this.itemId,
    required this.name,
    required this.initialized,
    required this.active,
    required this.onHand,
    this.isContainer = false,
  });

  final String itemId;
  final String name;
  final bool initialized;
  final bool active;

  /// Base units on hand.
  final int onHand;
  final bool isContainer;

  bool get usable => initialized && active;
}

/// [itemId] takes [perUnit] base units per unit sold.
class PoolUse {
  const PoolUse(this.itemId, this.perUnit);
  final String itemId;
  final int perUnit;
}

/// An add-on option of a sellable, with its target (not expanded further).
class AddonOption {
  const AddonOption({required this.rule, required this.target});
  final AddonRule rule;

  /// NULL when the add-on's item was deleted.
  final SellableInfo? target;
}

/// Everything the quote needs about one sellable size, read from the
/// catalog and inventory in one go.
class SellableInfo {
  const SellableInfo({
    required this.variantId,
    required this.productId,
    required this.productName,
    required this.variantLabel,
    required this.sku,
    required this.kind,
    required this.stockPolicy,
    required this.priceCentavos,
    this.barcode,
    this.chargeClass,
    this.pricing,
    this.pricingUnit,
    this.pool,
    this.supplies = const [],
    this.deposit,
    this.container,
    this.addons = const [],
  });

  final String variantId;
  final String productId;
  final String productName;
  final String variantLabel;
  final String sku;
  final String? barcode;
  final SellableKind kind;
  final StockPolicy stockPolicy;
  final ChargeClass? chargeClass;

  /// Selling price, or the service rate per pricing unit.
  final int priceCentavos;
  final ServicePricingConfig? pricing;
  final UnitDef? pricingUnit;

  /// The size's own stock (tracked merchandise only).
  final PoolUse? pool;
  final List<PoolUse> supplies;
  final DepositRule? deposit;

  /// Empty-bottle pool and containers per unit.
  final PoolUse? container;
  final List<AddonOption> addons;

  String get displayName => '$productName · $variantLabel';

  static const _trackedPolicies = {
    StockPolicy.tracked,
    StockPolicy.bulkShared,
    StockPolicy.prepared,
  };

  /// Merchandise whose stock is counted: selling needs a usable pool.
  bool get stockTracked =>
      kind == SellableKind.merchandise &&
      _trackedPolicies.contains(stockPolicy);

  ServicePricingMode get mode => pricing?.mode ?? ServicePricingMode.fixed;

  /// Priced per page/minute or by a typed amount: always one line of 1.
  bool get quoted => mode != ServicePricingMode.fixed;

  bool get hasDeposit => deposit != null && deposit!.active;

  /// Scanning cannot add it with one tap: the attendant must choose.
  bool get needsChoices =>
      quoted ||
      hasDeposit ||
      addons.any(
        (a) =>
            a.target != null &&
            (a.rule.maxQuantity != a.rule.minQuantity ||
                a.rule.defaultQuantity != a.rule.minQuantity),
      );

  /// The default add-on choices for a new cart line.
  Map<String, int> get defaultAddons => {
    for (final a in addons)
      if (a.target != null && a.rule.defaultQuantity > 0)
        a.rule.addonVariantId: a.rule.defaultQuantity,
  };
}

/// Catalog and stock read for one quote: sellables by size and pools by ID.
class CatalogSnapshot {
  const CatalogSnapshot({required this.sellables, required this.pools});
  final Map<String, SellableInfo> sellables;
  final Map<String, PoolInfo> pools;
}
