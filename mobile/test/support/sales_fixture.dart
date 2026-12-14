import 'package:tindako/core/database/app_database.dart';
import 'package:tindako/core/database/standard_units.dart';
import 'package:tindako/core/identity/local_identity.dart';
import 'package:tindako/core/session/write_lock.dart';
import 'package:tindako/core/sync/outbox_writer.dart';
import 'package:tindako/features/catalog/data/addon_repository.dart';
import 'package:tindako/features/catalog/data/deposit_repository.dart';
import 'package:tindako/features/catalog/domain/addons.dart';
import 'package:tindako/features/catalog/domain/catalog_kinds.dart';
import 'package:tindako/features/catalog/domain/deposits.dart';
import 'package:tindako/features/catalog/domain/service_pricing.dart';
import 'package:tindako/features/inventory/data/inventory_repository.dart';
import 'package:tindako/features/inventory/domain/inventory_models.dart';
import 'package:tindako/features/products/data/product_repository.dart';
import 'package:tindako/features/products/domain/product_models.dart';
import 'package:tindako/features/sales/data/sales_repository.dart';
import 'package:tindako/features/credit/data/customer_repository.dart';
import 'package:tindako/features/credit/domain/credit_models.dart';
import 'package:tindako/features/credit/domain/customer_records.dart';
import 'package:tindako/features/sales/domain/payment.dart';
import 'package:tindako/features/sales/domain/sale_models.dart';
import 'package:tindako/features/sales/domain/sale_records.dart';

// Synthetic catalog builder for sales tests. No real store data.

/// A created product and its sizes (variant IDs in order).
class Made {
  const Made(this.productId, this.variants);
  final String productId;
  final List<String> variants;
  String get v => variants.first;
}

class SalesFixture {
  SalesFixture(
    AppDatabase db,
    LocalIdentity identity, {
    OutboxWriter? outbox,
    DateTime Function()? clock,
  }) : this._(db, identity, WriteLock(), outbox, clock);

  SalesFixture._(
    this.db,
    this.identity,
    WriteLock lock,
    OutboxWriter? outbox,
    DateTime Function()? clock,
  ) : products = DriftProductRepository(db, identity),
      inv = InventoryRepository(db, identity, lock: lock),
      addons = AddonRepository(db, identity),
      deposits = DepositRepository(db, identity),
      sales = SalesRepository(
        db,
        identity,
        outbox: outbox,
        lock: lock,
        clock: clock,
      ),
      customers = CustomerRepository(
        db,
        identity,
        outbox: outbox,
        lock: lock,
        clock: clock,
      );

  final AppDatabase db;
  final LocalIdentity identity;
  final DriftProductRepository products;
  final InventoryRepository inv;
  final AddonRepository addons;
  final DepositRepository deposits;
  final SalesRepository sales;

  /// Day 5 palista, sharing the sales write lock.
  final CustomerRepository customers;
  var _n = 0;

  String nextOp() => 'op-${++_n}';

  String unit(String code) => StandardUnits.idFor(identity.storeId, code);

  Future<Made> item(
    String name, {
    int price = 1500,
    SellableKind kind = SellableKind.merchandise,
    StockPolicy? policy,
    BaseUnit unit = BaseUnit.piece,
    List<(String, int, int)>? sizes,
    String? barcode,
    ServicePricingConfig? pricing,
    ChargeClass? chargeClass,
  }) async {
    final s = sizes ?? [('1 pc', 1, price)];
    final id = await products.createProduct(
      ProductInput(
        name: name,
        sku: '${name.toUpperCase().replaceAll(' ', '-')}-${++_n}',
        baseUnit: unit,
        kind: kind,
        stockPolicy: policy,
        chargeClass: chargeClass,
        variants: [
          for (final (i, (label, q, p)) in s.indexed)
            VariantInput(
              label: label,
              baseQuantity: q,
              sellingPriceCentavos: p,
              barcode: i == 0 ? barcode : null,
              pricing:
                  pricing ??
                  (kind == SellableKind.merchandise
                      ? null
                      : const ServicePricingConfig(
                          mode: ServicePricingMode.fixed,
                        )),
            ),
        ],
      ),
    );
    final p = (await products.getProduct(id))!;
    final byLabel = {for (final v in p.variants) v.label: v.id};
    // In creation order (the product view sorts sizes differently).
    return Made(id, [for (final (label, _, _) in s) byLabel[label]!]);
  }

  /// One pool for all sizes of [m] (shared), per unit = each size's base
  /// quantity.
  Future<String> pool(Made m, {StockDimension? dimension}) async {
    final vs = (await products.getProduct(m.productId))!.variants;
    return inv.post(
      (l) => l.createProductPool(
        productId: m.productId,
        sizes: [for (final v in vs) (variantId: v.id, perUnit: v.baseQuantity)],
      ),
    );
  }

  /// A separate pool for one size.
  Future<String> poolFor(Made m, String variantId, int perUnit) => inv.post(
    (l) => l.createProductPool(
      productId: m.productId,
      sizes: [(variantId: variantId, perUnit: perUnit)],
    ),
  );

