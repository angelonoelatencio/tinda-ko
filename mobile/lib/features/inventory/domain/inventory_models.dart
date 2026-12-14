import 'stock_math.dart';

/// What a stock pool holds.
enum InventoryItemKind {
  /// A product's stock as bought (piece, gram or mL of it).
  product('product'),

  /// Repacked or portioned stock of a product (e.g. 250 mL bottles of oil).
  finished('finished'),

  /// A supply used by services or items (paper, plates, cups).
  supply('supply'),

  /// Empty returnable containers (e.g. 8 oz bottles).
  container('container');

  const InventoryItemKind(this.code);
  final String code;

  bool get hasProduct => this == product || this == finished;

  static InventoryItemKind fromCode(String code) =>
      values.firstWhere((k) => k.code == code);
}

/// The base dimension of a pool; quantities are integer base units of it.
enum StockDimension {
  count('count', 'piece'),
  mass('mass', 'gram'),
  volume('volume', 'milliliter');

  const StockDimension(this.code, this.baseUnitCode);
  final String code;

  /// `products.base_unit` with the same dimension.
  final String baseUnitCode;

  static StockDimension fromCode(String code) =>
      values.firstWhere((d) => d.code == code);

  static StockDimension fromBaseUnit(String baseUnit) =>
      values.firstWhere((d) => d.baseUnitCode == baseUnit);
}

enum InventoryDocType {
  opening('opening'),
  receipt('receipt'),
  adjustment('adjustment'),
  count('count'),
  repack('repack'),
  containerExchange('container_exchange'),
  costCorrection('cost_correction'),
  reversal('reversal'),

  /// Stock taken by a sale and empties received at it (v6).
  sale('sale'),

  /// Empties received for a bottle-deposit refund (v6).
  depositRefund('deposit_refund'),

  /// Stock back from a compensating sale return (v7, Day 4.1).
  saleReturn('sale_return');

  /// Posted by the sales ledger; never undone from Inventory.
  bool get salesOwned =>
      this == sale || this == depositRefund || this == saleReturn;

  const InventoryDocType(this.code);
  final String code;

  static InventoryDocType fromCode(String code) =>
      values.firstWhere((d) => d.code == code);
}

/// Why stock was adjusted. [found] adds; the others marked negative remove;
/// [count] and [other] may go either way ([other] needs a note).
enum AdjustmentReason {
  count('count'),
  damage('damage', removes: true),
  expiry('expiry', removes: true),
  loss('loss', removes: true),
  supplierReturn('supplier_return', removes: true),
  found('found', adds: true),
  other('other');

  const AdjustmentReason(this.code, {this.removes = false, this.adds = false});
  final String code;
  final bool removes;
  final bool adds;

  static AdjustmentReason fromCode(String code) =>
      values.firstWhere((r) => r.code == code);
}

/// A cost the user entered for added stock: a known total in centavos
/// (0 only when genuinely free) or an explicit "I don't know".
class EnteredCost {
  const EnteredCost.known(int this.centavos);
  const EnteredCost.unknown() : centavos = null;

  final int? centavos;
  bool get isKnown => centavos != null;

  Object? toJson() => centavos;
}

enum InventoryError {
  notFound,
  staleVersion,

  /// Services, charges and untracked products have no stock.
  notTracked,
  alreadyMapped,
  dimensionMismatch,
  alreadyInitialized,
  notInitialized,
  insufficientStock,
  invalidQuantity,
  invalidCost,
  tooLarge,
  mixedCost,
  notConserved,

  /// Same operation ID was posted before with different content.
  operationConflict,
  alreadyReversed,

  /// Later movements on the same stock make an exact undo unsafe; use an
  /// adjustment instead.
  reversalUnsafe,
  notReversible,
  inactive,
  incompatibleContainer,
  noteRequired,
  batchTooLarge,
  hasStock,
  blankLabel,

  /// Would deduct the same stock twice (e.g. a supply that is already a
  /// tracked add-on).
  duplicateConsumption,
  sameItem,
  invalidReason,

  /// The pool has history; its mapping can no longer change.
  hasHistory,
  textTooLong,
  invalidDate,

  /// A sale or deposit-refund document: undo it from Sales instead.
  ownedBySales,
}

class InventoryException implements Exception {
  const InventoryException(this.code);
  final InventoryError code;

  @override
  String toString() => 'InventoryException(${code.name})';

  static InventoryException fromStock(StockException e) =>
      InventoryException(switch (e.code) {
        StockError.zeroQuantity ||
        StockError.negativeQuantity => InventoryError.invalidQuantity,
        StockError.insufficientStock => InventoryError.insufficientStock,
        StockError.negativeCost => InventoryError.invalidCost,
        StockError.tooLarge => InventoryError.tooLarge,
        StockError.invalidState => InventoryError.invalidCost,
        StockError.mixedCost => InventoryError.mixedCost,
        StockError.notConserved => InventoryError.notConserved,
      });
}

/// A product size served by a pool.
class PoolVariant {
  const PoolVariant({
    required this.mapId,
    required this.variantId,
    required this.label,
    required this.perUnit,
    required this.priceCentavos,
    this.barcode,
  });

