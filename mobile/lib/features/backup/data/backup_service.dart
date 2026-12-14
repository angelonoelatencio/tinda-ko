import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_profile.dart';
import '../../../core/identity/local_identity.dart';
import '../../../core/session/data_paths.dart';
import '../../../core/session/write_lock.dart';
import '../../sales/data/sales_integrity.dart';

/// Archive layout (zip, entries STORED, never compressed):
///
///     manifest.json        BackupManifest (below)
///     database.sqlite      consistent SQLite snapshot (VACUUM INTO)
///     photos/<uuid>.<ext>  referenced product photos
///
/// Restore accepts only this layout, so it never has to inflate data: a
/// stored entry's size is bounded by the archive's own size.
abstract final class BackupFormat {
  static const name = 'tindako-backup';
  static const version = 1;
  static const manifestEntry = 'manifest.json';
  static const databaseEntry = 'database.sqlite';
  static const photoPrefix = 'photos/';
  static const mimeType = 'application/zip';

  static const maxArchiveBytes = 1024 * 1024 * 1024; // 1 GiB
  static const maxDatabaseBytes = 512 * 1024 * 1024;
  static const maxPhotoBytes = 3 * 1024 * 1024;
  static const maxManifestBytes = 4 * 1024 * 1024;
  static const maxEntries = 20000;

  static final photoName = RegExp(r'^photos/[0-9a-f-]{36}\.(jpg|png|webp)$');
}

enum BackupError {
  // Export.
  snapshotFailed,
  verificationFailed,
  // Restore.
  tooLarge,
  notAnArchive,
  unsafeEntry,
  duplicateEntry,
  unexpectedEntry,
  compressedEntry,
  encryptedEntry,
  missingEntry,
  checksumMismatch,
  badManifest,
  unsupportedFormat,
  newerSchema,
  wrongProfile,
  differentStore,
  corruptDatabase,
  missingPhoto,
}

class BackupException implements Exception {
  const BackupException(this.code, [this.detail]);
  final BackupError code;
  final String? detail;

  @override
  String toString() =>
      'BackupException(${code.name}${detail == null ? '' : ': $detail'})';
}

class BackupEntryInfo {
  const BackupEntryInfo(this.path, this.size, this.sha256);
  final String path;
  final int size;
  final String sha256;

  Map<String, Object?> toJson() => {
    'path': path,
    'size': size,
    'sha256': sha256,
  };
}

class BackupManifest {
  const BackupManifest({
    required this.formatVersion,
    required this.schemaVersion,
    required this.createdAtUtc,
    required this.storeId,
    required this.storeName,
    required this.deviceId,
    required this.profile,
    required this.appVersion,
    required this.entries,
    required this.productCount,
    required this.pendingOutboxCount,
    required this.missingPhotos,
  });

  final int formatVersion;
  final int schemaVersion;
  final int createdAtUtc;
  final String storeId;
  final String storeName;
  final String deviceId;

  /// `store` or `demo`.
  final String profile;
  final String appVersion;
  final List<BackupEntryInfo> entries;
  final int productCount;
  final int pendingOutboxCount;

  /// Photo files that were already missing on the phone at backup time.
  final List<String> missingPhotos;

  Map<String, Object?> toJson() => {
    'format': BackupFormat.name,
    'formatVersion': formatVersion,
    'schemaVersion': schemaVersion,
    'createdAtUtc': createdAtUtc,
    'storeId': storeId,
    'storeName': storeName,
    'deviceId': deviceId,
    'profile': profile,
    'appVersion': appVersion,
    'productCount': productCount,
    'pendingOutboxCount': pendingOutboxCount,
    'missingPhotos': missingPhotos,
    'entries': [for (final e in entries) e.toJson()],
  };

