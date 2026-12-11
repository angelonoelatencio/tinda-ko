import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/providers.dart';
import 'core/session/app_session.dart';
import 'core/session/session_controller.dart';
import 'core/theme/app_theme.dart';
import 'features/settings/presentation/settings_providers.dart';
import 'features/store/presentation/store_providers.dart';
import 'l10n/app_localizations.dart';

/// Owns the open [AppSession]. Every provider lives in a [ProviderScope]
/// keyed by a generation number, so replacing the data (restore) disposes
/// all providers, closes the database and starts fresh ones.
class TindaKoRoot extends StatefulWidget {
  const TindaKoRoot({
    required this.initial,
    required this.reopen,
    this.initialNotice,
    this.extraOverrides = const [],
    super.key,
  });

  final AppSession initial;
  final Future<AppSession> Function() reopen;
  final SessionNotice? initialNotice;

  /// Test hooks (e.g. fake pickers).
  final List<Override> extraOverrides;

  @override
  State<TindaKoRoot> createState() => _TindaKoRootState();
}

class _TindaKoRootState extends State<TindaKoRoot>
    implements SessionController {
  late AppSession? _session = widget.initial;
  int _generation = 0;
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  late String _lastLocale = widget.initial.preferences.language.code;

  @override
  void initState() {
    super.initState();
    if (widget.initialNotice != null) _notify(widget.initialNotice!);
  }

  void _notify(SessionNotice notice) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = _messenger.currentContext;
      if (context == null) return;
      final l10n = AppLocalizations.of(context);
      _messenger.currentState?.showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 8),
          content: Text(switch (notice) {
            SessionNotice.restored => l10n.restoreDone,
            SessionNotice.restoreFailed => l10n.restoreFailedKept,
            SessionNotice.interruptedRestoreRecovered =>
              l10n.restoreInterruptedRecovered,
          }),
        ),
      );
    });
  }

  @override
  Future<void> replaceData({
    required Future<void> Function() swap,
    required Future<void> Function() rollback,
    required Future<void> Function() commit,
  }) async {
    final old = _session;
    if (old == null) throw StateError('A data replacement is in progress.');
    _lastLocale = old.preferences.language.code;
    setState(() => _session = null);
    // Let the old provider scope unmount (cancels Drift streams) first.
    await WidgetsBinding.instance.endOfFrame;
    await old.db.close();

    Future<void> recover(Object error, StackTrace st) async {
      await rollback();
      final previous = await widget.reopen();
      _show(previous, SessionNotice.restoreFailed);
      Error.throwWithStackTrace(error, st);
    }

    try {
      await swap();
    } on Object catch (e, st) {
      await recover(e, st);
    }
    final AppSession next;
    try {
      next = await widget.reopen();
    } on Object catch (e, st) {
      await recover(e, st);
      return;
    }
    await commit();
    _show(next, SessionNotice.restored);
  }

  void _show(AppSession session, SessionNotice notice) {
    if (!mounted) return;
    setState(() {
      _session = session;
      _generation++;
    });
    _notify(notice);
  }

  @override
  Widget build(BuildContext context) {
    final s = _session;
    if (s == null) return _BusyApp(locale: _lastLocale);
    return ProviderScope(
      key: ValueKey(_generation),
      overrides: [
        databaseProvider.overrideWithValue(s.db),
        databaseProfileProvider.overrideWithValue(s.profile),
        localIdentityProvider.overrideWithValue(s.identity),
        dataPathsProvider.overrideWithValue(s.paths),
        writeLockProvider.overrideWithValue(s.lock),
        initialPreferencesProvider.overrideWithValue(s.preferences),
        initialStoreInfoProvider.overrideWithValue(s.store),
        sessionControllerProvider.overrideWithValue(this),
        ...widget.extraOverrides,
      ],
      child: TindaKoApp(scaffoldMessengerKey: _messenger),
    );
  }
}

/// Shown only while data is being swapped (seconds). No database access.
class _BusyApp extends StatelessWidget {
  const _BusyApp({required this.locale});
  final String locale;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light(),
    locale: Locale(locale),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    home: Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 24),
              Text(
                AppLocalizations.of(context).restoreInProgress,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