  final String mapId;
  final String variantId;
  final String label;

  /// Base units one sale unit takes from the pool.
  final int perUnit;
  final int priceCentavos;
  final String? barcode;
}

/// A stock pool with its cached balance.
class InventoryItem {
  const InventoryItem({
    required this.id,
    required this.kind,
    required this.dimension,
    required this.threshold,
    required this.active,
    required this.initialized,
    required this.version,
    required this.balance,
    required this.balanceVersion,
    this.productId,
    this.productName,
    this.categoryName,
    this.label,
    this.variants = const [],
  });

  final String id;
  final InventoryItemKind kind;
  final String? productId;
  final String? productName;
  final String? categoryName;
  final String? label;
  final StockDimension dimension;
  final int threshold;
  final bool active;
  final bool initialized;
  final int version;
  final StockState balance;
  final int balanceVersion;
  final List<PoolVariant> variants;

  /// "Cooking Oil", "Cooking Oil · bulk" or the supply label.
  String get displayName => switch ((productName, label)) {
    (final p?, final l?) => '$p · $l',
    (final p?, null) => p,
    (null, final l?) => l,
    _ => '',
  };

  StockStatus get status => stockStatusOf(
    initialized: initialized,
    quantity: balance.quantity,
    threshold: threshold,
  );
}

/// One ledger line with its document, for history.
class InventoryMovement {
  const InventoryMovement({
    required this.id,
    required this.documentId,
    required this.docType,
    required this.itemId,
    required this.itemName,
    required this.dimension,
    required this.delta,
    required this.after,
    required this.sequence,
    required this.postedAtUtc,
    this.reason,
    this.reference,
    this.notes,
    this.reversesDocumentId,
    this.reversedByDocumentId,
  });

  final String id;
  final String documentId;
  final InventoryDocType docType;
  final AdjustmentReason? reason;
  final String? reference;
  final String? notes;
  final String itemId;
  final String itemName;
  final StockDimension dimension;
  final StockDelta delta;
  final StockState after;
  final int sequence;
  final int postedAtUtc;
  final String? reversesDocumentId;
  final String? reversedByDocumentId;
}

/// A posted (or replayed) document.
class PostResult {
  const PostResult(this.documentId, {this.replayed = false});
  final String documentId;

  /// True when the operation ID had already been posted with the same
  /// content: nothing new was written.
  final bool replayed;
}

/// Receipt of stock into a pool.
class ReceiptLine {
  const ReceiptLine({
    required this.itemId,
    required this.quantity,
    required this.cost,
    this.variantId,
  });

  final String itemId;

  /// Base units.
  final int quantity;

  /// Total cost of the line (after discounts, with any allocated direct
  /// acquisition cost the user entered).
  final EnteredCost cost;
  final String? variantId;

  Map<String, Object?> toJson() => {
    'item': itemId,
    'q': quantity,
    'c': cost.toJson(),
    'v': variantId,
  };
}

/// Opening count of a pool (quantity may be 0).
class OpeningLine {
  const OpeningLine({
    required this.itemId,
    required this.quantity,
    required this.cost,
  });

  final String itemId;
  final int quantity;
  final EnteredCost cost;

  Map<String, Object?> toJson() => {
    'item': itemId,
    'q': quantity,
    'c': cost.toJson(),
  };
}

/// A repack output pool and how much source each output base unit uses.
class RepackLine {
  const RepackLine({
    required this.itemId,
    required this.quantity,
    required this.sourcePerUnit,
    this.variantId,
  });

  final String itemId;
  final int quantity;
  final int sourcePerUnit;
  final String? variantId;

  Map<String, Object?> toJson() => {
    'item': itemId,
    'q': quantity,
    's': sourcePerUnit,
    'v': variantId,
  };
}

/// Stock taken out of a pool (repack inputs, empties returned).
/// One stock line of a sale or deposit refund (Day 4).
class SaleStockLine {
  const SaleStockLine({
    required this.itemId,
    required this.quantity,
    this.variantId,
  });
  final String itemId;

  /// Base units, always positive.
  final int quantity;
  final String? variantId;

  Map<String, Object?> toJson() => {
    'item': itemId,
    'q': quantity,
    'v': variantId,
  };
}

class IssueLine {
  const IssueLine({required this.itemId, required this.quantity});
  final String itemId;
  final int quantity;

  Map<String, Object?> toJson() => {'item': itemId, 'q': quantity};
}

/// A container link: [variantId] comes in containers of [containerItemId].
class ContainerLink {
  const ContainerLink({
    required this.id,
    required this.variantId,
    required this.containerItemId,
    required this.perUnit,
    required this.version,
  });
  final String id;
  final String variantId;
  final String containerItemId;
  final int perUnit;
  final int version;
}

/// A supply link: one unit of [variantId] uses [perUnit] of [itemId].
class SupplyLink {
  const SupplyLink({
    required this.id,
    required this.variantId,
    required this.itemId,
    required this.perUnit,
    required this.version,
  });
  final String id;
  final String variantId;
  final String itemId;
  final int perUnit;
  final int version;
}