  static BackupManifest parse(String json) {
    try {
      final m = jsonDecode(json) as Map<String, Object?>;
      if (m['format'] != BackupFormat.name) {
        throw const BackupException(BackupError.badManifest);
      }
      final formatVersion = m['formatVersion']! as int;
      if (formatVersion != BackupFormat.version) {
        throw const BackupException(BackupError.unsupportedFormat);
      }
      return BackupManifest(
        formatVersion: formatVersion,
        schemaVersion: m['schemaVersion']! as int,
        createdAtUtc: m['createdAtUtc']! as int,
        storeId: m['storeId']! as String,
        storeName: m['storeName']! as String,
        deviceId: m['deviceId']! as String,
        profile: m['profile']! as String,
        appVersion: (m['appVersion'] as String?) ?? '',
        productCount: m['productCount']! as int,
        pendingOutboxCount: m['pendingOutboxCount']! as int,
        missingPhotos: [
          for (final x in m['missingPhotos']! as List) x as String,
        ],
        entries: [
          for (final e in m['entries']! as List)
            BackupEntryInfo(
              (e as Map)['path']! as String,
              e['size']! as int,
              e['sha256']! as String,
            ),
        ],
      );
    } on BackupException {
      rethrow;
    } on Object catch (e) {
      throw BackupException(BackupError.badManifest, '$e');
    }
  }
}

/// A validated archive unpacked into staging, ready to swap in.
class RestoreCandidate {
  const RestoreCandidate({
    required this.manifest,
    required this.stagingDir,
    required this.databaseFile,
    required this.photosDir,
  });

  final BackupManifest manifest;
  final Directory stagingDir;
  final File databaseFile;
  final Directory photosDir;
}

/// Creates and validates offline backups. Never touches the network.
class BackupService {
  BackupService({
    required this.paths,
    required this.profile,
    required this.identity,
    this.appVersion = '',
    WriteLock? lock,
    DateTime Function()? clock,
    Uuid? uuid,
  }) : _lock = lock ?? WriteLock(),
       _clock = clock ?? DateTime.now,
       _uuid = uuid ?? const Uuid();

  final DataPaths paths;
  final DatabaseProfile profile;
  final LocalIdentity identity;
  final String appVersion;
  final WriteLock _lock;
  final DateTime Function() _clock;
  final Uuid _uuid;

  String get _profileCode => profile.isDemo ? 'demo' : 'store';

  Future<Directory> _newStaging(String kind) async {
    final dir = Directory(
      p.join(paths.stagingRoot.path, '$kind-${_uuid.v4()}'),
    );
    await dir.create(recursive: true);
    return dir;
  }

  static Future<String> _sha256(File f) async =>
      (await sha256.bind(f.openRead()).first).toString();

  /// Suggested file name, e.g. `TindaKo-backup-20261211-0930.zip`.
  String suggestedFileName(DateTime localTime) {
    String two(int n) => n.toString().padLeft(2, '0');
    final t = localTime;
    final demo = profile.isDemo ? '-DEMO' : '';
    return 'TindaKo-backup$demo-${t.year}${two(t.month)}${two(t.day)}-'
        '${two(t.hour)}${two(t.minute)}.zip';
  }

  /// Builds a verified archive in staging and returns it. The caller saves
  /// it to a user-chosen location and then calls [discardStaging].
  Future<File> createArchive(AppDatabase db) async {
    final staging = await _newStaging('backup');
    try {
      final snapshot = File(p.join(staging.path, BackupFormat.databaseEntry));
      final photoOut = Directory(p.join(staging.path, 'photos'));
      await photoOut.create();
      final missing = <String>[];

      // Snapshot DB and copy its photos while no photo mutation can run.
      await _lock.run(() async {
        final target = snapshot.path.replaceAll("'", "''");
        try {
          await db.customStatement("VACUUM INTO '$target'");
        } on Object catch (e) {
          throw BackupException(BackupError.snapshotFailed, '$e');
        }
        for (final rel in _photoPaths(snapshot)) {
          final src = File(p.join(paths.photosDir.path, rel));
          if (await src.exists()) {
            await src.copy(p.join(photoOut.path, rel));
          } else {
            missing.add(rel);
          }
        }
      });

      final check = _inspectDatabase(snapshot);
      final entries = <BackupEntryInfo>[
        BackupEntryInfo(
          BackupFormat.databaseEntry,
          await snapshot.length(),
          await _sha256(snapshot),
        ),
        for (final f
            in photoOut.listSync().whereType<File>().toList()
              ..sort((a, b) => a.path.compareTo(b.path)))
          BackupEntryInfo(
            '${BackupFormat.photoPrefix}${p.basename(f.path)}',
            await f.length(),
            await _sha256(f),
          ),
      ];
      final manifest = BackupManifest(
        formatVersion: BackupFormat.version,
        schemaVersion: check.schemaVersion,
        createdAtUtc: _clock().toUtc().millisecondsSinceEpoch,
        storeId: identity.storeId,
        storeName: check.storeName,
        deviceId: identity.deviceId,
        profile: _profileCode,
        appVersion: appVersion,
        entries: entries,
        productCount: check.productCount,
        pendingOutboxCount: check.pendingOutbox,
        missingPhotos: missing,
      );
      final manifestFile = File(
        p.join(staging.path, BackupFormat.manifestEntry),
      );
      await manifestFile.writeAsString(
        const JsonEncoder.withIndent('  ').convert(manifest.toJson()),
        flush: true,
      );

      final archive = File(p.join(staging.path, 'backup.zip'));
      final enc = ZipFileEncoder()..create(archive.path, level: 0);
      await enc.addFile(manifestFile, BackupFormat.manifestEntry, 0);
      await enc.addFile(snapshot, BackupFormat.databaseEntry, 0);
      for (final e in entries.skip(1)) {
        await enc.addFile(File(p.join(staging.path, e.path)), e.path, 0);
      }
      await enc.close();

      // Verify the archive exactly as a restore would read it.
      final verify = await _newStaging('verify');
      try {
        await _unpackAndValidate(archive, verify);
      } on BackupException catch (e) {
        throw BackupException(BackupError.verificationFailed, '$e');
      } finally {
        await verify.delete(recursive: true);
      }
      return archive;
    } on Object {
      await staging.delete(recursive: true);
      rethrow;
    }
  }

