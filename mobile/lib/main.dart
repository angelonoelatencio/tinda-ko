import 'package:material_ui/material_ui.dart';

import 'core/database/database_profile.dart';
import 'core/session/app_session.dart';
import 'core/session/data_paths.dart';
import 'core/session/restore_journal.dart';
import 'core/session/session_controller.dart';
import 'root.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final profile = DatabaseProfile.current();
  final paths = await DataPaths.resolve(profile);

  // Finish or undo a restore that was interrupted (e.g. phone switched off)
  // before the database is opened, so data is never in a mixed state.
  final recovery = await RestoreJournal(paths).recover();

  final session = await AppSession.open(profile, paths);

  runApp(
    TindaKoRoot(
      initial: session,
      reopen: () => AppSession.open(profile, paths),
      initialNotice: recovery == RecoveryOutcome.rolledBack
          ? SessionNotice.interruptedRestoreRecovered
          : null,
    ),
  );
}
