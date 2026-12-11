import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:go_router/go_router.dart';

import '../../../core/providers.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/widgets/side_drawer.dart';
import '../../../core/widgets/status_banner.dart';
import '../../../l10n/app_localizations.dart';
import '../../backup/presentation/backup_section.dart';
import '../../scanner/presentation/scanner_settings_section.dart';
import '../../store/presentation/store_providers.dart';
import '../../store/presentation/store_rename_drawer.dart';
import '../domain/app_preferences.dart';
import 'settings_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final prefs = ref.watch(currentPreferencesProvider);
    final repo = ref.watch(settingsRepositoryProvider);
    final version = ref.watch(appVersionProvider);
    final store = ref.watch(currentStoreInfoProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: SafeArea(
        child: ListView(
          key: const Key('settings-list'),
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            _SectionHeader(l10n.settingsLanguage),
            for (final language in AppLanguage.values)
              _OptionTile(
                label: switch (language) {
                  AppLanguage.filipino => l10n.languageFilipino,
                  AppLanguage.english => l10n.languageEnglish,
                },
                selected: prefs.language == language,
                onTap: () => repo.setLocale(language),
              ),
            const Divider(height: 24),
            _SectionHeader(l10n.settingsTextSize),
            _Note(l10n.textSizeNote),
            for (final size in TextSizePreference.values)
              _OptionTile(
                label: switch (size) {
                  TextSizePreference.normal => l10n.textSizeNormal,
                  TextSizePreference.large => l10n.textSizeLarge,
                  TextSizePreference.extraLarge => l10n.textSizeExtraLarge,
                },
                selected: prefs.textSize == size,
                onTap: () => repo.setTextSize(size),
              ),
            const Divider(height: 24),
            _SectionHeader(l10n.settingsMode),
            _Note(l10n.modeNote),
            for (final mode in DisplayMode.values)
              _OptionTile(
                label: switch (mode) {
                  DisplayMode.simple => l10n.modeSimple,
                  DisplayMode.owner => l10n.modeOwner,
                },
                selected: prefs.mode == mode,
                onTap: () => repo.setMode(mode),
              ),
            const Divider(height: 24),
            _SectionHeader(l10n.settingsScanner),
            const ScannerSettingsSection(),
            const Divider(height: 24),
            _SectionHeader(l10n.settingsStore),
            ListTile(
              key: const Key('store-name-tile'),
              minVerticalPadding: 12,
              title: Text(l10n.storeNameLabel),
              subtitle: Text(
                store.name,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              trailing: const Icon(Icons.edit_outlined),
              onTap: () => showSideDrawer<void>(
                context,
                builder: (_) => StoreRenameDrawer(currentName: store.name),
              ),
            ),
            ListTile(
              key: const Key('settings-categories'),
              minVerticalPadding: 12,
              leading: const Icon(Icons.category_outlined),
              title: Text(l10n.settingsCategories),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.categories),
            ),
            ListTile(
              key: const Key('settings-units'),
              minVerticalPadding: 12,
              leading: const Icon(Icons.straighten),
              title: Text(l10n.settingsUnits),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.units),
            ),
            ListTile(
              key: const Key('settings-financial'),
              minVerticalPadding: 12,
              leading: const Icon(Icons.account_balance_wallet_outlined),
              title: Text(l10n.settingsFinancial),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.financial),
            ),
            const Divider(height: 24),
            _SectionHeader(l10n.settingsBackup),
            const BackupSection(),
            const Divider(height: 24),
            _SectionHeader(l10n.settingsAbout),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                l10n.appVersion(version.value ?? '…'),
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: StatusBanner(
                icon: Icons.cloud_off,
                text: l10n.offlineOnlyNote,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
    child: Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleLarge),
    ),
  );
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
    ),
  );
}

/// A single-choice option. The check icon and the "selected" semantics flag
/// show the state, not color alone.
class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: ListTile(
        minTileHeight: 56,
        selected: selected,
        leading: Icon(
          selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
          size: 28,
        ),
        title: Text(
          label,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
