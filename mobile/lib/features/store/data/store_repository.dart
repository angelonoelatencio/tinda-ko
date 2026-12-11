import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/identity/local_identity.dart';
import '../../../core/sync/outbox_writer.dart';
import '../../../core/sync/sync_recorder.dart';

class StoreInfo {
  const StoreInfo({
    required this.id,
    required this.name,
    required this.isDemo,
    required this.setupCompleted,
    required this.version,
  });

  final String id;
  final String name;
  final bool isDemo;
  final bool setupCompleted;
  final int version;
}

enum StoreNameError { blank, tooLong }

class StoreNameException implements Exception {
  const StoreNameException(this.code);
  final StoreNameError code;

  @override
  String toString() => 'StoreNameException(${code.name})';
}

/// The local store record: first-run setup and renaming. Both are syncable
/// store mutations for the real store. No login, no network.
class StoreRepository {
  StoreRepository(
    this._db,
    this._identity, {
    OutboxWriter? outbox,
    DateTime Function()? clock,
  }) : _sync = SyncRecorder(_db, _identity, outbox: outbox),
       _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final LocalIdentity _identity;
  final SyncRecorder _sync;
  final DateTime Function() _clock;

  static const maxNameLength = 60;

  static String validateName(String raw) {
    final name = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (name.isEmpty) throw const StoreNameException(StoreNameError.blank);
    if (name.length > maxNameLength) {
      throw const StoreNameException(StoreNameError.tooLong);
    }
    return name;
  }

  SimpleSelectStatement<$StoresTable, Store> get _query =>
      _db.select(_db.stores)..where((s) => s.id.equals(_identity.storeId));

  static StoreInfo _info(Store s) => StoreInfo(
    id: s.id,
    name: s.name,
    isDemo: s.isDemo,
    setupCompleted: s.setupCompletedAtUtc != null,
    version: s.version,
  );

  Stream<StoreInfo> watchStore() => _query.watchSingle().map(_info);
  Future<StoreInfo> loadStore() async => _info(await _query.getSingle());

  /// Confirms the store name on first launch. Idempotent once completed.
  Future<void> completeSetup(String rawName) async {
    final name = validateName(rawName);
    await _db.transaction(() async {
      final s = await _query.getSingle();
      if (s.setupCompletedAtUtc != null) return;
      final now = _clock().toUtc().millisecondsSinceEpoch;
      await _write(
        s,
        StoresCompanion(name: Value(name), setupCompletedAtUtc: Value(now)),
        now,
      );
    });
  }

  /// Returns false when the name is unchanged (nothing written).
  Future<bool> rename(String rawName) async {
    final name = validateName(rawName);
    return _db.transaction(() async {
      final s = await _query.getSingle();
      if (s.name == name) return false;
      final now = _clock().toUtc().millisecondsSinceEpoch;
      await _write(s, StoresCompanion(name: Value(name)), now);
      return true;
    });
  }

  Future<void> _write(Store s, StoresCompanion values, int now) async {
    final n =
        await (_db.update(
          _db.stores,
        )..where((t) => t.id.equals(s.id) & t.version.equals(s.version))).write(
          values.copyWith(
            version: Value(s.version + 1),
            updatedAtUtc: Value(now),
          ),
        );
    if (n != 1) throw StateError('Store changed concurrently.');
    final after = await _query.getSingle();
    await _sync.record(
      entityType: SyncEntityType.store,
      entityId: s.id,
      operationType: SyncOperationType.update,
      payload: {
        'id': after.id,
        'name': after.name,
        'createdAtUtc': after.createdAtUtc,
        'updatedAtUtc': after.updatedAtUtc,
        'setupCompletedAtUtc': after.setupCompletedAtUtc,
        'version': after.version,
      },
    );
  }
}
