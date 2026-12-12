import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:tindako/core/database/app_database.dart';
import 'package:tindako/core/database/database_profile.dart';
import 'package:tindako/core/identity/local_identity.dart';
import 'package:tindako/core/session/data_paths.dart';
import 'package:tindako/core/session/restore_journal.dart';
import 'package:tindako/features/backup/data/backup_service.dart';
import 'package:tindako/features/catalog/data/addon_repository.dart';
import 'package:tindako/features/catalog/data/deposit_repository.dart';
import 'package:tindako/features/catalog/data/favorites_repository.dart';
import 'package:tindako/features/catalog/data/unit_repository.dart';
import 'package:tindako/features/catalog/domain/addons.dart';
import 'package:tindako/features/catalog/domain/catalog_kinds.dart';
import 'package:tindako/features/catalog/domain/deposits.dart';
import 'package:tindako/features/catalog/domain/service_pricing.dart';
import 'package:tindako/features/catalog/domain/units.dart';
import 'package:tindako/features/financial/data/financial_repository.dart';
import 'package:tindako/features/financial/domain/fees.dart';
import 'package:tindako/features/inventory/data/inventory_repository.dart';
import 'package:tindako/features/inventory/domain/inventory_models.dart';
import 'package:tindako/features/products/data/category_repository.dart';
import 'package:tindako/features/products/data/photo_storage.dart';
import 'package:tindako/features/products/data/product_repository.dart';
import 'package:tindako/features/products/domain/product_models.dart';
import 'package:tindako/features/settings/data/settings_repository.dart';
import 'package:tindako/features/settings/domain/app_preferences.dart';

final _jpeg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 9, 8, 7, 6, 5]);

Matcher _backupError(BackupError c) =>
    throwsA(isA<BackupException>().having((e) => e.code, 'code', c));

/// Writes a STORED zip from raw entries (lets tests craft bad archives).
File _zip(Directory dir, List<(String, List<int>)> entries, {int level = 0}) {
  final f = File(p.join(dir.path, 'crafted-${entries.length}-$level.zip'));
  final enc = ZipFileEncoder()..create(f.path, level: level);
  for (final (name, bytes) in entries) {
    enc.addArchiveFile(
      ArchiveFile.bytes(name, bytes)
        ..compression = level == 0
            ? CompressionType.none
            : CompressionType.deflate,
    );
  }
  enc.closeSync();
  return f;
}

Map<String, List<int>> _entries(File zip) {
  final a = ZipDecoder().decodeBytes(zip.readAsBytesSync());
  return {for (final f in a.files) f.name: f.content};
}

String _sha(List<int> b) => sha256.convert(b).toString();

class _Env {
  _Env(this.root, {this.profile = DatabaseProfile.store});
  final Directory root;
  final DatabaseProfile profile;
  late final DataPaths paths = DataPaths(
    documentsDir: Directory(p.join(root.path, 'docs')),
    profile: profile,
  );
  late AppDatabase db;
  late LocalIdentity identity;
  late PhotoStorage photos;
  late DriftProductRepository repo;

  Future<void> open() async {
    await paths.documentsDir.create(recursive: true);
    db = AppDatabase(NativeDatabase(paths.databaseFile));
    identity = await IdentityService(
      db,
    ).ensureInitialized(defaultStoreName: 'Tindahan', isDemo: profile.isDemo);
    photos = PhotoStorage(paths.photosDir, decodeCheck: (_) async => true);
    repo = DriftProductRepository(db, identity, photos: photos);
  }

  BackupService service() =>
      BackupService(paths: paths, profile: profile, identity: identity);

  Future<String> addProduct(String name, {bool photo = false}) async {
    final staged = photo
        ? await photos.stage(
            _jpeg,
            id: '00000000-0000-4000-8000-${name.hashCode.abs().toString().padLeft(12, '0').substring(0, 12)}',
          )
        : null;
    return repo.createProduct(
      ProductInput(
        name: name,
        sku: name.toUpperCase(),
        baseUnit: BaseUnit.piece,
        variants: const [
          VariantInput(
            label: '1 pc',
            baseQuantity: 1,
            sellingPriceCentavos: 900,
          ),
        ],
      ),
      photo: staged,
    );
  }

