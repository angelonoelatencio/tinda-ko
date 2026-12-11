import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/session/restore_journal.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/status_banner.dart';
import '../../../l10n/app_localizations.dart';
import '../data/backup_service.dart';
import 'backup_providers.dart';

/// Settings section: make a backup to a location the owner picks, and
/// restore one (explicit replacement, after a safety copy).
class BackupSection extends ConsumerStatefulWidget {
  const BackupSection({super.key});

  @override
  ConsumerState<BackupSection> createState() => _BackupSectionState();
}

class _BackupSectionState extends ConsumerState<BackupSection> {
  String? _busy;

  String _date(DateTime utc) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    return DateFormat.yMMMd(locale).add_jm().format(utc.toLocal());
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  String _errorText(AppLocalizations l10n, BackupException e) =>
      switch (e.code) {
        BackupError.notAnArchive ||
        BackupError.badManifest ||
        BackupError.missingEntry => l10n.backupErrNotArchive,
        BackupError.checksumMismatch ||
        BackupError.corruptDatabase ||
        BackupError.missingPhoto ||
        BackupError.verificationFailed => l10n.backupErrDamaged,
        BackupError.unsafeEntry ||
        BackupError.duplicateEntry ||
        BackupError.unexpectedEntry ||
        BackupError.compressedEntry ||
        BackupError.encryptedEntry => l10n.backupErrUnsafe,
        BackupError.unsupportedFormat ||
        BackupError.newerSchema => l10n.backupErrNewer,
        BackupError.wrongProfile => l10n.backupErrWrongProfile,
        BackupError.differentStore => l10n.backupErrDifferentStore,
        BackupError.tooLarge => l10n.backupErrTooLarge,
        BackupError.snapshotFailed => l10n.backupFailed,
      };

  Future<void> _backup() async {
    final l10n = AppLocalizations.of(context);
    final service = ref.read(backupServiceProvider);
    final db = ref.read(databaseProvider);
    final storeId = ref.read(localIdentityProvider).storeId;
    setState(() => _busy = l10n.backupInProgress);
    try {
      final archive = await service.createArchive(db);
      try {
        final name = service.suggestedFileName(DateTime.now());
        final saved = await ref.read(backupFilesProvider).save(archive, name);
        if (saved == null) {
          _snack(l10n.backupCancelled);
        } else {
          await recordBackupExported(
            db,
            storeId,
            saved,
            DateTime.now().toUtc(),
          );
          _snack(l10n.backupSaved(saved));
        }
      } finally {
        await service.discardStaging(archive);
      }
    } on Object {
      _snack(l10n.backupFailed);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<void> _restore() async {
    final l10n = AppLocalizations.of(context);
    final service = ref.read(backupServiceProvider);
    final db = ref.read(databaseProvider);
    final paths = ref.read(dataPathsProvider);
    final session = ref.read(sessionControllerProvider);

    final picked = await ref.read(backupFilesProvider).pick();
    if (picked == null || !mounted) return;
    setState(() => _busy = l10n.restoreChecking);
    RestoreCandidate? candidate;
    try {
      candidate = await service.prepareRestore(
        picked.open(),
        declaredLength: picked.length,
      );
    } on BackupException catch (e) {
      _snack(_errorText(l10n, e));
    } on Object {
      _snack(l10n.backupErrNotArchive);
    }
    if (candidate == null) {
      if (mounted) setState(() => _busy = null);
      return;
    }
    if (!mounted) {
      await service.discard(candidate);
      return;
    }

    setState(() => _busy = null);
    final m = candidate.manifest;
    final date = _date(
      DateTime.fromMillisecondsSinceEpoch(m.createdAtUtc, isUtc: true),
    );
    final ok = await showConfirmDialog(
      context,
      title: l10n.restoreConfirmTitle,
      body: l10n.restoreConfirmBody(m.storeName, date, m.productCount),
      confirmLabel: l10n.restoreConfirm,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (!ok || !mounted) {
      await service.discard(candidate);
      return;
    }
    setState(() => _busy = l10n.restoreInProgress);

    try {
      // A verified safety copy of the current data comes first.
      final safety = await service.createArchive(db);
      await service.keepSafetyCopy(safety);
      await service.discardStaging(safety);

      final journal = RestoreJournal(paths);
      final c = candidate;
      await session.replaceData(
        swap: () =>
            journal.swapIn(stagedDb: c.databaseFile, stagedPhotos: c.photosDir),
        rollback: journal.rollback,
        commit: () async {
          await journal.commit();
          await service.discard(c);
        },
      );
      // The root normally rebuilds the app from scratch and shows the result;
      // clear the progress in case this screen is still mounted.
      if (mounted) setState(() => _busy = null);
    } on Object {
      await service.discard(candidate);
      if (mounted) {
        _snack(l10n.restoreFailedKept);
        setState(() => _busy = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final last = ref.watch(lastBackupProvider).value;
    final busy = _busy;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.backupNote, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 12),
          Text(
            last == null ? l10n.backupNever : l10n.backupLast(_date(last)),
            key: const Key('last-backup'),
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          if (busy != null) ...[
            const LinearProgressIndicator(),
            const SizedBox(height: 8),
            Semantics(liveRegion: true, child: Text(busy)),
            const SizedBox(height: 12),
          ],
          FilledButton.icon(
            key: const Key('backup-create'),
            onPressed: busy == null ? _backup : null,
            icon: const Icon(Icons.save_alt),
            label: Text(l10n.backupCreate),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const Key('backup-restore'),
            onPressed: busy == null ? _restore : null,
            icon: const Icon(Icons.settings_backup_restore),
            label: Text(l10n.restoreAction),
          ),
          const SizedBox(height: 12),
          StatusBanner(icon: Icons.lock_open, text: l10n.backupPrivacyNote),
        ],
      ),
    );
  }
}