  /// Copies a verified archive to app-private safety storage (used before
  /// a restore), keeping the newest [keep] copies.
  Future<File> keepSafetyCopy(File archive, {int keep = 2}) async {
    await paths.safetyBackups.create(recursive: true);
    final name = 'safety-${_clock().toUtc().millisecondsSinceEpoch}.zip';
    final copy = await archive.copy(p.join(paths.safetyBackups.path, name));
    final all = paths.safetyBackups.listSync().whereType<File>().toList()
      ..sort((a, b) => b.path.compareTo(a.path));
    for (final old in all.skip(keep)) {
      await old.delete();
    }
    return copy;
  }

  /// Removes the staging folder that contains [file].
  Future<void> discardStaging(File file) async {
    final dir = file.parent;
    if (p.isWithin(paths.stagingRoot.path, dir.path) && await dir.exists()) {
      await dir.delete(recursive: true);
    }
  }

  /// Copies a picked archive into staging (bounded) and validates it fully
  /// without touching live data.
  Future<RestoreCandidate> prepareRestore(
    Stream<List<int>> source, {
    int? declaredLength,
  }) async {
    if (declaredLength != null &&
        declaredLength > BackupFormat.maxArchiveBytes) {
      throw const BackupException(BackupError.tooLarge);
    }
    final staging = await _newStaging('restore');
    try {
      final incoming = File(p.join(staging.path, 'incoming.zip'));
      final sink = incoming.openWrite();
      var total = 0;
      try {
        await for (final chunk in source) {
          total += chunk.length;
          if (total > BackupFormat.maxArchiveBytes) {
            throw const BackupException(BackupError.tooLarge);
          }
          sink.add(chunk);
        }
      } finally {
        await sink.close();
      }
      final unpacked = Directory(p.join(staging.path, 'unpacked'));
      await unpacked.create();
      final manifest = await _unpackAndValidate(incoming, unpacked);
      await incoming.delete();

      if (manifest.profile != _profileCode) {
        throw const BackupException(BackupError.wrongProfile);
      }
      if (manifest.storeId != identity.storeId) {
        throw const BackupException(BackupError.differentStore);
      }
      final db = File(p.join(unpacked.path, BackupFormat.databaseEntry));
      final photos = Directory(p.join(unpacked.path, 'photos'));
      await _migrateAndCheck(db, photos, manifest);
      return RestoreCandidate(
        manifest: manifest,
        stagingDir: staging,
        databaseFile: db,
        photosDir: photos,
      );
    } on Object {
      await staging.delete(recursive: true);
      rethrow;
    }
  }

  Future<void> discard(RestoreCandidate c) async {
    if (await c.stagingDir.exists()) await c.stagingDir.delete(recursive: true);
  }

  // ------------------------------------------------------------ internals

