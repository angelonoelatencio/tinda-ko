import 'package:uuid/uuid.dart';

/// Standard units every store has (schema v3 reference data, not demo data).
///
/// IDs are deterministic per store (UUID v5 of the store ID and the code), so
/// a migrated store, a fresh install and a future server agree on them
/// without any outbox traffic.
abstract final class StandardUnits {
  /// (code, dimension, factor in base units).
  static const all = <(String, String, int)>[
    ('piece', 'count', 1),
    ('pack', 'count', 1),
    ('bottle', 'count', 1),
    ('bag', 'count', 1),
    ('cup', 'count', 1),
    ('plate', 'count', 1),
    ('page', 'count', 1),
    ('session', 'count', 1),
    ('gram', 'mass', 1),
    ('kilogram', 'mass', 1000),
    ('milliliter', 'volume', 1),
    ('liter', 'volume', 1000),
    ('minute', 'time', 1),
    ('hour', 'time', 60),
  ];

  static String idFor(String storeId, String code) =>
      const Uuid().v5(storeId, 'tindako:unit:$code');

  /// `INSERT OR IGNORE` rows for [storeId]; idempotent.
  static List<(String sql, List<Object> args)> insertStatements(
    String storeId,
    int nowUtc,
  ) => [
    for (final (code, dimension, factor) in all)
      (
        'INSERT OR IGNORE INTO unit_definitions (id, store_id, code, label, '
            'normalized_label, dimension, factor, created_at_utc, '
            'updated_at_utc, version, deleted_at_utc) '
            'VALUES (?, ?, ?, NULL, NULL, ?, ?, ?, ?, 1, NULL)',
        [
          idFor(storeId, code),
          storeId,
          code,
          dimension,
          factor,
          nowUtc,
          nowUtc,
        ],
      ),
  ];
}
