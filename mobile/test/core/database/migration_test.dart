import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:tindako/core/database/app_database.dart';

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

    test('v1 → v2 produces exactly the fresh v2 schema', () async {
      final schema = await verifier.schemaAt(1);
      final db = AppDatabase(schema.newConnection());
      await verifier.migrateAndValidate(db, 2);
      await db.close();
    });

    test('fresh install creates v2 directly', () async {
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
        2,
      );
      await db.close();

      // Reopening v2 runs no migration and changes nothing.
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
  });
}