  static List<String> _photoPaths(File dbFile) {
    final db = sqlite.sqlite3.open(dbFile.path, mode: sqlite.OpenMode.readOnly);
    try {
      return [
        for (final r in db.select(
          'SELECT DISTINCT relative_path FROM product_photos ORDER BY 1',
        ))
          r.values.single! as String,
      ];
    } finally {
      db.close();
    }
  }

  static ({
    int schemaVersion,
    String storeName,
    String storeId,
    bool isDemo,
    int productCount,
    int pendingOutbox,
  })
  _inspectDatabase(File dbFile) {
    final sqlite.Database db;
    try {
      db = sqlite.sqlite3.open(dbFile.path, mode: sqlite.OpenMode.readOnly);
    } on Object catch (e) {
      throw BackupException(BackupError.corruptDatabase, '$e');
    }
    try {
      final ok = db.select('PRAGMA integrity_check').first.values.first;
      if (ok != 'ok') {
        throw BackupException(BackupError.corruptDatabase, '$ok');
      }
      if (db.select('PRAGMA foreign_key_check').isNotEmpty) {
        throw const BackupException(
          BackupError.corruptDatabase,
          'foreign keys',
        );
      }
      final stores = db.select('SELECT id, name, is_demo FROM stores');
      if (stores.length != 1) {
        throw const BackupException(BackupError.corruptDatabase, 'stores');
      }
      // Every store-scoped row must belong to the archive's one store
      // (tables a v2 archive does not have yet are skipped).
      final storeId = stores.first['id'] as String;
      final existing = {
        for (final r in db.select(
          "SELECT name FROM sqlite_master WHERE type = 'table'",
        ))
          r['name'] as String,
      };
      for (final table in _storeScopedTables) {
        if (!existing.contains(table)) continue;
        final foreign = db.select(
          'SELECT 1 FROM "$table" WHERE store_id <> ? LIMIT 1',
          [storeId],
        );
        if (foreign.isNotEmpty) {
          throw BackupException(BackupError.corruptDatabase, 'store $table');
        }
      }
      if (existing.contains('inventory_balances')) {
        final bad = inventoryInconsistency(db);
        if (bad != null) {
          throw BackupException(BackupError.corruptDatabase, 'inventory $bad');
        }
      }
      if (existing.contains('sales')) {
        // v6/v7: totals, payments, deposits, refunds, returns and opening
        // deposit liabilities must agree.
        final bad = db.select(salesInconsistencySql);
        if (bad.isNotEmpty) {
          throw BackupException(
            BackupError.corruptDatabase,
            'sales ${bad.first.values.first}',
          );
        }
      }
      return (
        schemaVersion:
            db.select('PRAGMA user_version').first.values.first! as int,
        storeId: stores.first['id'] as String,
        storeName: stores.first['name'] as String,
        isDemo: stores.first['is_demo'] == 1,
        productCount:
            db
                    .select(
                      'SELECT COUNT(*) FROM products '
                      'WHERE deleted_at_utc IS NULL',
                    )
                    .first
                    .values
                    .first!
                as int,
        pendingOutbox:
            db
                    .select(
                      "SELECT COUNT(*) FROM sync_outbox WHERE status = 'pending'",
                    )
                    .first
                    .values
                    .first!
                as int,
      );
    } on BackupException {
      rethrow;
    } on Object catch (e) {
      throw BackupException(BackupError.corruptDatabase, '$e');
    } finally {
      db.close();
    }
  }

