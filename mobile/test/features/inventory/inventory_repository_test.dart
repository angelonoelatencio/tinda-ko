import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:tindako/core/database/app_database.dart';
import 'package:tindako/core/identity/local_identity.dart';
import 'package:tindako/core/sync/outbox_writer.dart';
import 'package:tindako/features/catalog/data/addon_repository.dart';
import 'package:tindako/features/catalog/domain/addons.dart';
import 'package:tindako/features/catalog/domain/catalog_kinds.dart';
import 'package:tindako/features/catalog/domain/service_pricing.dart';
import 'package:tindako/features/inventory/data/inventory_repository.dart';
import 'package:tindako/features/inventory/domain/inventory_models.dart';
import 'package:tindako/features/inventory/domain/stock_math.dart';
import 'package:tindako/features/products/data/product_repository.dart';
import 'package:tindako/features/products/domain/product_errors.dart';
import 'package:tindako/features/products/domain/product_models.dart';

import '../../support/test_database.dart';

// Synthetic records only; no real store data.

class _FailOnWriter extends OutboxWriter {
  _FailOnWriter(this.failOn);
  final String failOn;

  @override
  Future<void> enqueue(
    AppDatabase db, {
    required String storeId,
    required String deviceId,
    required String entityType,
    required String entityId,
    required String operationType,
    required Map<String, Object?> payload,
  }) async {
    if (entityType == failOn) throw StateError('injected outbox failure');
    await super.enqueue(
      db,
      storeId: storeId,
      deviceId: deviceId,
      entityType: entityType,
      entityId: entityId,
      operationType: operationType,
      payload: payload,
    );
  }
}

Matcher _inv(InventoryError e) =>
    throwsA(isA<InventoryException>().having((x) => x.code, 'code', e));

Matcher _prod(ProductErrorCode e) =>
    throwsA(isA<ProductException>().having((x) => x.code, 'code', e));

const _free = EnteredCost.known(0);
EnteredCost _peso(int pesos) => EnteredCost.known(pesos * 100);

