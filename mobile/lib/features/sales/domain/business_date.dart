/// The store's business day.
///
/// TindaKo serves one Philippine store, so business dates use the fixed
/// Philippine offset (Asia/Manila, UTC+8, no daylight saving) instead of the
/// phone's time zone: changing the phone's zone or travelling never moves a
/// posted sale to another day. Timestamps stay in UTC; the date is computed
/// once at posting and stored.
abstract final class BusinessDate {
  static const offset = Duration(hours: 8);

  /// `YYYY-MM-DD` of [utc] in the store's time zone.
  static String of(DateTime utc) {
    final local = utc.toUtc().add(offset);
    String two(int v) => v.toString().padLeft(2, '0');
    return '${local.year.toString().padLeft(4, '0')}-'
        '${two(local.month)}-${two(local.day)}';
  }

  static String ofMillis(int utcMillis) =>
      of(DateTime.fromMillisecondsSinceEpoch(utcMillis, isUtc: true));

  /// The calendar day before [date] (`YYYY-MM-DD`).
  static String previous(String date) {
    final d = DateTime.utc(
      int.parse(date.substring(0, 4)),
      int.parse(date.substring(5, 7)),
      int.parse(date.substring(8, 10)),
    ).subtract(const Duration(days: 1));
    return of(d.subtract(offset));
  }
}