  /// Reads the central directory without inflating anything, rejects
  /// anything unexpected, then extracts and checks every checksum.
  static Future<BackupManifest> _unpackAndValidate(
    File archive,
    Directory out,
  ) async {
    if (await archive.length() > BackupFormat.maxArchiveBytes) {
      throw const BackupException(BackupError.tooLarge);
    }
    final input = InputFileStream(archive.path);
    try {
      final dir = ZipDirectory();
      try {
        dir.read(input, verify: true);
      } on Object catch (e) {
        throw BackupException(BackupError.notAnArchive, '$e');
      }
      final headers = dir.fileHeaders;
      if (headers.isEmpty) {
        throw const BackupException(BackupError.notAnArchive);
      }
      if (headers.length > BackupFormat.maxEntries) {
        throw const BackupException(BackupError.tooLarge);
      }
      final seen = <String>{};
      for (final h in headers) {
        final name = h.filename;
        final unixMode = h.externalFileAttributes >> 16;
        if (name.isEmpty ||
            name.startsWith('/') ||
            name.contains(r'\') ||
            name.contains('..') ||
            name.contains(':') ||
            name.endsWith('/') ||
            (unixMode & 0xF000) == 0xA000) {
          throw BackupException(BackupError.unsafeEntry, name);
        }
        if (!seen.add(name)) {
          throw BackupException(BackupError.duplicateEntry, name);
        }
        final allowed =
            name == BackupFormat.manifestEntry ||
            name == BackupFormat.databaseEntry ||
            BackupFormat.photoName.hasMatch(name);
        if (!allowed) throw BackupException(BackupError.unexpectedEntry, name);
        if (h.generalPurposeBitFlag & 0x1 != 0) {
          throw BackupException(BackupError.encryptedEntry, name);
        }
        if (h.compressionMethod != 0 ||
            h.compressedSize != h.uncompressedSize) {
          throw BackupException(BackupError.compressedEntry, name);
        }
        final limit = switch (name) {
          BackupFormat.manifestEntry => BackupFormat.maxManifestBytes,
          BackupFormat.databaseEntry => BackupFormat.maxDatabaseBytes,
          _ => BackupFormat.maxPhotoBytes,
        };
        if (h.uncompressedSize > limit) {
          throw BackupException(BackupError.tooLarge, name);
        }
      }
      for (final required in [
        BackupFormat.manifestEntry,
        BackupFormat.databaseEntry,
      ]) {
        if (!seen.contains(required)) {
          throw BackupException(BackupError.missingEntry, required);
        }
      }

      // Extract (stored entries: a plain copy, CRC-verified by the codec).
      await Directory(p.join(out.path, 'photos')).create(recursive: true);
      for (final h in headers) {
        final target = File(p.join(out.path, h.filename));
        if (!p.isWithin(out.path, target.path)) {
          throw BackupException(BackupError.unsafeEntry, h.filename);
        }
        final zf = h.file!
          ..verify = true
          ..throwOnError = true;
        final sink = OutputFileStream(target.path);
        try {
          zf.decompress(sink);
        } on Object catch (e) {
          throw BackupException(BackupError.checksumMismatch, '$e');
        } finally {
          await sink.close();
        }
        if (await target.length() != h.uncompressedSize) {
          throw BackupException(BackupError.checksumMismatch, h.filename);
        }
      }
    } finally {
      await input.close();
    }

    final manifest = BackupManifest.parse(
      await File(p.join(out.path, BackupFormat.manifestEntry)).readAsString(),
    );
    // Every listed file present with the right size and SHA-256, and no
    // unlisted payload file.
    final listed = {for (final e in manifest.entries) e.path: e};
    final present = <String>{
      BackupFormat.databaseEntry,
      for (final f in Directory(
        p.join(out.path, 'photos'),
      ).listSync().whereType<File>())
        '${BackupFormat.photoPrefix}${p.basename(f.path)}',
    };
    if (!listed.keys.toSet().containsAll(present)) {
      throw const BackupException(BackupError.unexpectedEntry, 'unlisted');
    }
    for (final e in manifest.entries) {
      final f = File(p.join(out.path, e.path));
      if (!p.isWithin(out.path, f.path) || !await f.exists()) {
        throw BackupException(BackupError.missingEntry, e.path);
      }
      if (await f.length() != e.size || await _sha256(f) != e.sha256) {
        throw BackupException(BackupError.checksumMismatch, e.path);
      }
    }
    if (manifest.schemaVersion > AppDatabase.currentSchemaVersion) {
      throw const BackupException(BackupError.newerSchema);
    }
    return manifest;
  }

  /// Opens the staged copy with the app's own migrations (older supported
  /// schemas are upgraded here, in staging), then checks integrity, foreign
  /// keys, identity and photo references.
  Future<void> _migrateAndCheck(
    File dbFile,
    Directory photos,
    BackupManifest manifest,
  ) async {
    final staged = AppDatabase(NativeDatabase(dbFile));
    try {
      await staged.customSelect('SELECT 1').get();
    } on UnsupportedSchemaException {
      throw const BackupException(BackupError.newerSchema);
    } on Object catch (e) {
      throw BackupException(BackupError.corruptDatabase, '$e');
    } finally {
      await staged.close();
    }
    final info = _inspectDatabase(dbFile);
    if (info.storeId != manifest.storeId) {
      throw const BackupException(BackupError.differentStore);
    }
    if (info.isDemo != profile.isDemo) {
      throw const BackupException(BackupError.wrongProfile);
    }
    final db = sqlite.sqlite3.open(dbFile.path, mode: sqlite.OpenMode.readOnly);
    try {
      final active = db.select(
        "SELECT relative_path FROM product_photos WHERE status = 'active'",
      );
      for (final r in active) {
        final rel = r.values.single! as String;
        final exists = File(p.join(photos.path, rel)).existsSync();
        if (!exists && !manifest.missingPhotos.contains(rel)) {
          throw BackupException(BackupError.missingPhoto, rel);
        }
      }
    } finally {
      db.close();
    }
  }
}

/// Records a successful export in the local settings row (not synced).
Future<void> recordBackupExported(
  AppDatabase db,
  String storeId,
  String fileName,
  DateTime nowUtc,
) => (db.update(db.appSettings)..where((s) => s.storeId.equals(storeId))).write(
  AppSettingsCompanion(
    lastBackupAtUtc: Value(nowUtc.millisecondsSinceEpoch),
    lastBackupFileName: Value(fileName),
  ),
);

/// Tables whose rows carry a `store_id` that must match the archive's store.
const _storeScopedTables = [
  'categories',
  'products',
  'product_variants',
  'product_photos',
  'unit_definitions',
  'service_pricing',
  'addon_links',
  'deposit_rules',
  'favorites',
  'financial_services',
  'fee_tiers',
  'inventory_items',
  'inventory_variant_maps',
  'inventory_balances',
  'inventory_documents',
  'inventory_movements',
  'inventory_container_links',
  'inventory_supply_links',
  'sales',
  'sale_lines',
  'deposit_refunds',
  'sale_reversals',
  'sale_payments',
  'deposit_events',
  'sale_drafts',
  // v7 (Day 4.1)
  'sale_returns',
  'sale_return_lines',
  'deposit_opening_batches',
  'deposit_opening_cohorts',
  'deposit_opening_events',
  // v8 (Day 5)
  'customers',
  'customer_debt_events',
  'customer_debt_obligations',
  'customer_repayments',
  'customer_debt_allocations',
  'customer_repayment_refunds',
];

/// v5 archives: cached balances must equal their ledger (sums and the last
/// movement's after-values), with no negative stock or value. Returns the
/// first inconsistent pool, or null.
String? inventoryInconsistency(sqlite.Database db) {
  final rows = db.select(
    'SELECT b.item_id FROM inventory_balances b '
    'LEFT JOIN inventory_items i ON i.id = b.item_id LEFT JOIN ('
    'SELECT item_id, SUM(quantity_delta) q, SUM(unknown_cost_delta) u, '
    'SUM(value_delta) v, MAX(sequence) s FROM inventory_movements '
    'GROUP BY item_id) t ON t.item_id = b.item_id '
    'LEFT JOIN inventory_movements last ON last.item_id = b.item_id '
    'AND last.sequence = t.s '
    'WHERE i.id IS NULL OR b.store_id <> i.store_id '
    'OR b.quantity < 0 OR b.value_centavos < 0 '
    'OR b.unknown_cost_quantity < 0 OR b.unknown_cost_quantity > b.quantity '
    'OR b.quantity <> COALESCE(t.q, 0) '
    'OR b.unknown_cost_quantity <> COALESCE(t.u, 0) '
    'OR b.value_centavos <> COALESCE(t.v, 0) '
    'OR b.last_sequence <> COALESCE(t.s, 0) '
    'OR (last.id IS NOT NULL AND (last.quantity_after <> b.quantity '
    'OR last.unknown_after <> b.unknown_cost_quantity '
    'OR last.value_after <> b.value_centavos)) '
    'UNION ALL SELECT i.id FROM inventory_items i WHERE NOT EXISTS '
    '(SELECT 1 FROM inventory_balances b WHERE b.item_id = i.id) LIMIT 1',
  );
  return rows.isEmpty ? null : rows.first.values.first as String?;
}