void main() {
  late AppDatabase db;
  late LocalIdentity identity;
  late DriftProductRepository products;
  late InventoryRepository inv;
  var op = 0;
  String nextOp() => 'op-${++op}';

  Future<String> merch(
    String name, {
    BaseUnit unit = BaseUnit.piece,
    StockPolicy? policy,
    List<(String, int)> sizes = const [('1 pc', 1)],
    String? barcode,
  }) => products.createProduct(
    ProductInput(
      name: name,
      sku: name.toUpperCase().replaceAll(' ', '-'),
      baseUnit: unit,
      stockPolicy: policy,
      variants: [
        for (final (i, (label, q)) in sizes.indexed)
          VariantInput(
            label: label,
            baseQuantity: q,
            sellingPriceCentavos: 1500,
            barcode: i == 0 ? barcode : null,
          ),
      ],
    ),
  );

  Future<List<String>> variants(String productId) async => [
    for (final v in (await products.getProduct(productId))!.variants) v.id,
  ];

  Future<String> pool(String productId, {int threshold = 0}) async {
    final vs = (await products.getProduct(productId))!.variants;
    return inv.post(
      (l) => l.createProductPool(
        productId: productId,
        sizes: [for (final v in vs) (variantId: v.id, perUnit: v.baseQuantity)],
        threshold: threshold,
      ),
    );
  }

  Future<void> open(String itemId, int q, EnteredCost cost) => inv.post(
    (l) => l.postOpening(
      operationId: nextOp(),
      lines: [OpeningLine(itemId: itemId, quantity: q, cost: cost)],
    ),
  );

  Future<StockState> stock(String itemId) async =>
      (await inv.getItem(itemId))!.balance;

  Future<int> count(TableInfo t) async => (await db.select(t).get()).length;

  setUp(() async {
    op = 0;
    db = openMemoryDatabase();
    identity = await IdentityService(db)
        .ensureInitialized(defaultStoreName: 'Real', isDemo: false);
    products = DriftProductRepository(db, identity);
    inv = InventoryRepository(db, identity);
  });
  tearDown(() => db.close());

  group('pools', () {
    test(
      'a shared bulk pool serves several sizes; starts uninitialized',
      () async {
        final oil = await merch(
          'Cooking Oil',
          unit: BaseUnit.milliliter,
          policy: StockPolicy.bulkShared,
          sizes: [('250 mL', 250), ('500 mL', 500)],
        );
        final id = await pool(oil);
        final item = (await inv.getItem(id))!;
        expect(item.dimension, StockDimension.volume);
        expect(item.variants.map((v) => v.perUnit), [250, 500]);
        expect(item.status, StockStatus.uninitialized);
        expect(item.initialized, isFalse);
        await open(id, 5000, _peso(350));
        final after = (await inv.getItem(id))!;
        // Available portions per size, never summed across sizes.
        expect(
          after.variants.map(
            (v) => availableUnits(after.balance.quantity, v.perUnit),
          ),
          [20, 10],
        );
      },
    );

    test('services, charges and untracked items have no stock', () async {
      final printing = await products.createProduct(
        const ProductInput(
          name: 'Printing',
          sku: 'PRINT',
          baseUnit: BaseUnit.piece,
          kind: SellableKind.service,
          variants: [
            VariantInput(
              label: 'B&W',
              baseQuantity: 1,
              sellingPriceCentavos: 300,
              pricing: ServicePricingConfig(mode: ServicePricingMode.fixed),
            ),
          ],
        ),
      );
      await expectLater(pool(printing), _inv(InventoryError.notTracked));
      final loose = await merch('Loose', policy: StockPolicy.untracked);
      await expectLater(pool(loose), _inv(InventoryError.notTracked));
    });

    test('a size maps to one pool only', () async {
      final sd = await merch('Softdrink');
      await pool(sd);
      await expectLater(pool(sd), _inv(InventoryError.alreadyMapped));
    });

    test('a pool with stock cannot be deactivated', () async {
      final id = await pool(await merch('Sardinas'));
      await open(id, 3, _peso(60));
      final item = (await inv.getItem(id))!;
      await expectLater(
        inv.post(
          (l) => l.updateItem(id, expectedVersion: item.version, active: false),
        ),
        _inv(InventoryError.hasStock),
      );
    });
  });

  group('opening balances', () {
    test('only once, and before any other movement', () async {
      final id = await pool(await merch('Sardinas'));
      await expectLater(
        inv.post(
          (l) => l.receive(
            operationId: nextOp(),
            lines: [ReceiptLine(itemId: id, quantity: 1, cost: _peso(20))],
          ),
        ),
        _inv(InventoryError.notInitialized),
      );
      await open(id, 10, _peso(200));
      await expectLater(
        open(id, 5, _peso(1)),
        _inv(InventoryError.alreadyInitialized),
      );
      expect(await stock(id), const StockState(quantity: 10, value: 20000));
    });

    test('zero opening initializes without a movement', () async {
      final id = await pool(await merch('Kape'));
      await open(id, 0, _free);
      final item = (await inv.getItem(id))!;
      expect(item.initialized, isTrue);
      expect(item.status, StockStatus.out);
      expect(await count(db.inventoryMovements), 0);
      expect(await count(db.inventoryDocuments), 1);
    });

    test('a batch posts all lines or none', () async {
      final a = await pool(await merch('A item'));
      final b = await pool(await merch('B item'));
      await open(b, 1, _free);
      await expectLater(
        inv.post(
          (l) => l.postOpening(
            operationId: nextOp(),
            lines: [
              OpeningLine(itemId: a, quantity: 4, cost: _peso(40)),
              OpeningLine(itemId: b, quantity: 4, cost: _peso(40)),
            ],
          ),
        ),
        _inv(InventoryError.alreadyInitialized),
      );
      expect((await inv.getItem(a))!.initialized, isFalse);
      expect(await stock(a), StockState.empty);
    });

    test(
      'receiving with "start at zero" records a zero opening first',
      () async {
        final id = await pool(await merch('Bagong Item'));
        await inv.post(
          (l) => l.receive(
            operationId: nextOp(),
            startAtZero: true,
            lines: [ReceiptLine(itemId: id, quantity: 12, cost: _peso(120))],
          ),
        );
        final docs = await db.select(db.inventoryDocuments).get();
        expect(docs.map((d) => d.docType), containsAll(['opening', 'receipt']));
        expect(await stock(id), const StockState(quantity: 12, value: 12000));
      },
    );

    test('batches over the limit are refused', () async {
      final id = await pool(await merch('Many'));
      await expectLater(
        inv.post(
          (l) => l.postOpening(
            operationId: nextOp(),
            lines: List.filled(
              201,
              OpeningLine(itemId: id, quantity: 1, cost: _free),
            ),
          ),
        ),
        _inv(InventoryError.batchTooLarge),
      );
    });
  });

  group('receipts and costing', () {
    test(
      'plan example through the ledger; history and reconcile agree',
      () async {
        final id = await pool(await merch('Corned Beef'));
        await open(id, 10, _peso(200));
        await inv.post(
          (l) => l.receive(
            operationId: nextOp(),
            reference: 'DR-001',
            lines: [ReceiptLine(itemId: id, quantity: 10, cost: _peso(240))],
          ),
        );
        expect(await stock(id), const StockState(quantity: 20, value: 44000));
        await inv.post(
          (l) => l.adjust(
            operationId: nextOp(),
            itemId: id,
            quantity: -3,
            reason: AdjustmentReason.damage,
          ),
        );
        expect(await stock(id), const StockState(quantity: 17, value: 37400));
        final history = await inv.movements(itemId: id);
        expect(history.first.delta.value, -6600);
        expect(history.map((m) => m.after.quantity), [17, 20, 10]);
        expect(history[1].reference, 'DR-001');
        expect(await inv.reconcile(), isEmpty);
      },
    );

    test('a multi-line receipt is atomic', () async {
      final a = await pool(await merch('Item A'));
      final b = await pool(await merch('Item B'));
      await open(a, 1, _free);
      await open(b, 1, _free);
      final outboxBefore = await count(db.syncOutbox);
      await expectLater(
        inv.post(
          (l) => l.receive(
            operationId: nextOp(),
            lines: [
              ReceiptLine(itemId: a, quantity: 5, cost: _peso(50)),
              ReceiptLine(
                itemId: b,
                quantity: 5,
                cost: const EnteredCost.known(-1),
              ),
            ],
          ),
        ),
        _inv(InventoryError.invalidCost),
      );
      expect(await stock(a), const StockState(quantity: 1));
      expect(await count(db.inventoryDocuments), 2);
      expect(await count(db.syncOutbox), outboxBefore);
    });

    test(
      'the same operation posts once; different content is refused',
      () async {
        final id = await pool(await merch('Itlog'));
        await open(id, 0, _free);
        Future<PostResult> post(int q) => inv.post(
          (l) => l.receive(
            operationId: 'tap-1',
            lines: [ReceiptLine(itemId: id, quantity: q, cost: _peso(80))],
          ),
        );
        final first = await post(10);
        final again = await post(10);
        expect(again.replayed, isTrue);
        expect(again.documentId, first.documentId);
        expect(await stock(id), const StockState(quantity: 10, value: 8000));
        await expectLater(post(11), _inv(InventoryError.operationConflict));
        // Double tap: two concurrent posts of the same operation.
        final both = await Future.wait([post(10), post(10)]);
        expect(both.every((r) => r.replayed), isTrue);
        expect(await stock(id), const StockState(quantity: 10, value: 8000));
      },
    );

    test(
      'unknown cost stays visible and is resolved by a correction',
      () async {
        final id = await pool(await merch('Asin'));
        await open(id, 4, _peso(40));
        await inv.post(
          (l) => l.receive(
            operationId: nextOp(),
            lines: [
              ReceiptLine(
                itemId: id,
                quantity: 6,
                cost: const EnteredCost.unknown(),
              ),
            ],
          ),
        );
        var s = await stock(id);
        expect(s, const StockState(quantity: 10, unknown: 6, value: 4000));
        expect((await inv.valuation()).incomplete, isTrue);
        await expectLater(
          inv.post(
            (l) => l.correctCost(
              operationId: nextOp(),
              itemId: id,
              notes: '  ',
              resolveUnknown: 6,
              valueDelta: 6000,
            ),
          ),
          _inv(InventoryError.noteRequired),
        );
        await inv.post(
          (l) => l.correctCost(
            operationId: nextOp(),
            itemId: id,
            notes: 'Resibo nakita',
            resolveUnknown: 6,
            valueDelta: 6000,
          ),
        );
        s = await stock(id);
        expect(s, const StockState(quantity: 10, value: 10000));
        expect((await inv.valuation()).incomplete, isFalse);
        expect(await inv.reconcile(), isEmpty);
      },
    );
  });

  group('adjustments and counts', () {
    test('reasons, signs, notes and costs are checked', () async {
      final id = await pool(await merch('Tinapay'));
      await open(id, 5, _peso(50));
      Future<void> adj(
        int q,
        AdjustmentReason r, {
        EnteredCost? cost,
        String? notes,
      }) => inv.post(
        (l) => l.adjust(
          operationId: nextOp(),
          itemId: id,
          quantity: q,
          reason: r,
          cost: cost,
          notes: notes,
        ),
      );
      await expectLater(
        adj(2, AdjustmentReason.damage),
        _inv(InventoryError.invalidReason),
      );
      await expectLater(
        adj(-2, AdjustmentReason.found),
        _inv(InventoryError.invalidReason),
      );
      await expectLater(
        adj(2, AdjustmentReason.found),
        _inv(InventoryError.invalidCost),
      );
      await expectLater(
        adj(-1, AdjustmentReason.other),
        _inv(InventoryError.noteRequired),
      );
      await expectLater(
        adj(-6, AdjustmentReason.expiry),
        _inv(InventoryError.insufficientStock),
      );
      await adj(-2, AdjustmentReason.expiry);
      await adj(1, AdjustmentReason.found, cost: _free);
      expect(await stock(id), const StockState(quantity: 4, value: 3000));
    });

    test('a count posts the difference; a stale count is refused', () async {
      final id = await pool(await merch('Gatas'));
      await open(id, 10, _peso(100));
      final seen = (await inv.getItem(id))!;
      await inv.post(
        (l) => l.adjust(
          operationId: nextOp(),
          itemId: id,
          quantity: -1,
          reason: AdjustmentReason.loss,
        ),
      );
      await expectLater(
        inv.post(
          (l) => l.count(
            operationId: nextOp(),
            itemId: id,
            counted: 7,
            expectedBalanceVersion: seen.balanceVersion,
          ),
        ),
        _inv(InventoryError.staleVersion),
      );
      final now = (await inv.getItem(id))!;
      await inv.post(
        (l) => l.count(
          operationId: nextOp(),
          itemId: id,
          counted: 11,
          expectedBalanceVersion: now.balanceVersion,
          surplusCost: const EnteredCost.unknown(),
        ),
      );
      expect(
        await stock(id),
        const StockState(quantity: 11, unknown: 2, value: 9000),
      );
      final again = (await inv.getItem(id))!;
      final match = await inv.post(
        (l) => l.count(
          operationId: nextOp(),
          itemId: id,
          counted: 11,
          expectedBalanceVersion: again.balanceVersion,
        ),
      );
      final moves = await (db.select(
        db.inventoryMovements,
      )..where((m) => m.documentId.equals(match.documentId))).get();
      expect(
        moves,
        isEmpty,
        reason: 'a matching count is recorded without movement',
      );
    });
  });

  group('repack', () {
    test('5 L oil + 20 bottles → 20 bottled 250 mL at ₱19.50 each', () async {
      final oil = await merch(
        'Cooking Oil',
        unit: BaseUnit.milliliter,
        policy: StockPolicy.bulkShared,
        sizes: [('Bulk', 1000), ('250 mL bote', 250)],
      );
      final vs = await variants(oil);
      final bulk = await inv.post(
        (l) => l.createProductPool(
          productId: oil,
          sizes: [(variantId: vs[0], perUnit: 1000)],
          label: 'bulk',
        ),
      );
      final bottled = await inv.post(
        (l) => l.createProductPool(
          productId: oil,
          kind: InventoryItemKind.finished,
          dimension: StockDimension.count,
          label: 'bote',
          sizes: [(variantId: vs[1], perUnit: 1)],
        ),
      );
      final bottles = await inv.post(
        (l) => l.createSupplyItem(
          kind: InventoryItemKind.supply,
          label: 'Bote 250 mL',
          dimension: StockDimension.count,
        ),
      );
      await open(bulk, 5000, _peso(350));
      await open(bottled, 0, _free);
      await open(bottles, 30, _peso(60));
      await expectLater(
        inv.post(
          (l) => l.repack(
            operationId: nextOp(),
            sourceItemId: bulk,
            sourceQuantity: 5000,
            outputs: [
              RepackLine(itemId: bottled, quantity: 19, sourcePerUnit: 250),
            ],
          ),
        ),
        _inv(InventoryError.notConserved),
      );
      await inv.post(
        (l) => l.repack(
          operationId: nextOp(),
          sourceItemId: bulk,
          sourceQuantity: 5000,
          outputs: [
            RepackLine(
              itemId: bottled,
              quantity: 20,
              sourcePerUnit: 250,
              variantId: vs[1],
            ),
          ],
          inputs: [IssueLine(itemId: bottles, quantity: 20)],
        ),
      );
      expect(await stock(bulk), StockState.empty);
      expect(await stock(bottles), const StockState(quantity: 10, value: 2000));
      final out = await stock(bottled);
      expect(out, const StockState(quantity: 20, value: 39000));
      expect(out.averageCostOf(1), 1950);
      expect(await inv.reconcile(), isEmpty);
      final v = await inv.valuation();
      expect(v.groups[InventoryItemKind.finished]!.knownValue, 39000);
      expect(v.groups[InventoryItemKind.product]!.knownValue, 0);
    });

    test('waste removes value; volume → volume must be 1:1', () async {
      final sugar = await merch(
        'Asukal',
        unit: BaseUnit.gram,
        policy: StockPolicy.prepared,
        sizes: [('1 kg', 1000), ('250 g', 250)],
      );
      final vs = await variants(sugar);
      final bulk = await inv.post(
        (l) => l.createProductPool(
          productId: sugar,
          sizes: [(variantId: vs[0], perUnit: 1000)],
        ),
      );
      final packs = await inv.post(
        (l) => l.createProductPool(
          productId: sugar,
          kind: InventoryItemKind.finished,
          label: 'repack',
          sizes: [(variantId: vs[1], perUnit: 250)],
        ),
      );
      await open(bulk, 1000, _peso(80));
      await open(packs, 0, _free);
      await expectLater(
        inv.post(
          (l) => l.repack(
            operationId: nextOp(),
            sourceItemId: bulk,
            sourceQuantity: 1000,
            outputs: [
              RepackLine(itemId: packs, quantity: 3, sourcePerUnit: 250),
            ],
            waste: 250,
          ),
        ),
        _inv(InventoryError.dimensionMismatch),
      );
      final r = await inv.post(
        (l) => l.repack(
          operationId: nextOp(),
          sourceItemId: bulk,
          sourceQuantity: 1000,
          outputs: [RepackLine(itemId: packs, quantity: 980, sourcePerUnit: 1)],
          waste: 20,
          notes: 'natapon',
        ),
      );
      final doc = await (db.select(
        db.inventoryDocuments,
      )..where((d) => d.id.equals(r.documentId))).getSingle();
      expect((doc.wasteQuantity, doc.wasteValueCentavos), (20, 160));
      expect(await stock(packs), const StockState(quantity: 980, value: 7840));
    });
  });

  group('containers', () {
    late String softdrinkPool;
    late String sdVariant;
    late String empties;

    setUp(() async {
      final sd = await merch('Softdrink 8oz');
      sdVariant = (await variants(sd)).single;
      softdrinkPool = await pool(sd);
      empties = await inv.post(
        (l) => l.createSupplyItem(
          kind: InventoryItemKind.container,
          label: '8oz bote',
          dimension: StockDimension.count,
        ),
      );
      await inv.post(
        (l) => l.linkContainer(variantId: sdVariant, containerItemId: empties),
      );
      await open(softdrinkPool, 0, _free);
      await open(empties, 24, const EnteredCost.unknown());
    });

    test('supplier exchange: full in, empties out, atomically', () async {
      await inv.post(
        (l) => l.exchangeContainers(
          operationId: nextOp(),
          fullReceived: [
            ReceiptLine(
              itemId: softdrinkPool,
              quantity: 24,
              cost: _peso(240),
              variantId: sdVariant,
            ),
          ],
          emptiesReturned: [IssueLine(itemId: empties, quantity: 24)],
        ),
      );
      expect(
        await stock(softdrinkPool),
        const StockState(quantity: 24, value: 24000),
      );
      expect(await stock(empties), StockState.empty);
      final v = await inv.valuation();
      expect(
        v.groups[InventoryItemKind.product]!.knownValue,
        24000,
        reason: 'full bottles are the drink pool, not a second asset',
      );
    });

    test('incompatible containers and too few empties are refused', () async {
      final other = await inv.post(
        (l) => l.createSupplyItem(
          kind: InventoryItemKind.container,
          label: '1L bote',
          dimension: StockDimension.count,
        ),
      );
      await open(other, 5, _free);
      await expectLater(
        inv.post(
          (l) => l.exchangeContainers(
            operationId: nextOp(),
            fullReceived: [
              ReceiptLine(
                itemId: softdrinkPool,
                quantity: 5,
                cost: _peso(50),
                variantId: sdVariant,
              ),
            ],
            emptiesReturned: [IssueLine(itemId: other, quantity: 5)],
          ),
        ),
        _inv(InventoryError.incompatibleContainer),
      );
      await expectLater(
        inv.post(
          (l) => l.exchangeContainers(
            operationId: nextOp(),
            fullReceived: [
              ReceiptLine(
                itemId: softdrinkPool,
                quantity: 30,
                cost: _peso(300),
                variantId: sdVariant,
              ),
            ],
            emptiesReturned: [IssueLine(itemId: empties, quantity: 30)],
          ),
        ),
        _inv(InventoryError.insufficientStock),
      );
      expect(await stock(softdrinkPool), StockState.empty);
      // Broken bottles leave as damage.
      await inv.post(
        (l) => l.adjust(
          operationId: nextOp(),
          itemId: empties,
          quantity: -2,
          reason: AdjustmentReason.damage,
        ),
      );
      expect(await stock(empties), const StockState(quantity: 22, unknown: 22));
    });
  });

  group('reversal', () {
    test('undoes exactly once; refused after later movements', () async {
      final id = await pool(await merch('Noodles'));
      await open(id, 10, _peso(100));
      final r = await inv.post(
        (l) => l.receive(
          operationId: nextOp(),
          lines: [ReceiptLine(itemId: id, quantity: 5, cost: _peso(75))],
        ),
      );
      await inv.post(
        (l) => l.reverse(
          operationId: nextOp(),
          documentId: r.documentId,
          notes: 'mali',
        ),
      );
      expect(await stock(id), const StockState(quantity: 10, value: 10000));
      await expectLater(
        inv.post(
          (l) => l.reverse(operationId: nextOp(), documentId: r.documentId),
        ),
        _inv(InventoryError.alreadyReversed),
      );
      final opening = (await db.select(db.inventoryDocuments).get()).firstWhere(
        (d) => d.docType == 'opening',
      );
      await expectLater(
        inv.post(
          (l) => l.reverse(operationId: nextOp(), documentId: opening.id),
        ),
        _inv(InventoryError.notReversible),
      );
      final r2 = await inv.post(
        (l) => l.receive(
          operationId: nextOp(),
          lines: [ReceiptLine(itemId: id, quantity: 5, cost: _peso(75))],
        ),
      );
      await inv.post(
        (l) => l.adjust(
          operationId: nextOp(),
          itemId: id,
          quantity: -1,
          reason: AdjustmentReason.loss,
        ),
      );
      await expectLater(
        inv.post(
          (l) => l.reverse(operationId: nextOp(), documentId: r2.documentId),
        ),
        _inv(InventoryError.reversalUnsafe),
      );
      final history = await inv.movements(itemId: id);
      expect(
        history.where((m) => m.reversedByDocumentId != null),
        hasLength(1),
      );
      expect(await inv.reconcile(), isEmpty);
    });
  });

  group('supplies', () {
    test(
      'links preview consumption without posting; double deduction refused',
      () async {
        final paper = await inv.post(
          (l) => l.createSupplyItem(
            kind: InventoryItemKind.supply,
            label: 'Bond paper',
            dimension: StockDimension.count,
            threshold: 50,
          ),
        );
        await open(paper, 100, _peso(150));
        final printing = await products.createProduct(
          const ProductInput(
            name: 'Printing',
            sku: 'PRINT',
            baseUnit: BaseUnit.piece,
            kind: SellableKind.service,
            stockPolicy: StockPolicy.optionalSupplies,
            variants: [
              VariantInput(
                label: 'B&W',
                baseQuantity: 1,
                sellingPriceCentavos: 300,
                pricing: ServicePricingConfig(mode: ServicePricingMode.fixed),
              ),
            ],
          ),
        );
        final pv = (await variants(printing)).single;
        await inv.post(
          (l) => l.linkSupply(variantId: pv, itemId: paper, perUnit: 1),
        );
        final docsBefore = await count(db.inventoryDocuments);
        final need = await inv.previewConsumption([
          (variantId: pv, quantity: 60),
        ]);
        expect(need.single.required, 60);
        expect(need.single.sufficient, isTrue);
        expect(need.single.fromSupplyLink, isTrue);
        expect(await count(db.inventoryDocuments), docsBefore);
        expect(
          await stock(paper),
          const StockState(quantity: 100, value: 15000),
        );
        await expectLater(
          inv.post(
            (l) => l.linkSupply(variantId: pv, itemId: paper, perUnit: 2),
          ),
          _inv(InventoryError.alreadyMapped),
        );

        // A plate that is already a tracked add-on of the service.
        final plate = await merch('Plate');
        final plateVariant = (await variants(plate)).single;
        final platePool = await pool(plate);
        await AddonRepository(db, identity).createLink(
          AddonRule(parentProductId: printing, addonVariantId: plateVariant),
        );
        await expectLater(
          inv.post(
            (l) => l.linkSupply(variantId: pv, itemId: platePool, perUnit: 1),
          ),
          _inv(InventoryError.duplicateConsumption),
        );
        // A size never consumes its own pool as a supply.
        await expectLater(
          inv.post(
            (l) => l.linkSupply(
              variantId: plateVariant,
              itemId: platePool,
              perUnit: 1,
            ),
          ),
          _inv(InventoryError.duplicateConsumption),
        );
        // Inactive supply.
        final cups = await inv.post(
          (l) => l.createSupplyItem(
            kind: InventoryItemKind.supply,
            label: 'Cups',
            dimension: StockDimension.count,
          ),
        );
        final c = (await inv.getItem(cups))!;
        await inv.post(
          (l) => l.updateItem(cups, expectedVersion: c.version, active: false),
        );
        await expectLater(
          inv.post(
            (l) => l.linkSupply(variantId: pv, itemId: cups, perUnit: 1),
          ),
          _inv(InventoryError.inactive),
        );
      },
    );

    test('Day 3.1: double deduction is refused whichever link comes '
        'second (supply, add-on or size mapping)', () async {
      Future<String> service(String name) => products.createProduct(
        ProductInput(
          name: name,
          sku: name.toUpperCase(),
          baseUnit: BaseUnit.piece,
          kind: SellableKind.service,
          stockPolicy: StockPolicy.optionalSupplies,
          variants: const [
            VariantInput(
              label: 'Isa',
              baseQuantity: 1,
              sellingPriceCentavos: 500,
              pricing: ServicePricingConfig(mode: ServicePricingMode.fixed),
            ),
          ],
        ),
      );
      final addons = AddonRepository(db, identity);
      Matcher addonErr(AddonError e) =>
          throwsA(isA<AddonException>().having((x) => x.code, 'code', e));

      // 1. Supply link first, then the same plate as an add-on.
      final paluto = await service('Paluto');
      final palutoV = (await variants(paluto)).single;
      final plate = await merch('Plate');
      final plateV = (await variants(plate)).single;
      final platePool = await pool(plate);
      await inv.post(
        (l) => l.linkSupply(variantId: palutoV, itemId: platePool, perUnit: 1),
      );
      final linksBefore = await count(db.addonLinks);
      final outboxBefore = await count(db.syncOutbox);
      for (final parentVariant in [null, palutoV]) {
        await expectLater(
          addons.createLink(
            AddonRule(
              parentProductId: paluto,
              parentVariantId: parentVariant,
              addonVariantId: plateV,
            ),
          ),
          addonErr(AddonError.duplicateConsumption),
        );
      }
      expect(await count(db.addonLinks), linksBefore, reason: 'nothing kept');
      expect(await count(db.syncOutbox), outboxBefore);
      // Another service without that supply may still offer the plate.
      final lugaw = await service('Lugaw');
      await addons.createLink(
        AddonRule(parentProductId: lugaw, addonVariantId: plateV),
      );
      // ...but then cannot also take plates as a supply (first direction).
      final lugawV = (await variants(lugaw)).single;
      await expectLater(
        inv.post(
          (l) => l.linkSupply(variantId: lugawV, itemId: platePool, perUnit: 1),
        ),
        _inv(InventoryError.duplicateConsumption),
      );

      // 2. Add-on and supply first, then the add-on's size mapped into
      //    the supplied pool.
      final cups = await merch('Cup', sizes: [('1 cup', 1), ('Sleeve', 1)]);
      final cupVs = await variants(cups);
      final cupPool = await inv.post(
        (l) => l.createProductPool(
          productId: cups,
          sizes: [(variantId: cupVs[0], perUnit: 1)],
        ),
      );
      final kape = await service('Kape');
      final kapeV = (await variants(kape)).single;
      await addons.createLink(
        AddonRule(parentProductId: kape, addonVariantId: cupVs[1]),
      );
      await inv.post(
        (l) => l.linkSupply(variantId: kapeV, itemId: cupPool, perUnit: 1),
      );
      await expectLater(
        inv.post(
          (l) => l.mapVariant(itemId: cupPool, variantId: cupVs[1], perUnit: 1),
        ),
        _inv(InventoryError.duplicateConsumption),
      );
      expect(await inv.itemForVariant(cupVs[1]), isNull);

      // Removing the supply link makes the mapping safe again.
      final link = (await inv.supplyLinks(variantId: kapeV)).single;
      await inv.post(
        (l) => l.unlinkSupply(link.id, expectedVersion: link.version),
      );
      await inv.post(
        (l) => l.mapVariant(itemId: cupPool, variantId: cupVs[1], perUnit: 1),
      );
      expect((await inv.itemForVariant(cupVs[1]))!.id, cupPool);
      expect(await inv.reconcile(), isEmpty);
    });
  });

  group('status, valuation and filters', () {
    test('low/out/uninitialized counts, each pool once', () async {
      final oil = await merch(
        'Oil',
        unit: BaseUnit.milliliter,
        policy: StockPolicy.bulkShared,
        sizes: [('250', 250), ('500', 500)],
      );
      final oilPool = await pool(oil, threshold: 1000);
      final sd = await pool(await merch('Soda'), threshold: 5);
      await pool(await merch('Never counted'));
      await open(oilPool, 750, _peso(50));
      await open(sd, 0, _free);
      final counts = await inv.watchCounts().first;
      expect(
        (counts.inStock, counts.low, counts.out, counts.uninitialized),
        (0, 1, 1, 1),
      );
      final low = await inv.items(
        const InventoryFilter(status: StockStatus.low),
      );
      expect(low.single.id, oilPool);
      final search = await inv.items(const InventoryFilter(query: 'oil'));
      expect(search.single.id, oilPool);
      final supplies = await inv.items(
        const InventoryFilter(kinds: {InventoryItemKind.supply}),
      );
      expect(supplies, isEmpty);
      final v = await inv.valuation();
      expect(v.knownTotal, 5000);
      expect(v.incomplete, isTrue, reason: 'one pool was never counted');
    });
  });

  group('outbox, demo and isolation', () {
    test(
      'real store: document before its movements, balances never synced',
      () async {
        final id = await pool(await merch('Kape'));
        await open(id, 3, _peso(30));
        final types = [
          for (final o in await (db.select(
            db.syncOutbox,
          )..orderBy([(o) => OrderingTerm.asc(o.sequence)])).get())
            o.entityType,
        ];
        final inventoryTypes = types
            .where((t) => t.startsWith('inventory'))
            .toList();
        expect(inventoryTypes, [
          'inventory_item',
          'inventory_variant_map',
          'inventory_document',
          'inventory_movement',
          'inventory_item', // initialized
        ]);
        final entries = await db.select(db.syncOutbox).get();
        expect(
          entries
              .where((e) => e.entityType.startsWith('inventory'))
              // Day 4.1 raised the payload version to 6 for every new write.
              .every((e) => e.payloadVersion == OutboxWriter.payloadVersion),
          isTrue,
        );
      },
    );

    test('an outbox failure rolls the whole posting back', () async {
      final id = await pool(await merch('Kape'));
      await open(id, 3, _peso(30));
      final failing = InventoryRepository(
        db,
        identity,
        outbox: _FailOnWriter('inventory_movement'),
      );
      await expectLater(
        failing.post(
          (l) => l.receive(
            operationId: nextOp(),
            lines: [ReceiptLine(itemId: id, quantity: 2, cost: _peso(20))],
          ),
        ),
        throwsStateError,
      );
      expect(await stock(id), const StockState(quantity: 3, value: 3000));
      expect(await count(db.inventoryDocuments), 1);
      expect(await inv.reconcile(), isEmpty);
    });

    test('demo store writes no outbox', () async {
      final demo = await openSeededDemo();
      final demoInv = InventoryRepository(demo.db, demo.identity);
      final p = await demo.repo.createProduct(
        const ProductInput(
          name: 'Demo item',
          sku: 'DEMO-X',
          baseUnit: BaseUnit.piece,
          variants: [
            VariantInput(
              label: '1',
              baseQuantity: 1,
              sellingPriceCentavos: 100,
            ),
          ],
        ),
        enqueueSync: false,
      );
      final v = (await demo.repo.getProduct(p))!.variants.single.id;
      final id = await demoInv.post(
        (l) => l.createProductPool(
          productId: p,
          sizes: [(variantId: v, perUnit: 1)],
        ),
      );
      await demoInv.post(
        (l) => l.postOpening(
          operationId: 'd1',
          lines: [OpeningLine(itemId: id, quantity: 5, cost: _peso(5))],
        ),
      );
      expect(await demo.db.select(demo.db.syncOutbox).get(), isEmpty);
      await demo.db.close();
    });

    test('another store cannot see or post to these pools', () async {
      final id = await pool(await merch('Kape'));
      await db.customStatement(
        "INSERT INTO stores (id, name, is_demo, created_at_utc, version) VALUES ('other', 'Iba', 0, 1, 1)",
      );
      await db.customStatement(
        "INSERT INTO devices (id, store_id, created_at_utc) VALUES ('dev2', 'other', 1)",
      );
      final other = InventoryRepository(
        db,
        const LocalIdentity(
          storeId: 'other',
          deviceId: 'dev2',
          storeName: 'Iba',
          isDemo: false,
        ),
      );
      expect(await other.getItem(id), isNull);
      expect(await other.items(), isEmpty);
      await expectLater(
        other.post(
          (l) => l.postOpening(
            operationId: 'x',
            lines: [OpeningLine(itemId: id, quantity: 1, cost: _free)],
          ),
        ),
        _inv(InventoryError.notFound),
      );
    });
  });

  group('catalog guards', () {
    test(
      'a product with stock cannot be deleted; at zero its history stays',
      () async {
        final p = await merch('Sabon');
        final id = await pool(p);
        await open(id, 2, _peso(40));
        final detail = (await products.getProduct(p))!;
        await expectLater(
          products.deleteProduct(p, expectedVersion: detail.version),
          _prod(ProductErrorCode.hasStock),
        );
        await inv.post(
          (l) => l.adjust(
            operationId: nextOp(),
            itemId: id,
            quantity: -2,
            reason: AdjustmentReason.loss,
          ),
        );
        await products.deleteProduct(p, expectedVersion: detail.version);
        final item = await (db.select(
          db.inventoryItems,
        )..where((i) => i.id.equals(id))).getSingle();
        expect(item.active, isFalse);
        expect(await count(db.inventoryMovements), 2);
        expect(
          (await db.select(db.inventoryVariantMaps).get()).single.deletedAtUtc,
          isNotNull,
        );
      },
    );

    test('kind, stock policy and base unit lock once a pool exists', () async {
      final p = await merch('Shampoo');
      await pool(p);
      final d = (await products.getProduct(p))!;
      await expectLater(
        products.updateProduct(
          p,
          expectedVersion: d.version,
          input: ProductInput(
            name: d.name,
            sku: d.sku,
            baseUnit: BaseUnit.gram,
            variants: [
              for (final v in d.variants)
                VariantInput(
                  id: v.id,
                  expectedVersion: v.version,
                  label: v.label,
                  baseQuantity: v.baseQuantity,
                  sellingPriceCentavos: v.sellingPriceCentavos,
                ),
            ],
          ),
        ),
        _prod(ProductErrorCode.stockLocked),
      );
    });

    test('the last size of a pool with stock cannot be removed', () async {
      final p = await merch('Candy', sizes: [('1 pc', 1), ('Pack', 10)]);
      final vs = await variants(p);
      final single = await inv.post(
        (l) => l.createProductPool(
          productId: p,
          sizes: [(variantId: vs[1], perUnit: 1)],
          label: 'pack',
        ),
      );
      await open(single, 3, _peso(30));
      final d = (await products.getProduct(p))!;
      final keep = d.variants.firstWhere((v) => v.id == vs[0]);
      await expectLater(
        products.updateProduct(
          p,
          expectedVersion: d.version,
          input: ProductInput(
            name: d.name,
            sku: d.sku,
            baseUnit: BaseUnit.piece,
            variants: [
              VariantInput(
                id: keep.id,
                expectedVersion: keep.version,
                label: keep.label,
                baseQuantity: keep.baseQuantity,
                sellingPriceCentavos: keep.sellingPriceCentavos,
              ),
            ],
          ),
        ),
        _prod(ProductErrorCode.hasStock),
      );
    });
  });
}
