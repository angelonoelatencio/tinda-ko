/// Lets a feature replace the whole data set (restore) safely: the root
/// closes the database and disposes every provider first, then reopens.
abstract interface class SessionController {
  /// Closes the database, runs [swap], and reopens. If [swap] or reopening
  /// fails, [rollback] runs and the previous data is reopened, then the
  /// error is rethrown. On success [commit] runs before the app reappears.
  Future<void> replaceData({
    required Future<void> Function() swap,
    required Future<void> Function() rollback,
    required Future<void> Function() commit,
  });
}

/// One-time message shown after the app (re)opens its data.
enum SessionNotice { restored, restoreFailed, interruptedRestoreRecovered }
