import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../database/app_database.dart';

/// The local store and device this database belongs to.
class LocalIdentity {
  const LocalIdentity({
    required this.storeId,
    required this.deviceId,
    required this.storeName,
    required this.isDemo,
  });

  final String storeId;
  final String deviceId;
  final String storeName;
  final bool isDemo;
}

/// Creates the store, device and settings rows once, atomically, and returns
/// the same IDs on every later launch.
class IdentityService {
  IdentityService(this._db, {Uuid? uuid, DateTime Function()? clock})
    : _uuid = uuid ?? const Uuid(),
      _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final Uuid _uuid;
  final DateTime Function() _clock;

  Future<LocalIdentity> ensureInitialized({
    required String defaultStoreName,
    required bool isDemo,
  }) {
    return _db.transaction(() async {
      final existing = await _load();
      if (existing != null) {
        if (existing.isDemo != isDemo) {
          throw StateError(
            'Database belongs to a ${existing.isDemo ? 'demo' : 'real'} store '
            'but was opened as ${isDemo ? 'demo' : 'real'}.',
          );
        }
        return existing;
      }

      final now = _clock().toUtc().millisecondsSinceEpoch;
      final storeId = _uuid.v4();
      final deviceId = _uuid.v4();

      await _db
          .into(_db.stores)
          .insert(
            StoresCompanion.insert(
              id: storeId,
              name: defaultStoreName,
              isDemo: Value(isDemo),
              createdAtUtc: now,
              updatedAtUtc: Value(now),
              // A real store asks the owner for its name on first launch.
              setupCompletedAtUtc: Value(isDemo ? now : null),
            ),
          );
      await _db
          .into(_db.devices)
          .insert(
            DevicesCompanion.insert(
              id: deviceId,
              storeId: storeId,
              createdAtUtc: now,
            ),
          );
      await _db
          .into(_db.appSettings)
          .insert(AppSettingsCompanion.insert(storeId: storeId));
      // v3 reference units (deterministic IDs; not outbox data).
      await _db.ensureStandardUnits(storeId, now);

      return LocalIdentity(
        storeId: storeId,
        deviceId: deviceId,
        storeName: defaultStoreName,
        isDemo: isDemo,
      );
    });
  }

  Future<LocalIdentity?> _load() async {
    final store =
        await (_db.select(_db.stores)
              ..orderBy([(s) => OrderingTerm.asc(s.createdAtUtc)])
              ..limit(1))
            .getSingleOrNull();
    if (store == null) return null;

    final device =
        await (_db.select(_db.devices)
              ..where((d) => d.storeId.equals(store.id))
              ..orderBy([(d) => OrderingTerm.asc(d.createdAtUtc)])
              ..limit(1))
            .getSingle();

    return LocalIdentity(
      storeId: store.id,
      deviceId: device.id,
      storeName: store.name,
      isDemo: store.isDemo,
    );
  }
}
