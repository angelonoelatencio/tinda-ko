import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:tindako/core/database/app_database.dart';
import 'package:tindako/core/database/standard_units.dart';
import 'package:tindako/features/sales/data/sales_integrity.dart';

import '../../generated_migrations/schema.dart';

/// Loads the committed synthetic v1 fixture (written by Day 1 code) into a
/// fresh SQLite file, as an upgraded phone would have it.
File _materializeV1Fixture(Directory dir) {
  final file = File('${dir.path}/v1.sqlite');
  final raw = sqlite.sqlite3.open(file.path);
  raw.execute(File('test/fixtures/v1_fixture.sql').readAsStringSync());
  raw.close();
  return file;
}

Future<List<Map<String, Object?>>> _rows(AppDatabase db, String sql) async =>
    (await db.customSelect(sql).get()).map((r) => r.data).toList();

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory dir;

  setUp(() async => dir = await Directory.systemTemp.createTemp('tk_mig'));
  tearDown(() async => dir.delete(recursive: true));

  group('schema verifier', () {
    final verifier = SchemaVerifier(GeneratedHelper());

    for (final from in [1, 2, 3, 4, 5, 6, 7]) {
      test('v$from → v8 produces exactly the fresh v8 schema', () async {
        final schema = await verifier.schemaAt(from);
        final db = AppDatabase(schema.newConnection());
        await verifier.migrateAndValidate(db, 8);
        await db.close();
      });
    }

    test('fresh install creates v8 directly', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final v = await db.customSelect('PRAGMA user_version').getSingle();
      expect(v.read<int>('user_version'), AppDatabase.currentSchemaVersion);
      await db.close();
    });
  });

  group('v1 fixture upgrade', () {
    test('preserves identity, settings, prices, tombstones and outbox', () async {
      final file = _materializeV1Fixture(dir);
      // Snapshot of v1 data, read before the app touches the file.
      final raw = sqlite.sqlite3.open(file.path);
      List<Map<String, Object?>> q(String sql) =>
          raw.select(sql).map((r) => Map<String, Object?>.of(r)).toList();
      final storesV1 = q('SELECT id, name, is_demo FROM stores');
      final devicesV1 = q('SELECT id, store_id FROM devices');
      final settingsV1 = q('SELECT * FROM app_settings');
      final productsV1 = q(
        'SELECT id, sku, name, alias, category, base_unit, version, '
        'deleted_at_utc FROM products ORDER BY id',
      );
      final variantsV1 = q(
        'SELECT id, product_id, label, base_quantity, selling_price_centavos, '
        'barcode, version FROM product_variants ORDER BY id',
      );
      final outboxV1 = q(
        'SELECT operation_id, entity_id, operation_type, payload_json, status '
        'FROM sync_outbox ORDER BY created_at_utc, rowid',
      );
      raw.close();
      expect(productsV1, hasLength(4));
      expect(outboxV1, hasLength(9));

      final db = AppDatabase(NativeDatabase(file));
      expect(await _rows(db, 'SELECT id, name, is_demo FROM stores'), storesV1);
      expect(await _rows(db, 'SELECT id, store_id FROM devices'), devicesV1);
      final settings = await _rows(
        db,
        'SELECT store_id, locale, text_size_preference, selected_mode '
        'FROM app_settings',
      );
      expect(settings, [
        {
          'store_id': settingsV1.single['store_id'],
          'locale': 'en',
          'text_size_preference': 'large',
          'selected_mode': 'owner',
        },
      ]);
      expect(
        await _rows(
          db,
          'SELECT id, sku, name, alias, category, base_unit, version, '
          'deleted_at_utc FROM products ORDER BY id',
        ),
        productsV1,
        reason: 'IDs, legacy category text and tombstones are kept',
      );
      expect(
        await _rows(
          db,
          'SELECT id, product_id, label, base_quantity, '
          'selling_price_centavos, barcode, version FROM product_variants '
          'ORDER BY id',
        ),
        variantsV1,
      );
      // Unknown cost stays unknown, not zero.
      expect(
        await _rows(
          db,
          'SELECT COUNT(*) AS n FROM product_variants WHERE cost_mode IS NOT '
          'NULL OR unit_cost_centavos IS NOT NULL OR bulk_cost_centavos IS '
          'NOT NULL OR packaging_cost_centavos IS NOT NULL',
        ),
        [
          {'n': 0},
        ],
      );
      // Outbox: same rows, still pending, ordered by original insertion.
      final outbox = await _rows(
        db,
        'SELECT operation_id, entity_id, operation_type, payload_json, '
        'status FROM sync_outbox ORDER BY sequence',
      );
      expect(outbox, outboxV1, reason: 'no events added, none changed');
      expect(
        (await _rows(
          db,
          'SELECT sequence FROM sync_outbox ORDER BY sequence',
        )).map((r) => r['sequence']),
        List.generate(9, (i) => i + 1),
      );
      // Real store from v1 must confirm its name once; no categories made up.
      expect(await _rows(db, 'SELECT setup_completed_at_utc FROM stores'), [
        {'setup_completed_at_utc': null},
      ]);
      expect(await _rows(db, 'SELECT * FROM categories'), isEmpty);
      // Search key built with folding; barcode with leading zero kept.
      final noodle = await _rows(
        db,
        "SELECT search_text FROM products WHERE sku = 'NOODLE-001'",
      );
      expect(noodle.single['search_text'], contains('0048000123456'));
      expect(noodle.single['search_text'], startsWith('pancit canton'));

      expect(await _rows(db, 'PRAGMA foreign_key_check'), isEmpty);
      expect(await _rows(db, 'PRAGMA integrity_check'), [
        {'integrity_check': 'ok'},
      ]);
      expect(
        (await db.customSelect('PRAGMA user_version').getSingle()).read<int>(
          'user_version',
        ),
        AppDatabase.currentSchemaVersion,
      );
      // v3 defaults: deterministic, nothing fabricated.
      expect(
        await _rows(
          db,
          'SELECT DISTINCT kind, stock_policy, charge_class FROM products',
        ),
        [
          {
            'kind': 'merchandise',
            'stock_policy': 'tracked',
            'charge_class': null,
          },
        ],
      );
      final units = await _rows(
        db,
        'SELECT id, code, dimension, factor FROM unit_definitions ORDER BY code',
      );
      expect(units, hasLength(StandardUnits.all.length));
      final storeId = storesV1.single['id']! as String;
      for (final u in units) {
        expect(u['id'], StandardUnits.idFor(storeId, u['code']! as String));
      }
      expect(
        units.firstWhere((u) => u['code'] == 'hour'),
        containsPair('factor', 60),
      );
      for (final table in [
        'service_pricing',
        'addon_links',
        'deposit_rules',
        'favorites',
        'financial_services',
        'fee_tiers',
      ]) {
        expect(await _rows(db, 'SELECT * FROM $table'), isEmpty, reason: table);
      }
      await db.close();

      // Reopening v3 runs no migration and changes nothing.
      final again = AppDatabase(NativeDatabase(file));
      expect(await _rows(again, 'SELECT COUNT(*) AS n FROM sync_outbox'), [
        {'n': 9},
      ]);
      expect(
        jsonDecode(
          (await _rows(
                again,
                'SELECT payload_json FROM sync_outbox ORDER BY sequence LIMIT 1',
              )).single['payload_json']!
              as String,
        ),
        isA<Map<String, dynamic>>(),
      );
      await again.close();
    });

    test('newer schema is refused and the file is left untouched', () async {
      final file = _materializeV1Fixture(dir);
      final raw = sqlite.sqlite3.open(file.path)
        ..execute('PRAGMA user_version = 99');
      raw.close();
      final before = file.readAsBytesSync();
      final db = AppDatabase(NativeDatabase(file));
      await expectLater(
        db.customSelect('SELECT 1').get(),
        throwsA(isA<UnsupportedSchemaException>()),
      );
      await db.close();
      expect(file.readAsBytesSync(), before);
    });

    test('a failing upgrade rolls back and keeps v1 data', () async {
      final file = _materializeV1Fixture(dir);
      // Corrupt precondition: a v2 table name already taken, so the
      // migration fails midway.
      final raw = sqlite.sqlite3.open(file.path)
        ..execute('CREATE TABLE categories (x INTEGER)');
      raw.close();
      final db = AppDatabase(NativeDatabase(file));
      await expectLater(db.customSelect('SELECT 1').get(), throwsA(anything));
      await db.close();

      final check = sqlite.sqlite3.open(file.path);
      expect(check.select('PRAGMA user_version').single.values.single, 1);
      expect(
        check.select('SELECT COUNT(*) FROM products').single.values.single,
        4,
      );
      expect(
        check
            .select(
              "SELECT COUNT(*) FROM pragma_table_info('products') "
              "WHERE name = 'category_id'",
            )
            .single
            .values
            .single,
        0,
        reason: 'partial v2 changes must not remain',
      );
      check.close();
    });

    test(
      'a v2 database (Day 2 build) upgrades to v3 keeping its data',
      () async {
        final schema = await SchemaVerifier(GeneratedHelper()).schemaAt(2);
        const s = '11111111-1111-4111-8111-111111111111';
        schema.rawDatabase.execute('''
INSERT INTO stores (id, name, is_demo, created_at_utc, version, updated_at_utc, setup_completed_at_utc)
  VALUES ('$s', 'Tindahan ni Nena', 0, 1000, 2, 2000, 2000);
INSERT INTO devices (id, store_id, created_at_utc) VALUES ('d1', '$s', 1000);
INSERT INTO app_settings (store_id, locale, text_size_preference, selected_mode, last_backup_at_utc, last_backup_file_name)
  VALUES ('$s', 'fil', 'normal', 'owner', 3000, 'b.zip');
INSERT INTO categories (id, store_id, name, normalized_name, created_at_utc, updated_at_utc, version)
  VALUES ('c1', '$s', 'Inumin', 'inumin', 1000, 1000, 1);
INSERT INTO products (id, store_id, name, alias, sku, category, base_unit, created_at_utc, updated_at_utc, version, deleted_at_utc, category_id, search_text)
  VALUES ('p1', '$s', 'Softdrink', NULL, 'SD-001', NULL, 'piece', 1000, 1000, 1, NULL, 'c1', 'softdrink | sd-001');
INSERT INTO product_variants (id, store_id, product_id, label, base_quantity, selling_price_centavos, barcode, created_at_utc, updated_at_utc, version, cost_mode, unit_cost_centavos, packaging_cost_centavos)
  VALUES ('v1', '$s', 'p1', '1 bote', 1, 1500, '04800016644290', 1000, 1000, 1, 'unit', 1200, 0);
INSERT INTO sync_outbox (operation_id, store_id, device_id, entity_type, entity_id, operation_type, payload_json, payload_version, created_at_utc, sequence)
  VALUES ('o1', '$s', 'd1', 'product', 'p1', 'create', '{}', 2, 1000, 1);
''');
        final db = AppDatabase(schema.newConnection());
        expect(
          (await _rows(
            db,
            'SELECT id, kind, stock_policy, category_id FROM products',
          )).single,
          {
            'id': 'p1',
            'kind': 'merchandise',
            'stock_policy': 'tracked',
            'category_id': 'c1',
          },
        );
        expect(
          (await _rows(
            db,
            'SELECT barcode, unit_cost_centavos FROM product_variants',
          )).single,
          {'barcode': '04800016644290', 'unit_cost_centavos': 1200},
        );
        expect(await _rows(db, 'SELECT operation_id FROM sync_outbox'), [
          {'operation_id': 'o1'},
        ], reason: 'the migration writes no outbox rows');
        expect(
          (await _rows(
            db,
            'SELECT COUNT(*) AS n FROM unit_definitions',
          )).single,
          {'n': StandardUnits.all.length},
        );
        expect(
          (await _rows(
            db,
            'SELECT last_backup_file_name FROM app_settings',
          )).single,
          {'last_backup_file_name': 'b.zip'},
        );
        expect(await _rows(db, 'PRAGMA foreign_key_check'), isEmpty);
        await db.close();
      },
    );

    test('a failing v2 → v3 upgrade rolls back and keeps v2', () async {
      final schema = await SchemaVerifier(GeneratedHelper()).schemaAt(2);
      final file = File('${dir.path}/v2.sqlite');
      schema.rawDatabase
        ..execute('CREATE TABLE favorites (x INTEGER)')
        ..execute("VACUUM INTO '${file.path.replaceAll(r'\', '/')}'");
      final db = AppDatabase(NativeDatabase(file));
      await expectLater(db.customSelect('SELECT 1').get(), throwsA(anything));
      await db.close();

      final check = sqlite.sqlite3.open(file.path);
      expect(check.select('PRAGMA user_version').single.values.single, 2);
      expect(
        check
            .select(
              "SELECT COUNT(*) FROM pragma_table_info('products') "
              "WHERE name = 'kind'",
            )
            .single
            .values
            .single,
        0,
        reason: 'partial v3 changes must not remain',
      );
      check.close();
    });

    test('a v3 database keeps its data and gets scanner defaults', () async {
      final schema = await SchemaVerifier(GeneratedHelper()).schemaAt(3);
      const s = '11111111-1111-4111-8111-111111111111';
      schema.rawDatabase
        ..execute(
          "INSERT INTO stores (id, name, is_demo, created_at_utc, version) "
          "VALUES ('$s', 'Tindahan', 0, 1, 1)",
        )
        ..execute(
          "INSERT INTO app_settings (store_id, locale, text_size_preference, "
          "selected_mode) VALUES ('$s', 'en', 'large', 'owner')",
        );
      final db = AppDatabase(schema.newConnection());
      final row = await db.select(db.appSettings).getSingle();
      expect(row.locale, 'en');
      expect(row.textSizePreference, 'large');
      expect(row.selectedMode, 'owner');
      expect(row.scanSoundEnabled, isTrue);
      expect(row.scanVolume, 80);
      expect(row.scanVibrationEnabled, isTrue);
      expect(await _rows(db, 'PRAGMA foreign_key_check'), isEmpty);
      await db.close();
    });

    test('a v4 database keeps its data and starts with no inventory', () async {
      final schema = await SchemaVerifier(GeneratedHelper()).schemaAt(4);
      const s = '11111111-1111-4111-8111-111111111111';
      schema.rawDatabase.execute('''
INSERT INTO stores (id, name, is_demo, created_at_utc, version) VALUES ('$s', 'Tindahan', 0, 1, 1);
INSERT INTO devices (id, store_id, created_at_utc) VALUES ('d1', '$s', 1);
INSERT INTO app_settings (store_id, locale, text_size_preference, selected_mode, scan_sound_enabled, scan_volume, scan_vibration_enabled)
  VALUES ('$s', 'en', 'large', 'owner', 0, 30, 1);
INSERT INTO products (id, store_id, name, sku, base_unit, created_at_utc, updated_at_utc, version, search_text, kind, stock_policy)
  VALUES ('p1', '$s', 'Softdrink', 'SD-1', 'piece', 1, 1, 3, 'softdrink', 'merchandise', 'tracked');
INSERT INTO product_variants (id, store_id, product_id, label, base_quantity, selling_price_centavos, barcode, created_at_utc, updated_at_utc, version)
  VALUES ('v1', '$s', 'p1', '1 bote', 1, 1500, '0480001', 1, 1, 2);
INSERT INTO sync_outbox (operation_id, store_id, device_id, entity_type, entity_id, operation_type, payload_json, payload_version, created_at_utc, sequence)
  VALUES ('o1', '$s', 'd1', 'product', 'p1', 'create', '{}', 3, 1, 1);
''');
      final db = AppDatabase(schema.newConnection());
      final settings = await db.select(db.appSettings).getSingle();
      expect(
        (settings.locale, settings.scanSoundEnabled, settings.scanVolume),
        ('en', false, 30),
      );
      final p = await db.select(db.products).getSingle();
      expect((p.id, p.version), ('p1', 3));
      final v = await db.select(db.productVariants).getSingle();
      expect((v.barcode, v.version), ('0480001', 2));
      expect(await db.select(db.syncOutbox).get(), hasLength(1));
      // No pool, balance or document is invented: stock is not recorded.
      expect(await db.select(db.inventoryItems).get(), isEmpty);
      expect(await db.select(db.inventoryBalances).get(), isEmpty);
      expect(await db.select(db.inventoryDocuments).get(), isEmpty);
      expect(await _rows(db, 'PRAGMA foreign_key_check'), isEmpty);
      await db.close();
    });

    test('a failing v4 → v5 upgrade rolls back and keeps v4', () async {
      final schema = await SchemaVerifier(GeneratedHelper()).schemaAt(4);
      final file = File('${dir.path}/v4.sqlite');
      schema.rawDatabase
        ..execute('CREATE TABLE inventory_movements (x INTEGER)')
        ..execute("VACUUM INTO '${file.path.replaceAll(r'\', '/')}'");
      final db = AppDatabase(NativeDatabase(file));
      await expectLater(db.customSelect('SELECT 1').get(), throwsA(anything));
      await db.close();
      final check = sqlite.sqlite3.open(file.path);
      expect(check.select('PRAGMA user_version').single.values.single, 4);
      expect(
        check
            .select(
              "SELECT COUNT(*) FROM sqlite_master WHERE name = 'inventory_items'",
            )
            .single
            .values
            .single,
        0,
        reason: 'partial v5 changes must not remain',
      );
      check.close();
    });

    test(
      'a v5 store keeps its stock ledger and outbox, and can sell',
      () async {
        final schema = await SchemaVerifier(GeneratedHelper()).schemaAt(5);
        const s = '11111111-1111-4111-8111-111111111111';
        schema.rawDatabase.execute('''
INSERT INTO stores (id, name, is_demo, created_at_utc, version) VALUES ('$s', 'Tindahan', 0, 1, 1);
INSERT INTO devices (id, store_id, created_at_utc) VALUES ('d1', '$s', 1);
INSERT INTO products (id, store_id, name, sku, base_unit, created_at_utc, updated_at_utc, version, search_text, kind, stock_policy)
  VALUES ('p1', '$s', 'Softdrink', 'SD-1', 'piece', 1, 1, 1, 'softdrink', 'merchandise', 'tracked');
INSERT INTO product_variants (id, store_id, product_id, label, base_quantity, selling_price_centavos, created_at_utc, updated_at_utc, version)
  VALUES ('v1', '$s', 'p1', '1 bote', 1, 1500, 1, 1, 1);
INSERT INTO inventory_items (id, store_id, item_kind, product_id, dimension, initialized_at_utc, created_at_utc, updated_at_utc, version)
  VALUES ('i1', '$s', 'product', 'p1', 'count', 2, 1, 2, 2);
INSERT INTO inventory_documents (id, store_id, device_id, operation_id, payload_hash, doc_type, sequence, posted_at_utc)
  VALUES ('doc1', '$s', 'd1', 'op1', 'h', 'opening', 1, 2);
INSERT INTO inventory_movements (id, store_id, document_id, item_id, line_no, quantity_delta, unknown_cost_delta, value_delta, quantity_after, unknown_after, value_after, sequence, posted_at_utc)
  VALUES ('m1', '$s', 'doc1', 'i1', 0, 24, 0, 24000, 24, 0, 24000, 1, 2);
INSERT INTO inventory_balances (item_id, store_id, quantity, unknown_cost_quantity, value_centavos, last_sequence, updated_at_utc, version)
  VALUES ('i1', '$s', 24, 0, 24000, 1, 2, 2);
INSERT INTO sync_outbox (operation_id, store_id, device_id, entity_type, entity_id, operation_type, payload_json, payload_version, created_at_utc, sequence)
  VALUES ('o1', '$s', 'd1', 'inventory_document', 'doc1', 'create', '{}', 4, 2, 1);
''');
        final db = AppDatabase(schema.newConnection());
        final doc = await db.select(db.inventoryDocuments).getSingle();
        expect((doc.id, doc.docType, doc.sequence), ('doc1', 'opening', 1));
        final m = await db.select(db.inventoryMovements).getSingle();
        expect(
          (m.documentId, m.quantityAfter, m.valueAfter),
          ('doc1', 24, 24000),
        );
        final b = await db.select(db.inventoryBalances).getSingle();
        expect((b.quantity, b.version), (24, 2));
        final o = await db.select(db.syncOutbox).getSingle();
        expect(
          o.payloadVersion,
          4,
          reason: 'pending entries keep their version',
        );
        // New ledger starts empty; no sale is invented.
        expect(await db.select(db.sales).get(), isEmpty);
        expect(await db.select(db.saleDrafts).get(), isEmpty);
        expect(await _rows(db, 'PRAGMA foreign_key_check'), isEmpty);
        // The rebuilt document table now accepts sale documents.
        await db.customStatement(
          "INSERT INTO inventory_documents (id, store_id, device_id, "
          "operation_id, payload_hash, doc_type, sequence, posted_at_utc) "
          "VALUES ('doc2', '$s', 'd1', 'sale/x', 'h', 'sale', 2, 3)",
        );
        expect(
          await _rows(
            db,
            "SELECT name FROM sqlite_master WHERE type = 'index' "
            "AND tbl_name = 'inventory_documents' AND name NOT LIKE 'sqlite_%' "
            'ORDER BY name',
          ),
          isNotEmpty,
          reason: 'indexes re-created with the rebuilt table',
        );
        await db.close();
      },
    );

    test('a failing v5 → v6 upgrade rolls back and keeps v5', () async {
      final schema = await SchemaVerifier(GeneratedHelper()).schemaAt(5);
      final file = File('${dir.path}/v5.sqlite');
      schema.rawDatabase
        ..execute('CREATE TABLE sale_payments (x INTEGER)')
        ..execute("VACUUM INTO '${file.path.replaceAll(r'\', '/')}'");
      final db = AppDatabase(NativeDatabase(file));
      await expectLater(db.customSelect('SELECT 1').get(), throwsA(anything));
      await db.close();
      final check = sqlite.sqlite3.open(file.path);
      expect(check.select('PRAGMA user_version').single.values.single, 5);
      expect(
        check
            .select("SELECT COUNT(*) FROM sqlite_master WHERE name = 'sales'")
            .single
            .values
            .single,
        0,
        reason: 'partial v6 changes must not remain',
      );
      expect(
        check
            .select(
              "SELECT sql FROM sqlite_master WHERE name = 'inventory_documents'",
            )
            .single
            .values
            .single
            .toString(),
        isNot(contains("'sale'")),
        reason: 'the rebuilt table is rolled back too',
      );
      check.close();
    });

    const v6Store = '22222222-2222-4222-8222-222222222222';
    const v6Fixture =
        '''
INSERT INTO stores (id, name, is_demo, created_at_utc, version) VALUES ('$v6Store', 'Tindahan', 0, 1, 1);
INSERT INTO devices (id, store_id, created_at_utc) VALUES ('d1', '$v6Store', 1);
INSERT INTO products (id, store_id, name, sku, base_unit, created_at_utc, updated_at_utc, version, search_text, kind, stock_policy)
  VALUES ('p1', '$v6Store', 'Softdrink', 'SD-1', 'piece', 1, 1, 1, 'softdrink', 'merchandise', 'tracked');
INSERT INTO product_variants (id, store_id, product_id, label, base_quantity, selling_price_centavos, created_at_utc, updated_at_utc, version)
  VALUES ('v1', '$v6Store', 'p1', '1 bote', 1, 1500, 1, 1, 1);
INSERT INTO inventory_items (id, store_id, item_kind, product_id, dimension, initialized_at_utc, created_at_utc, updated_at_utc, version)
  VALUES ('i1', '$v6Store', 'product', 'p1', 'count', 2, 1, 2, 2);
INSERT INTO inventory_items (id, store_id, item_kind, label, dimension, initialized_at_utc, created_at_utc, updated_at_utc, version)
  VALUES ('i2', '$v6Store', 'container', 'Bote 8oz', 'count', 2, 1, 2, 2);
INSERT INTO inventory_documents (id, store_id, device_id, operation_id, payload_hash, doc_type, sequence, posted_at_utc)
  VALUES ('doc1', '$v6Store', 'd1', 'op1', 'h1', 'opening', 1, 2),
         ('doc2', '$v6Store', 'd1', 'sale/op2', 'h2', 'sale', 2, 3),
         ('doc3', '$v6Store', 'd1', 'refund/op3', 'h3', 'deposit_refund', 3, 4);
INSERT INTO inventory_documents (id, store_id, device_id, operation_id, payload_hash, doc_type, reverses_document_id, sequence, posted_at_utc)
  VALUES ('doc4', '$v6Store', 'd1', 'reverse-refund/op4', 'h4', 'reversal', 'doc3', 4, 5);
INSERT INTO inventory_movements (id, store_id, document_id, item_id, line_no, quantity_delta, unknown_cost_delta, value_delta, quantity_after, unknown_after, value_after, sequence, posted_at_utc)
  VALUES ('m1', '$v6Store', 'doc1', 'i1', 1, 24, 0, 24000, 24, 0, 24000, 1, 2),
         ('m2', '$v6Store', 'doc2', 'i1', 1, -2, 0, -2000, 22, 0, 22000, 2, 3),
         ('m3', '$v6Store', 'doc3', 'i2', 1, 1, 1, 0, 1, 1, 0, 3, 4),
         ('m4', '$v6Store', 'doc4', 'i2', 1, -1, -1, 0, 0, 0, 0, 4, 5);
INSERT INTO inventory_balances (item_id, store_id, quantity, unknown_cost_quantity, value_centavos, last_sequence, updated_at_utc, version)
  VALUES ('i1', '$v6Store', 22, 0, 22000, 2, 3, 3), ('i2', '$v6Store', 0, 0, 0, 4, 5, 3);
INSERT INTO sales (id, store_id, device_id, operation_id, payload_hash, receipt_number, business_date, posted_at_utc, merchandise_centavos, service_centavos, charge_centavos, deposit_centavos, total_centavos, payment_method, line_count, cost_known_centavos, cost_incomplete, inventory_document_id)
  VALUES ('s1', '$v6Store', 'd1', 'op2', 'hs', 1, '2026-12-01', 3, 3000, 0, 0, 1000, 4000, 'cash', 1, 2000, 0, 'doc2');
INSERT INTO sale_lines (id, store_id, sale_id, line_no, role, variant_id, product_id, product_name, variant_label, sku, kind, quantity, unit_price_centavos, amount_centavos, container_item_id, container_label, deposit_rate_centavos, containers_required, empties_accepted, containers_charged, deposit_centavos, cost_known_centavos, cost_recorded)
  VALUES ('l1', '$v6Store', 's1', 1, 'item', 'v1', 'p1', 'Softdrink', '1 bote', 'SD-1', 'merchandise', 2, 1500, 3000, 'i2', 'Bote 8oz', 500, 2, 0, 2, 1000, 2000, 1);
INSERT INTO deposit_refunds (id, store_id, device_id, operation_id, payload_hash, sale_id, sale_line_id, containers, rate_centavos, amount_centavos, payment_method, business_date, posted_at_utc, inventory_document_id)
  VALUES ('rf1', '$v6Store', 'd1', 'op3', 'hr', 's1', 'l1', 1, 500, 500, 'cash', '2026-12-02', 4, 'doc3');
INSERT INTO sale_reversals (id, store_id, device_id, operation_id, payload_hash, refund_id, reason, merchandise_centavos, service_centavos, charge_centavos, deposit_centavos, total_centavos, payment_method, business_date, posted_at_utc, inventory_document_id)
  VALUES ('rv1', '$v6Store', 'd1', 'op4', 'hv', 'rf1', 'Mali', 0, 0, 0, 500, 500, 'cash', '2026-12-02', 5, 'doc4');
INSERT INTO sale_payments (id, store_id, sale_id, kind, refund_id, reversal_id, method, tendered_centavos, change_centavos, net_centavos, business_date, posted_at_utc)
  VALUES ('py1', '$v6Store', 's1', 'sale', NULL, NULL, 'cash', 5000, 1000, 4000, '2026-12-01', 3),
         ('py2', '$v6Store', 's1', 'deposit_refund', 'rf1', NULL, 'cash', NULL, NULL, -500, '2026-12-02', 4),
         ('py3', '$v6Store', 's1', 'refund_reversal', NULL, 'rv1', 'cash', NULL, NULL, 500, '2026-12-02', 5);
INSERT INTO deposit_events (id, store_id, sale_id, sale_line_id, kind, refund_id, reversal_id, containers, amount_centavos, business_date, posted_at_utc)
  VALUES ('e1', '$v6Store', 's1', 'l1', 'collected', NULL, NULL, 2, 1000, '2026-12-01', 3),
         ('e2', '$v6Store', 's1', 'l1', 'refunded', 'rf1', NULL, -1, -500, '2026-12-02', 4),
         ('e3', '$v6Store', 's1', 'l1', 'refund_reversed', NULL, 'rv1', 1, 500, '2026-12-02', 5);
INSERT INTO sale_drafts (id, store_id, operation_id, status, lines_json, created_at_utc, updated_at_utc)
  VALUES ('dr1', '$v6Store', 'op9', 'open', '[{"v":"v1","q":1}]', 6, 6);
INSERT INTO sync_outbox (operation_id, store_id, device_id, entity_type, entity_id, operation_type, payload_json, payload_version, created_at_utc, sequence)
  VALUES ('o1', '$v6Store', 'd1', 'sale', 's1', 'create', '{"id":"s1","totalCentavos":4000}', 5, 3, 1),
         ('o2', '$v6Store', 'd1', 'inventory_document', 'doc1', 'create', '{"id":"doc1"}', 4, 2, 2);
''';
    const v6Tables = [
      'inventory_documents',
      'inventory_movements',
      'inventory_balances',
      'sales',
      'sale_lines',
      'deposit_refunds',
      'sale_reversals',
      'sale_payments',
      'deposit_events',
      'sale_drafts',
      'sync_outbox',
    ];

    test(
      'a v6 store keeps every sale, refund, draft and pending outbox entry',
      () async {
        final schema = await SchemaVerifier(GeneratedHelper()).schemaAt(6);
        schema.rawDatabase.execute(v6Fixture);
        final before = {
          for (final t in v6Tables)
            t: schema.rawDatabase
                .select('SELECT * FROM $t ORDER BY rowid')
                .map((r) => Map<String, Object?>.from(r))
                .toList(),
        };
        final db = AppDatabase(schema.newConnection());
        for (final t in v6Tables) {
          final after = [
            for (final r in await _rows(db, 'SELECT * FROM $t ORDER BY rowid'))
              Map<String, Object?>.from(r)
                ..remove('return_id')
                ..remove('customer_id')
                ..remove('credit_centavos')
                ..remove('paid_refund_centavos')
                ..remove('repayment_refund_centavos')
                ..remove('credit_cancelled_centavos'),
          ];
          expect(after, before[t], reason: '$t is copied unchanged');
        }
        final ret = await _rows(
          db,
          'SELECT return_id FROM sale_payments UNION ALL '
          'SELECT return_id FROM deposit_events',
        );
        expect(ret.every((r) => r['return_id'] == null), isTrue);
        final v = await db.customSelect('PRAGMA user_version').getSingle();
        expect(v.read<int>('user_version'), AppDatabase.currentSchemaVersion);
        for (final t in [
          'sale_returns',
          'sale_return_lines',
          'deposit_opening_batches',
          'deposit_opening_cohorts',
          'deposit_opening_events',
        ]) {
          expect(await _rows(db, 'SELECT * FROM $t'), isEmpty, reason: t);
        }
        expect(await _rows(db, 'PRAGMA foreign_key_check'), isEmpty);
        expect(await _rows(db, salesInconsistencySql), isEmpty);
        // The widened CHECKs accept the new kinds.
        await db.customStatement(
          "INSERT INTO inventory_documents (id, store_id, device_id, "
          "operation_id, payload_hash, doc_type, sequence, posted_at_utc) "
          "VALUES ('doc5', '$v6Store', 'd1', 'return/x', 'h', 'sale_return', "
          '5, 6)',
        );
        await db.close();
      },
    );

    test('a failing v6 → v7 upgrade rolls back and keeps v6', () async {
      final schema = await SchemaVerifier(GeneratedHelper()).schemaAt(6);
      schema.rawDatabase.execute(v6Fixture);
      final file = File('${dir.path}/v6.sqlite');
      schema.rawDatabase
        ..execute('CREATE TABLE deposit_opening_events (x INTEGER)')
        ..execute("VACUUM INTO '${file.path.replaceAll(r'\', '/')}'");
      final db = AppDatabase(NativeDatabase(file));
      await expectLater(db.customSelect('SELECT 1').get(), throwsA(anything));
      await db.close();
      final check = sqlite.sqlite3.open(file.path);
      expect(check.select('PRAGMA user_version').single.values.single, 6);
      expect(
        check
            .select(
              "SELECT COUNT(*) FROM sqlite_master WHERE name = 'sale_returns'",
            )
            .single
            .values
            .single,
        0,
        reason: 'partial v7 changes must not remain',
      );
      for (final t in [
        'sale_payments',
        'deposit_events',
        'inventory_documents',
      ]) {
        expect(
          check
              .select("SELECT sql FROM sqlite_master WHERE name = '$t'")
              .single
              .values
              .single
              .toString(),
          isNot(contains('return')),
          reason: '$t rebuild is rolled back too',
        );
      }
      expect(
        check.select('SELECT COUNT(*) FROM sale_payments').single.values.single,
        3,
      );
      check.close();
    });

    // v7 (Day 4.1): v6 data plus a compensating return and opening deposits.
    const v7Extra =
        '''
INSERT INTO sales (id, store_id, device_id, operation_id, payload_hash, receipt_number, business_date, posted_at_utc, merchandise_centavos, service_centavos, charge_centavos, deposit_centavos, total_centavos, payment_method, line_count, cost_known_centavos, cost_incomplete, inventory_document_id)
  VALUES ('s2', '$v6Store', 'd1', 'op5', 'hs2', 2, '2026-12-03', 7, 0, 2000, 0, 0, 2000, 'gcash', 1, 0, 1, NULL);
INSERT INTO sale_lines (id, store_id, sale_id, line_no, role, variant_id, product_id, product_name, variant_label, sku, kind, quantity, unit_price_centavos, amount_centavos, cost_known_centavos, cost_recorded)
  VALUES ('l2', '$v6Store', 's2', 1, 'item', 'v1', 'p1', 'Print', '1 page', 'SD-1', 'service', 1, 2000, 2000, 0, 0);
INSERT INTO sale_returns (id, store_id, device_id, operation_id, payload_hash, sale_id, reason, merchandise_centavos, service_centavos, charge_centavos, deposit_centavos, total_centavos, payment_method, original_cost_centavos, recovered_cost_centavos, unrecovered_cost_centavos, cost_incomplete, business_date, posted_at_utc)
  VALUES ('rt1', '$v6Store', 'd1', 'op6', 'ht', 's2', 'Mali', 0, 2000, 0, 0, 2000, 'gcash', 0, 0, 0, 1, '2026-12-04', 8);
INSERT INTO sale_payments (id, store_id, sale_id, kind, return_id, method, net_centavos, business_date, posted_at_utc)
  VALUES ('py4', '$v6Store', 's2', 'sale', NULL, 'gcash', 2000, '2026-12-03', 7),
         ('py5', '$v6Store', 's2', 'sale_return', 'rt1', 'gcash', -2000, '2026-12-04', 8);
INSERT INTO deposit_opening_batches (id, store_id, device_id, operation_id, payload_hash, business_date, posted_at_utc, cohort_count, total_containers, total_centavos)
  VALUES ('ob1', '$v6Store', 'd1', 'op7', 'hb', '2026-12-01', 2, 1, 3, 1500);
INSERT INTO deposit_opening_cohorts (id, store_id, batch_id, cohort_no, container_item_id, container_label, rate_centavos, opening_containers)
  VALUES ('oc1', '$v6Store', 'ob1', 1, 'i2', 'Bote 8oz', 500, 3);
INSERT INTO deposit_opening_events (id, store_id, device_id, cohort_id, operation_id, payload_hash, kind, containers, rate_centavos, amount_centavos, business_date, posted_at_utc)
  VALUES ('oe1', '$v6Store', 'd1', 'oc1', 'op7/1', 'hb', 'opening', 3, 500, 1500, '2026-12-01', 2);
INSERT INTO sync_outbox (operation_id, store_id, device_id, entity_type, entity_id, operation_type, payload_json, payload_version, created_at_utc, sequence)
  VALUES ('o3', '$v6Store', 'd1', 'sale_return', 'rt1', 'create', '{"id":"rt1"}', 6, 8, 3);
''';
    const v7Tables = [
      ...v6Tables,
      'sale_returns',
      'deposit_opening_batches',
      'deposit_opening_cohorts',
      'deposit_opening_events',
    ];

    test('a v7 store keeps every sale, return, opening deposit and pending '
        'outbox entry, and gets no invented debt', () async {
      final schema = await SchemaVerifier(GeneratedHelper()).schemaAt(7);
      schema.rawDatabase
        ..execute(v6Fixture)
        ..execute(v7Extra);
      final before = {
        for (final t in v7Tables)
          t: schema.rawDatabase
              .select('SELECT * FROM $t ORDER BY rowid')
              .map((r) => Map<String, Object?>.from(r))
              .toList(),
      };
      final db = AppDatabase(schema.newConnection());
      for (final t in v7Tables) {
        final after = [
          for (final r in await _rows(db, 'SELECT * FROM $t ORDER BY rowid'))
            Map<String, Object?>.from(r)
              ..remove('customer_id')
              ..remove('credit_centavos')
              ..remove('paid_refund_centavos')
              ..remove('repayment_refund_centavos')
              ..remove('credit_cancelled_centavos'),
        ];
        expect(after, before[t], reason: '$t is copied unchanged');
      }
      expect(
        await _rows(
          db,
          'SELECT id, customer_id, credit_centavos FROM sales ORDER BY id',
        ),
        [
          {'id': 's1', 'customer_id': null, 'credit_centavos': 0},
          {'id': 's2', 'customer_id': null, 'credit_centavos': 0},
        ],
      );
      expect(
        await _rows(
          db,
          'SELECT paid_refund_centavos AS p, repayment_refund_centavos AS r, '
          'credit_cancelled_centavos AS c FROM sale_returns UNION ALL '
          'SELECT paid_refund_centavos, repayment_refund_centavos, '
          'credit_cancelled_centavos FROM sale_reversals',
        ),
        [
          {'p': 2000, 'r': 0, 'c': 0},
          {'p': 500, 'r': 0, 'c': 0},
        ],
        reason: 'old cancellations refunded their whole total',
      );
      for (final t in [
        'customers',
        'customer_debt_events',
        'customer_debt_obligations',
        'customer_repayments',
        'customer_debt_allocations',
        'customer_repayment_refunds',
      ]) {
        expect(await _rows(db, 'SELECT * FROM $t'), isEmpty, reason: t);
      }
      expect(await _rows(db, 'PRAGMA foreign_key_check'), isEmpty);
      expect(await _rows(db, 'PRAGMA integrity_check'), [
        {'integrity_check': 'ok'},
      ]);
      expect(await _rows(db, salesInconsistencySql), isEmpty);
      // The rebuilt sales table enforces the credit rules.
      await expectLater(
        db.customStatement(
          "UPDATE sales SET credit_centavos = 100 WHERE id = 's2'",
        ),
        throwsA(anything),
        reason: 'credit needs a customer',
      );
      await db.close();
    });

    test('a failing v7 → v8 upgrade rolls back and keeps v7', () async {
      final schema = await SchemaVerifier(GeneratedHelper()).schemaAt(7);
      schema.rawDatabase
        ..execute(v6Fixture)
        ..execute(v7Extra);
      final file = File('${dir.path}/v7.sqlite');
      schema.rawDatabase
        // Collides with the last step (index creation), after the rebuilds.
        ..execute('CREATE TABLE zz (a INTEGER)')
        ..execute('CREATE INDEX ix_repayment_refunds_sale ON zz (a)')
        ..execute("VACUUM INTO '${file.path.replaceAll(r'\', '/')}'");
      final db = AppDatabase(NativeDatabase(file));
      await expectLater(db.customSelect('SELECT 1').get(), throwsA(anything));
      await db.close();
      final check = sqlite.sqlite3.open(file.path);
      expect(check.select('PRAGMA user_version').single.values.single, 7);
      expect(
        check
            .select(
              "SELECT COUNT(*) FROM sqlite_master WHERE name = 'customers'",
            )
            .single
            .values
            .single,
        0,
        reason: 'partial v8 changes must not remain',
      );
      for (final t in ['sales', 'sale_reversals', 'sale_returns']) {
        expect(
          check
              .select("SELECT sql FROM sqlite_master WHERE name = '$t'")
              .single
              .values
              .single
              .toString(),
          isNot(contains('credit')),
          reason: '$t rebuild is rolled back too',
        );
      }
      expect(
        check.select('SELECT COUNT(*) FROM sale_payments').single.values.single,
        5,
      );
      check.close();
    });

    test('a newer v9 file is refused and left untouched', () async {
      final file = File('${dir.path}/v9.sqlite');
      final raw = sqlite.sqlite3.open(file.path)
        ..execute('CREATE TABLE x (y INTEGER)')
        ..execute('PRAGMA user_version = 9');
      raw.close();
      final db = AppDatabase(NativeDatabase(file));
      await expectLater(
        db.customSelect('SELECT 1').get(),
        throwsA(isA<UnsupportedSchemaException>()),
      );
      await db.close();
      final check = sqlite.sqlite3.open(file.path);
      expect(check.select('PRAGMA user_version').single.values.single, 9);
      check.close();
    });
  });
}
