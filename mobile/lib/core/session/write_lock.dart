/// A minimal async mutex. Backup snapshots and photo-file mutations run
/// under it so a backup never captures a database row whose photo file is
/// being swapped at that moment.
class WriteLock {
  Future<void> _tail = Future.value();

  Future<T> run<T>(Future<T> Function() action) {
    final result = _tail.then((_) => action());
    _tail = result.then<void>((_) {}, onError: (_) {});
    return result;
  }
}