  Future<void> open(String itemId, int q, {int? cost}) => inv.post(
    (l) => l.postOpening(
      operationId: nextOp(),
      lines: [
        OpeningLine(
          itemId: itemId,
          quantity: q,
          cost: cost == null
              ? const EnteredCost.unknown()
              : EnteredCost.known(cost),
        ),
      ],
    ),
  );

  Future<String> supply(
    String label, {
    StockDimension d = StockDimension.count,
  }) => inv.post(
    (l) => l.createSupplyItem(
      kind: InventoryItemKind.supply,
      label: label,
      dimension: d,
    ),
  );

  Future<String> containerPool(String label) => inv.post(
    (l) => l.createSupplyItem(
      kind: InventoryItemKind.container,
      label: label,
      dimension: StockDimension.count,
    ),
  );

  Future<void> linkSupply(String variantId, String itemId, int perUnit) =>
      inv.post(
        (l) => l.linkSupply(
          variantId: variantId,
          itemId: itemId,
          perUnit: perUnit,
        ),
      );

  Future<String> addon(
    Made parent,
    String addonVariantId, {
    bool required = false,
    ChargePer per = ChargePer.unit,
    int def = 1,
    int min = 0,
    int max = 5,
  }) => addons.createLink(
    AddonRule(
      parentProductId: parent.productId,
      addonVariantId: addonVariantId,
      required: required,
      chargePer: per,
      defaultQuantity: def,
      minQuantity: min,
      maxQuantity: max,
    ),
  );

  /// Deposit rule plus the container link (empties pool) for [variantId].
  Future<void> deposit(
    String variantId,
    String containerItemId, {
    int cents = 500,
    String label = 'Bote',
  }) async {
    await deposits.save(
      DepositRule(
        variantId: variantId,
        containerLabel: label,
        depositCentavos: cents,
      ),
    );
    await inv.post(
      (l) => l.linkContainer(
        variantId: variantId,
        containerItemId: containerItemId,
      ),
    );
  }

  CartLine line(
    String variantId, {
    int q = 1,
    Map<String, int> addons = const {},
    int empties = 0,
    int? sq,
    int? manual,
  }) => CartLine(
    id: 'line-${++_n}',
    variantId: variantId,
    quantity: q,
    addons: addons,
    emptiesReturned: empties,
    serviceQuantity: sq,
    manualCentavos: manual,
  );

  /// Checks out [lines], paying cash [tendered] (default exact) or GCash.
  Future<SaleResult> sell(
    List<CartLine> lines, {
    int? tendered,
    bool gcash = false,
    String? op,
    String? draftId,
  }) async {
    final total = (await sales.quote(lines)).totalCentavos;
    return sales.checkout(
      CheckoutCommand(
        operationId: op ?? nextOp(),
        lines: lines,
        expectedTotalCentavos: total,
        payment: gcash
            ? const GcashInput(confirmed: true, reference: 'REF123')
            : CashInput(tendered ?? total),
        draftId: draftId,
        zeroConfirmed: total == 0,
      ),
    );
  }

  /// Day 5: checks out [lines] on [customerId]'s credit, paying
  /// [paid] now (cash [tendered], default exact, or GCash).
  Future<SaleResult> sellOnCredit(
    String customerId,
    List<CartLine> lines, {
    int paid = 0,
    int? tendered,
    bool gcash = false,
    String? due,
    String? op,
  }) async {
    final total = (await sales.quote(lines)).totalCentavos;
    return sales.checkout(
      CheckoutCommand(
        operationId: op ?? nextOp(),
        lines: lines,
        expectedTotalCentavos: total,
        payment: const CashInput(0),
        credit: CreditInput(
          customerId: customerId,
          paidCentavos: paid,
          payment: paid == 0
              ? null
              : gcash
              ? const GcashInput(confirmed: true, reference: 'G1')
              : CashInput(tendered ?? paid),
          dueDate: due,
        ),
      ),
    );
  }

  /// Day 5: a customer with an optional limit.
  Future<String> customer(String name, {int? limit, int? term}) =>
      customers.create(
        CustomerInput(name: name, creditLimitCentavos: limit, termDays: term),
      );

  /// Day 5: pays [amount] on [customerId]'s debt (preview first, as the
  /// drawer does).
  Future<RepaymentResult> repay(
    String customerId,
    int amount, {
    bool gcash = false,
    int? tendered,
    String? op,
  }) async {
    final preview = await customers.previewReduction(customerId, amount);
    return customers.repay(
      RepaymentCommand(
        operationId: op ?? nextOp(),
        customerId: customerId,
        amountCentavos: amount,
        payment: gcash
            ? const GcashInput(confirmed: true)
            : CashInput(tendered ?? amount),
        expected: preview.plain,
      ),
    );
  }

  Future<int> onHand(String itemId) async =>
      (await inv.getItem(itemId))!.balance.quantity;
}
