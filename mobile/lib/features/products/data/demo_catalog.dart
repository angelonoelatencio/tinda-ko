import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/identity/local_identity.dart';
import '../domain/product_models.dart';
import 'product_repository.dart';

/// DEMO ONLY. Illustrative prices for testing, not market quotations.
///
/// Seeded only into the separate demo database (see `DatabaseProfile`), never
/// into a real store, and never written to the sync outbox.
const demoCatalog = <NewProduct>[
  NewProduct(
    name: 'Cooking Oil',
    alias: 'Mantika',
    sku: 'OIL-001',
    category: 'Grocery',
    baseUnit: BaseUnit.milliliter,
    variants: [
      NewVariant(
        label: '100 mL',
        baseQuantity: 100,
        sellingPriceCentavos: 1000,
      ),
      NewVariant(
        label: '250 mL',
        baseQuantity: 250,
        sellingPriceCentavos: 2300,
      ),
      NewVariant(
        label: '500 mL',
        baseQuantity: 500,
        sellingPriceCentavos: 4500,
      ),
    ],
  ),
  NewProduct(
    name: 'Rice',
    alias: 'Bigas',
    sku: 'RICE-001',
    category: 'Grocery',
    baseUnit: BaseUnit.gram,
    variants: [
      NewVariant(label: '1 kg', baseQuantity: 1000, sellingPriceCentavos: 5500),
    ],
  ),
  NewProduct(
    name: 'Egg',
    alias: 'Itlog',
    sku: 'EGG-001',
    category: 'Grocery',
    baseUnit: BaseUnit.piece,
    variants: [
      NewVariant(label: '1 pc', baseQuantity: 1, sellingPriceCentavos: 900),
    ],
  ),
  NewProduct(
    name: 'Pancit Canton',
    alias: 'Noodles',
    sku: 'NOODLE-001',
    category: 'Grocery',
    baseUnit: BaseUnit.piece,
    variants: [
      NewVariant(
        label: '1 pack',
        baseQuantity: 1,
        sellingPriceCentavos: 1500,
        // Synthetic lookup string, not a real retail barcode.
        barcode: 'DEMO-NOODLE-001',
      ),
    ],
  ),
];

class DemoCatalogSeeder {
  DemoCatalogSeeder(this._db, this._identity, this._repository);

  final AppDatabase _db;
  final LocalIdentity _identity;
  final ProductRepository _repository;

  /// Idempotent: products whose SKU already exists are skipped.
  /// Returns the number of products inserted.
  Future<int> seed() async {
    if (!_identity.isDemo) {
      throw StateError('Demo catalog can only be seeded into a demo store.');
    }

    var inserted = 0;
    for (final product in demoCatalog) {
      final exists =
          await (_db.selectOnly(_db.products)
                ..addColumns([_db.products.id])
                ..where(
                  _db.products.storeId.equals(_identity.storeId) &
                      _db.products.sku.equals(product.sku),
                ))
              .getSingleOrNull();
      if (exists != null) continue;

      await _repository.createProduct(product, enqueueSync: false);
      inserted++;
    }
    return inserted;
  }
}