/// What selling some quantity would take from one pool (read-only preview,
/// for Day 4 checkout and the supply screen).
class ConsumptionNeed {
  const ConsumptionNeed({
    required this.itemId,
    required this.itemName,
    required this.required,
    required this.onHand,
    required this.initialized,
    required this.fromSupplyLink,
  });

  final String itemId;
  final String itemName;
  final int required;
  final int onHand;
  final bool initialized;
  final bool fromSupplyLink;

  bool get sufficient => initialized && onHand >= required;
}

/// Valuation of one group of pools.
class ValuationGroup {
  const ValuationGroup({
    this.pools = 0,
    this.knownValue = 0,
    this.unknownCostPools = 0,
    this.uninitializedPools = 0,
  });

  final int pools;
  final int knownValue;
  final int unknownCostPools;
  final int uninitializedPools;

  bool get incomplete => unknownCostPools > 0 || uninitializedPools > 0;

  ValuationGroup add(InventoryItem i) => ValuationGroup(
    pools: pools + 1,
    knownValue: knownValue + i.balance.value,
    unknownCostPools: unknownCostPools + (i.balance.unknown > 0 ? 1 : 0),
    uninitializedPools: uninitializedPools + (i.initialized ? 0 : 1),
  );
}

class InventoryValuation {
  const InventoryValuation(this.groups);

  final Map<InventoryItemKind, ValuationGroup> groups;

  int get knownTotal => groups.values.fold(0, (s, g) => s + g.knownValue);
  bool get incomplete => groups.values.any((g) => g.incomplete);
}

/// Counts shown on the dashboard tile and the inventory landing page.
class InventoryCounts {
  const InventoryCounts({
    this.inStock = 0,
    this.low = 0,
    this.out = 0,
    this.uninitialized = 0,
  });
  final int inStock;
  final int low;
  final int out;
  final int uninitialized;
}

/// List filter on the inventory screen.
class InventoryFilter {
  const InventoryFilter({
    this.query = '',
    this.status,
    this.kinds,
    this.categoryId,
    this.includeInactive = false,
  });

  final String query;
  final StockStatus? status;
  final Set<InventoryItemKind>? kinds;
  final String? categoryId;
  final bool includeInactive;
}

/// A product size that may get a stock pool.
class CandidateSize {
  const CandidateSize({
    required this.variantId,
    required this.label,
    required this.baseQuantity,
    required this.mapped,
  });
  final String variantId;
  final String label;
  final int baseQuantity;

  /// Already draws from a pool.
  final bool mapped;
}

/// A tracked product that can get stock pools.
class PoolCandidate {
  const PoolCandidate({
    required this.productId,
    required this.name,
    required this.baseUnit,
    required this.stockPolicy,
    required this.sizes,
  });
  final String productId;
  final String name;
  final String baseUnit;
  final String stockPolicy;
  final List<CandidateSize> sizes;

  StockDimension get dimension => StockDimension.fromBaseUnit(baseUnit);
}

/// One stock change of a compensating sale return (Day 4.1).
///
/// [restock] puts back exactly what an original sale movement took: its
/// base quantity, known value and unknown-cost quantity (never today's
/// price or average). Otherwise [quantity] leaves the pool at the current
/// weighted average (empty bottles handed back to the customer).
class ReturnStockLine {
  const ReturnStockLine.restock({
    required this.itemId,
    required this.quantity,
    required int valueCentavos,
    required int unknownQuantity,
    this.variantId,
    this.sourcePerUnit,
  }) : restockValue = valueCentavos,
       restockUnknown = unknownQuantity,
       restock = true;

  const ReturnStockLine.issue({
    required this.itemId,
    required this.quantity,
    this.variantId,
  }) : restockValue = 0,
       restockUnknown = 0,
       sourcePerUnit = null,
       restock = false;

  final String itemId;
  final int quantity;
  final bool restock;
  final int restockValue;
  final int restockUnknown;
  final String? variantId;
  final int? sourcePerUnit;

  Map<String, Object?> toJson() => {
    'item': itemId,
    'q': quantity,
    if (restock) 'val': restockValue,
    if (restock) 'unk': restockUnknown,
    'v': variantId,
  };
}

/// Why a tracked product cannot be sold yet (Day 4.1 "I-set ang Stock").
enum StockSetupReason {
  /// The size has no stock pool: choose own or shared stock.
  noPool,

  /// The pool exists but was never counted (no opening stock).
  notCounted,

  /// The pool is switched off.
  inactive,

  /// Counted, but nothing left: stock in when it arrives.
  zeroStock,
}

/// One row of the stock setup queue. A pool shared by several sizes is
/// one row (counted once); sizes with no pool are grouped by product.
class StockSetupEntry {
  const StockSetupEntry({
    required this.reason,
    required this.productId,
    required this.name,
    required this.sizes,
    required this.variantIds,
    this.itemId,
  });

  final StockSetupReason reason;
  final String productId;
  final String name;

  /// Size labels covered by this row.
  final List<String> sizes;
  final List<String> variantIds;

  /// The pool (all reasons except [StockSetupReason.noPool]).
  final String? itemId;
}