  Future<List<Map<String, Object?>>> rows(String sql) async =>
      (await db.customSelect(sql).get()).map((r) => r.data).toList();
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory tmp;
  late _Env env;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('tk_backup');
    env = _Env(tmp);
    await env.open();
  });
  tearDown(() async {
    await env.db.close();
    await tmp.delete(recursive: true);
  });

  test('round trip restores DB, photos, settings, IDs and outbox', () async {
    final cat = await DriftCategoryRepository(
      env.db,
      env.identity,
    ).createCategory('Grocery');
    final oil = await env.addProduct('Oil', photo: true);
    await env.addProduct('Egg');
    await SettingsRepository(
      env.db,
      env.identity.storeId,
    ).setLocale(AppLanguage.english);
    final outboxBefore = await env.rows(
      'SELECT * FROM sync_outbox ORDER BY sequence',
    );
    final productsBefore = await env.rows('SELECT * FROM products ORDER BY id');

    final service = env.service();
    final archive = await service.createArchive(env.db);
    final entries = _entries(archive);
    expect(entries.keys.toSet(), {
      'manifest.json',
      'database.sqlite',
      'photos/${(await env.repo.getProduct(oil))!.photo!.relativePath}',
    });
    final manifest = BackupManifest.parse(
      utf8.decode(entries['manifest.json']!),
    );
    expect(manifest.storeId, env.identity.storeId);
    expect(manifest.profile, 'store');
    expect(manifest.schemaVersion, AppDatabase.currentSchemaVersion);
    expect(manifest.productCount, 2);
    expect(manifest.pendingOutboxCount, outboxBefore.length);
    final zipIn = InputFileStream(archive.path);
    final zipDir = ZipDirectory()..read(zipIn);
    expect(
      zipDir.fileHeaders.every((h) => h.compressionMethod == 0),
      isTrue,
      reason: 'all entries stored, none compressed',
    );
    await zipIn.close();

    // Change live data after the backup.
    await env.addProduct('Sardinas');
    await env.repo.deleteProduct(oil, expectedVersion: 1);
    await DriftCategoryRepository(
      env.db,
      env.identity,
    ).deleteCategory(cat, expectedVersion: 1);

    final candidate = await service.prepareRestore(archive.openRead());
    await service.discardStaging(archive);
    expect(candidate.manifest.createdAtUtc, manifest.createdAtUtc);

    await env.db.close();
    final journal = RestoreJournal(env.paths);
    await journal.swapIn(
      stagedDb: candidate.databaseFile,
      stagedPhotos: candidate.photosDir,
    );
    env.db = AppDatabase(NativeDatabase(env.paths.databaseFile));
    expect(
      await env.rows('SELECT * FROM sync_outbox ORDER BY sequence'),
      outboxBefore,
      reason: 'pending operations restored as-is, none added',
    );
    expect(
      await env.rows('SELECT * FROM products ORDER BY id'),
      productsBefore,
    );
    expect(await env.rows('SELECT locale FROM app_settings'), [
      {'locale': 'en'},
    ]);
    await journal.commit();
    await service.discard(candidate);
    final photo = (await DriftProductRepository(
      env.db,
      env.identity,
    ).getProduct(oil))!.photo!;
    expect(env.photos.fileFor(photo.relativePath).readAsBytesSync(), _jpeg);
    expect(env.paths.previousGeneration.existsSync(), isFalse);
    expect(env.paths.restoreJournal.existsSync(), isFalse);
  });

  test('round trip keeps v3 catalog configuration and its outbox', () async {
    final storeId = env.identity.storeId;
    final paluto = await env.repo.createProduct(
      ProductInput(
        name: 'Paluto',
        sku: 'PALUTO',
        baseUnit: BaseUnit.piece,
        kind: SellableKind.service,
        variants: const [
          VariantInput(
            label: 'Luto',
            baseQuantity: 1,
            sellingPriceCentavos: 500,
            pricing: ServicePricingConfig(mode: ServicePricingMode.fixed),
          ),
        ],
      ),
    );
    final canton = await env.addProduct('Canton');
    final palutoVariant = (await env.repo.getProduct(paluto))!.variants.single;
    final cantonVariant = (await env.repo.getProduct(canton))!.variants.single;
    await AddonRepository(env.db, env.identity).createLink(
      AddonRule(parentProductId: canton, addonVariantId: palutoVariant.id),
    );
    await DepositRepository(env.db, env.identity).save(
      DepositRule(
        variantId: cantonVariant.id,
        containerLabel: 'Bote',
        depositCentavos: 500,
      ),
    );
    await FavoritesRepository(env.db, env.identity).toggle(cantonVariant.id);
    await UnitRepository(
      env.db,
      env.identity,
    ).createUnit(label: 'Tasa', dimension: UnitDimension.count, factor: 1);
    await FinancialRepository(env.db, env.identity).createService(
      providerLabel: 'Sample wallet',
      direction: FinancialDirection.cashIn,
      collection: FeeCollection.added,
      tiers: const [
        FeeTier(lowerCentavos: 100, mode: FeeMode.fixed, fixedCentavos: 1000),
      ],
    );
    const tables = [
      'unit_definitions',
      'service_pricing',
      'addon_links',
      'deposit_rules',
      'favorites',
      'financial_services',
      'fee_tiers',
      'sync_outbox',
    ];
    final before = {
      for (final t in tables)
        t: await env.rows('SELECT * FROM $t ORDER BY rowid'),
    };
    expect(before['addon_links'], hasLength(1));
    expect(
      before['sync_outbox']!.map((r) => r['entity_type']).toSet(),
      containsAll([
        'service_pricing',
        'addon_link',
        'deposit_rule',
        'favorite',
        'unit_definition',
        'financial_service',
        'fee_tier',
      ]),
    );

    final service = env.service();
    final archive = await service.createArchive(env.db);
    // Change live data after the backup.
    await FavoritesRepository(env.db, env.identity).toggle(cantonVariant.id);

    final candidate = await service.prepareRestore(archive.openRead());
    await service.discardStaging(archive);
    await env.db.close();
    final journal = RestoreJournal(env.paths);
    await journal.swapIn(
      stagedDb: candidate.databaseFile,
      stagedPhotos: candidate.photosDir,
    );
    env.db = AppDatabase(NativeDatabase(env.paths.databaseFile));
    for (final t in tables) {
      expect(
        await env.rows('SELECT * FROM $t ORDER BY rowid'),
        before[t],
        reason: '$t restored as-is',
      );
    }
    expect(
      (await env.rows('SELECT DISTINCT store_id FROM favorites'))
          .single['store_id'],
      storeId,
    );
    await journal.commit();
    await service.discard(candidate);
  });

  test('round trip keeps the v5 inventory ledger, links and outbox', () async {
    final inv = InventoryRepository(env.db, env.identity);
    final soda = await env.addProduct('Soda');
    final sodaVariant = (await env.repo.getProduct(soda))!.variants.single.id;
    final pool = await inv.post(
      (l) => l.createProductPool(
        productId: soda,
        sizes: [(variantId: sodaVariant, perUnit: 1)],
        threshold: 6,
      ),
    );
    final empties = await inv.post(
      (l) => l.createSupplyItem(
        kind: InventoryItemKind.container,
        label: 'Bote',
        dimension: StockDimension.count,
      ),
    );
    final paper = await inv.post(
      (l) => l.createSupplyItem(
        kind: InventoryItemKind.supply,
        label: 'Papel',
        dimension: StockDimension.count,
      ),
    );
    await inv.post(
      (l) => l.linkContainer(variantId: sodaVariant, containerItemId: empties),
    );
    await inv.post(
      (l) => l.postOpening(
        operationId: 'o1',
        lines: [
          OpeningLine(
            itemId: pool,
            quantity: 10,
            cost: const EnteredCost.known(15000),
          ),
          OpeningLine(
            itemId: empties,
            quantity: 12,
            cost: const EnteredCost.unknown(),
          ),
          OpeningLine(
            itemId: paper,
            quantity: 100,
            cost: const EnteredCost.known(9000),
          ),
        ],
      ),
    );
    await inv.post(
      (l) => l.exchangeContainers(
        operationId: 'x1',
        fullReceived: [
          ReceiptLine(
            itemId: pool,
            quantity: 12,
            cost: const EnteredCost.known(18000),
            variantId: sodaVariant,
          ),
        ],
        emptiesReturned: [IssueLine(itemId: empties, quantity: 12)],
      ),
    );
    final dmg = await inv.post(
      (l) => l.adjust(
        operationId: 'a1',
        itemId: paper,
        quantity: -5,
        reason: AdjustmentReason.damage,
      ),
    );
    await inv.post(
      (l) => l.reverse(operationId: 'r1', documentId: dmg.documentId),
    );
    const tables = [
      'inventory_items',
      'inventory_variant_maps',
      'inventory_balances',
      'inventory_documents',
      'inventory_movements',
      'inventory_container_links',
      'sync_outbox',
    ];
    final before = {
      for (final t in tables)
        t: await env.rows('SELECT * FROM $t ORDER BY rowid'),
    };
    final service = env.service();
    final archive = await service.createArchive(env.db);
    await inv.post(
      (l) => l.adjust(
        operationId: 'after-backup',
        itemId: pool,
        quantity: -1,
        reason: AdjustmentReason.loss,
      ),
    );
    final candidate = await service.prepareRestore(archive.openRead());
    await service.discardStaging(archive);
    await env.db.close();
    final journal = RestoreJournal(env.paths);
    await journal.swapIn(
      stagedDb: candidate.databaseFile,
      stagedPhotos: candidate.photosDir,
    );
    env.db = AppDatabase(NativeDatabase(env.paths.databaseFile));
    for (final t in tables) {
      expect(
        await env.rows('SELECT * FROM $t ORDER BY rowid'),
        before[t],
        reason: '$t restored as-is',
      );
    }
    expect(
      await InventoryRepository(env.db, env.identity).reconcile(),
      isEmpty,
    );
    await journal.commit();
    await service.discard(candidate);
  });

  test('snapshot is consistent in WAL mode (latest commit included)', () async {
    await env.db.customStatement('PRAGMA journal_mode = WAL');
    await env.addProduct('Committed');
    final archive = await env.service().createArchive(env.db);
    final dbBytes = _entries(archive)['database.sqlite']!;
    final copy = File(p.join(tmp.path, 'snap.sqlite'))
      ..writeAsBytesSync(dbBytes);
    final raw = sqlite.sqlite3.open(copy.path);
    expect(raw.select('SELECT name FROM products').single['name'], 'Committed');
    expect(raw.select('PRAGMA journal_mode').single.values.single, 'delete');
    raw.close();
  });

  group('restore rejects', () {
    late File good;
    late Map<String, List<int>> parts;
    setUp(() async {
      await env.addProduct('Oil', photo: true);
      good = await env.service().createArchive(env.db);
      parts = _entries(good);
    });

    Future<void> rejects(File f, BackupError code) async {
      await expectLater(
        env.service().prepareRestore(f.openRead()),
        _backupError(code),
      );
      // Staging is always cleaned up.
      final leftovers = env.paths.stagingRoot.listSync().where(
        (e) => e.path.contains('restore-'),
      );
      expect(leftovers, isEmpty);
    }

    test('truncated or non-zip files', () async {
      final bytes = good.readAsBytesSync();
      await rejects(
        File(p.join(tmp.path, 'trunc.zip'))
          ..writeAsBytesSync(bytes.sublist(0, bytes.length ~/ 2)),
        BackupError.notAnArchive,
      );
      await rejects(
        File(p.join(tmp.path, 'text.zip'))..writeAsStringSync('hello'),
        BackupError.notAnArchive,
      );
    });

    test('tampered content (checksum mismatch)', () async {
      final db = List<int>.of(parts['database.sqlite']!);
      db[db.length - 1] ^= 0xFF;
      await rejects(
        _zip(tmp, [
          ('manifest.json', parts['manifest.json']!),
          ('database.sqlite', db),
        ]),
        BackupError.checksumMismatch,
      );
    });

    test(
      'path traversal, absolute, unexpected and compressed entries',
      () async {
        for (final (name, code) in [
          ('../evil.sqlite', BackupError.unsafeEntry),
          ('/abs/x', BackupError.unsafeEntry),
          (r'photos\..\x.jpg', BackupError.unsafeEntry),
          ('photos/not-a-uuid.jpg', BackupError.unexpectedEntry),
          ('run.sh', BackupError.unexpectedEntry),
        ]) {
          await rejects(
            _zip(tmp, [
              ('manifest.json', parts['manifest.json']!),
              ('database.sqlite', parts['database.sqlite']!),
              (name, [1, 2, 3]),
            ]),
            code,
          );
        }
        await rejects(
          _zip(tmp, [
            ('manifest.json', parts['manifest.json']!),
            ('database.sqlite', parts['database.sqlite']!),
          ], level: 6),
          BackupError.compressedEntry,
        );
      },
    );

    test('missing manifest or database', () async {
      await rejects(
        _zip(tmp, [('database.sqlite', parts['database.sqlite']!)]),
        BackupError.missingEntry,
      );
    });

    test('newer schema version', () async {
      final m = jsonDecode(utf8.decode(parts['manifest.json']!)) as Map;
      m['schemaVersion'] = 99;
      final others = parts.entries.where((e) => e.key != 'manifest.json');
      await rejects(
        _zip(tmp, [
          ('manifest.json', utf8.encode(jsonEncode(m))),
          for (final e in others) (e.key, e.value),
        ]),
        BackupError.newerSchema,
      );
    });

    test('different store, and demo backup into a real store', () async {
      final otherEnv = _Env(Directory(p.join(tmp.path, 'other')));
      await otherEnv.open();
      final foreign = await otherEnv.service().createArchive(otherEnv.db);
      await otherEnv.db.close();
      await rejects(foreign, BackupError.differentStore);

      final demoEnv = _Env(
        Directory(p.join(tmp.path, 'demo')),
        profile: DatabaseProfile.demo,
      );
      await demoEnv.open();
      final demo = await demoEnv.service().createArchive(demoEnv.db);
      await demoEnv.db.close();
      await rejects(demo, BackupError.wrongProfile);
    });

    /// [good] with its database changed by [sql] (checksums updated).
    File withDatabase(String sql) {
      final dbFile = File(p.join(tmp.path, 'edit.sqlite'))
        ..writeAsBytesSync(parts['database.sqlite']!);
      final raw = sqlite.sqlite3.open(dbFile.path)..execute(sql);
      raw.close();
      final bytes = dbFile.readAsBytesSync();
      final m = jsonDecode(utf8.decode(parts['manifest.json']!)) as Map;
      for (final e in (m['entries'] as List).cast<Map>()) {
        if (e['path'] == 'database.sqlite') {
          e['size'] = bytes.length;
          e['sha256'] = _sha(bytes);
        }
      }
      return _zip(tmp, [
        ('manifest.json', utf8.encode(jsonEncode(m))),
        ('database.sqlite', bytes),
        for (final e in parts.entries)
          if (e.key != 'manifest.json' && e.key != 'database.sqlite')
            (e.key, e.value),
      ]);
    }

    test('inventory rows of another store, or a cache that disagrees '
        'with the ledger', () async {
      await rejects(
        withDatabase(
          "INSERT INTO stores (id, name, is_demo, created_at_utc, version) "
          "VALUES ('x', 'Iba', 0, 1, 1); "
          "INSERT INTO inventory_items (id, store_id, item_kind, label, "
          "dimension, reorder_threshold, active, created_at_utc, "
          "updated_at_utc, version) VALUES ('i', 'x', 'supply', 'X', "
          "'count', 0, 1, 1, 1, 1);",
        ),
        BackupError.corruptDatabase,
      );
      final storeId = env.identity.storeId;
      await rejects(
        withDatabase(
          "INSERT INTO inventory_items (id, store_id, item_kind, label, "
          "dimension, reorder_threshold, active, created_at_utc, "
          "updated_at_utc, version) VALUES ('i', '$storeId', 'supply', 'X', "
          "'count', 0, 1, 1, 1, 1); "
          "INSERT INTO inventory_balances (item_id, store_id, quantity, "
          "unknown_cost_quantity, value_centavos, last_sequence, "
          "updated_at_utc, version) VALUES ('i', '$storeId', 5, 0, 100, 0, 1, 1);",
        ),
        BackupError.corruptDatabase,
      );
    });

    test('a manifest that does not list a payload file', () async {
      final m = jsonDecode(utf8.decode(parts['manifest.json']!)) as Map;
      (m['entries'] as List).removeWhere(
        (e) => (e as Map)['path'].toString().startsWith('photos/'),
      );
      final others = parts.entries.where((e) => e.key != 'manifest.json');
      await rejects(
        _zip(tmp, [
          ('manifest.json', utf8.encode(jsonEncode(m))),
          for (final e in others) (e.key, e.value),
        ]),
        BackupError.unexpectedEntry,
      );
    });

    test('cancelled/failed read leaves live data and no staging', () async {
      Stream<List<int>> broken() async* {
        yield good.readAsBytesSync().sublist(0, 100);
        throw const FileSystemException('cancelled');
      }

      await expectLater(
        env.service().prepareRestore(broken()),
        throwsA(isA<FileSystemException>()),
      );
      expect(
        env.paths.stagingRoot.listSync().where(
          (e) => e.path.contains('restore-'),
        ),
        isEmpty,
      );
      expect(await env.rows('SELECT name FROM products'), [
        {'name': 'Oil'},
      ]);
    });
  });

  test('older (v1) snapshot is migrated in staging before swap', () async {
    // Build a v1 database for this same store from the committed fixture.
    final v1 = File(p.join(tmp.path, 'v1.sqlite'));
    final raw = sqlite.sqlite3.open(v1.path)
      ..execute(File('test/fixtures/v1_fixture.sql').readAsStringSync());
    final fixtureStore =
        raw.select('SELECT id FROM stores').single['id'] as String;
    raw
      ..execute(
        "UPDATE stores SET id = '${env.identity.storeId}'; "
        "UPDATE devices SET store_id = '${env.identity.storeId}'; "
        "UPDATE app_settings SET store_id = '${env.identity.storeId}'; "
        "UPDATE products SET store_id = '${env.identity.storeId}'; "
        "UPDATE product_variants SET store_id = '${env.identity.storeId}'; "
        "UPDATE sync_outbox SET store_id = '${env.identity.storeId}';",
      )
      ..close();
    expect(fixtureStore, isNot(env.identity.storeId));
    final bytes = v1.readAsBytesSync();
    final manifest = {
      'format': 'tindako-backup',
      'formatVersion': 1,
      'schemaVersion': 1,
      'createdAtUtc': 1,
      'storeId': env.identity.storeId,
      'storeName': 'Aking Tindahan',
      'deviceId': 'x',
      'profile': 'store',
      'appVersion': '0.1.0',
      'productCount': 3,
      'pendingOutboxCount': 9,
      'missingPhotos': <String>[],
      'entries': [
        {
          'path': 'database.sqlite',
          'size': bytes.length,
          'sha256': _sha(bytes),
        },
      ],
    };
    // FK off during the raw id rewrite above; the staged check validates.
    final candidate = await env.service().prepareRestore(
      _zip(tmp, [
        ('manifest.json', utf8.encode(jsonEncode(manifest))),
        ('database.sqlite', bytes),
      ]).openRead(),
    );
    final staged = sqlite.sqlite3.open(candidate.databaseFile.path);
    expect(
      staged.select('PRAGMA user_version').single.values.single,
      AppDatabase.currentSchemaVersion,
    );
    expect(
      staged.select('SELECT COUNT(*) FROM sync_outbox').single.values.single,
      9,
    );
    staged.close();
    await env.service().discard(candidate);
  });

  group('swap failure and interruption', () {
    Future<RestoreCandidate> candidate() async {
      await env.addProduct('InBackup');
      final archive = await env.service().createArchive(env.db);
      final c = await env.service().prepareRestore(archive.openRead());
      await env.addProduct('AfterBackup');
      await env.db.close();
      return c;
    }

    Future<List<String>> liveNames() async {
      final db = AppDatabase(NativeDatabase(env.paths.databaseFile));
      final names = [
        for (final r
            in await db
                .customSelect('SELECT name FROM products ORDER BY name')
                .get())
          r.read<String>('name'),
      ];
      await db.close();
      return names;
    }

    tearDown(() async {
      env.db = AppDatabase(NativeDatabase.memory()); // outer tearDown closes
    });

    test('injected failure during swap rolls back to previous data', () async {
      final c = await candidate();
      await c.databaseFile.delete(); // makes "new in" fail
      final journal = RestoreJournal(env.paths);
      await expectLater(
        journal.swapIn(stagedDb: c.databaseFile, stagedPhotos: c.photosDir),
        throwsA(isA<FileSystemException>()),
      );
      await journal.rollback();
      expect(await liveNames(), ['AfterBackup', 'InBackup']);
      expect(env.paths.restoreJournal.existsSync(), isFalse);
    });

    test('crash after swap, before commit → previous generation', () async {
      final c = await candidate();
      final journal = RestoreJournal(env.paths);
      await journal.swapIn(stagedDb: c.databaseFile, stagedPhotos: c.photosDir);
      expect(await liveNames(), ['InBackup']);
      // App killed here. Next launch:
      expect(
        await RestoreJournal(env.paths).recover(),
        RecoveryOutcome.rolledBack,
      );
      expect(await liveNames(), ['AfterBackup', 'InBackup']);
      expect(env.paths.photosDir.existsSync(), isTrue);
    });

    test('crash midway through "old out" → previous generation', () async {
      final c = await candidate();
      // Reproduce the state after the journal write and the DB move only.
      final journal = RestoreJournal(env.paths);
      await env.paths.maintenanceDir.create(recursive: true);
      env.paths.restoreJournal.writeAsStringSync('{"phase":"swapping"}');
      await env.paths.previousGeneration.create(recursive: true);
      await env.paths.databaseFile.rename(
        p.join(env.paths.previousGeneration.path, 'database.sqlite'),
      );
      expect(env.paths.databaseFile.existsSync(), isFalse);
      expect(await journal.recover(), RecoveryOutcome.rolledBack);
      expect(await liveNames(), ['AfterBackup', 'InBackup']);
      expect(c.stagingDir.existsSync(), isFalse, reason: 'staging cleared');
    });

    test('crash after commit flag → keeps new data, cleans up', () async {
      final c = await candidate();
      final journal = RestoreJournal(env.paths);
      await journal.swapIn(stagedDb: c.databaseFile, stagedPhotos: c.photosDir);
      env.paths.restoreJournal.writeAsStringSync('{"phase":"committed"}');
      expect(await journal.recover(), RecoveryOutcome.finishedCommit);
      expect(await liveNames(), ['InBackup']);
      expect(env.paths.previousGeneration.existsSync(), isFalse);
    });

    group('v5 inventory (Day 3.1)', () {
      late String itemId;
      late int backupOutbox;
      late int afterOutbox;

      /// Backup holds 10 + 12 = 22 pieces; after it, 3 are written off.
      Future<RestoreCandidate> inventoryCandidate() async {
        final inv = InventoryRepository(env.db, env.identity);
        final soda = await env.addProduct('Soda');
        final v = (await env.repo.getProduct(soda))!.variants.single.id;
        itemId = await inv.post(
          (l) => l.createProductPool(
            productId: soda,
            sizes: [(variantId: v, perUnit: 1)],
          ),
        );
        await inv.post(
          (l) => l.postOpening(
            operationId: 'v5-open',
            lines: [
              OpeningLine(
                itemId: itemId,
                quantity: 10,
                cost: const EnteredCost.known(15000),
              ),
            ],
          ),
        );
        await inv.post(
          (l) => l.receive(
            operationId: 'v5-recv',
            lines: [
              ReceiptLine(
                itemId: itemId,
                quantity: 12,
                cost: const EnteredCost.unknown(),
              ),
            ],
          ),
        );
        backupOutbox = (await env.db.select(env.db.syncOutbox).get()).length;
        final archive = await env.service().createArchive(env.db);
        final c = await env.service().prepareRestore(archive.openRead());
        await inv.post(
          (l) => l.adjust(
            operationId: 'v5-damage',
            itemId: itemId,
            quantity: -3,
            reason: AdjustmentReason.damage,
          ),
        );
        afterOutbox = (await env.db.select(env.db.syncOutbox).get()).length;
        expect(afterOutbox, greaterThan(backupOutbox));
        await env.db.close();
        return c;
      }

      /// Opens the live file: schema, balance, reconciliation, outbox.
      Future<({int version, int quantity, int unknown, int moves, int outbox})>
      live() async {
        final db = AppDatabase(NativeDatabase(env.paths.databaseFile));
        try {
          final version =
              (await db.customSelect('PRAGMA user_version').getSingle())
                  .read<int>('user_version');
          final inv = InventoryRepository(db, env.identity);
          expect(await inv.reconcile(), isEmpty, reason: 'ledger = balances');
          final item = (await inv.getItem(itemId))!;
          return (
            version: version,
            quantity: item.balance.quantity,
            unknown: item.balance.unknown,
            moves: (await db.select(db.inventoryMovements).get()).length,
            outbox: (await db.select(db.syncOutbox).get()).length,
          );
        } finally {
          await db.close();
        }
      }

      test('failed swap rolls back to the post-backup ledger', () async {
        final c = await inventoryCandidate();
        await c.databaseFile.delete();
        final journal = RestoreJournal(env.paths);
        await expectLater(
          journal.swapIn(stagedDb: c.databaseFile, stagedPhotos: c.photosDir),
          throwsA(isA<FileSystemException>()),
        );
        await journal.rollback();
        final s = await live();
        expect(s.version, AppDatabase.currentSchemaVersion);
        // Unknown cost is issued in proportion: 12 × 3 ÷ 22 ≈ 2.
        expect((s.quantity, s.unknown, s.moves), (19, 10, 3));
        expect(s.outbox, afterOutbox);
      });

      test(
        'crash after swap, before commit → previous ledger and outbox',
        () async {
          final c = await inventoryCandidate();
          await RestoreJournal(env.paths)
              .swapIn(stagedDb: c.databaseFile, stagedPhotos: c.photosDir);
          // App killed here. Next launch:
          expect(
            await RestoreJournal(env.paths).recover(),
            RecoveryOutcome.rolledBack,
          );
          final s = await live();
          expect(s.version, AppDatabase.currentSchemaVersion);
          // Unknown cost is issued in proportion: 12 × 3 ÷ 22 ≈ 2.
          expect((s.quantity, s.unknown, s.moves), (19, 10, 3));
          expect(s.outbox, afterOutbox, reason: 'pending entries kept');
        },
      );

      test('crash after commit flag → the backup ledger, consistent', () async {
        final c = await inventoryCandidate();
        final journal = RestoreJournal(env.paths);
        await journal.swapIn(
          stagedDb: c.databaseFile,
          stagedPhotos: c.photosDir,
        );
        env.paths.restoreJournal.writeAsStringSync('{"phase":"committed"}');
        expect(await journal.recover(), RecoveryOutcome.finishedCommit);
        final s = await live();
        expect(s.version, AppDatabase.currentSchemaVersion);
        expect((s.quantity, s.unknown, s.moves), (22, 12, 2));
        expect(s.outbox, backupOutbox);
        expect(env.paths.previousGeneration.existsSync(), isFalse);
      });
    });
  });
}
