import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../settings/presentation/settings_providers.dart';
import '../domain/scan_feedback.dart';
import 'scanner_providers.dart';

/// Settings → Scanner: beep on/off, beep volume, vibration, and a test.
class ScannerSettingsSection extends ConsumerStatefulWidget {
  const ScannerSettingsSection({super.key});

  @override
  ConsumerState<ScannerSettingsSection> createState() =>
      _ScannerSettingsSectionState();
}

class _ScannerSettingsSectionState
    extends ConsumerState<ScannerSettingsSection> {
  /// Slider value while dragging; saved once on release.
  double? _dragVolume;

  Future<void> _test() async {
    final feedback = ref.read(scanFeedbackProvider);
    final settings = ref.read(scanFeedbackSettingsProvider);
    await feedback.play(ScanTone.found, settings);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    await feedback.play(ScanTone.unknown, settings);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final settings = ref.watch(scanFeedbackSettingsProvider);
    final repo = ref.read(settingsRepositoryProvider);
    final volume = _dragVolume ?? settings.volume.toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
          child: Text(
            l10n.scanFeedbackNote,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        SwitchListTile(
          key: const Key('settings-scan-sound'),
          minTileHeight: 56,
          title: Text(l10n.scanSoundSetting),
          value: settings.sound,
          onChanged: repo.setScanSound,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: Text(
            '${l10n.scanVolumeSetting}: '
            '${l10n.scanVolumeValue(volume.round())}',
            style: theme.textTheme.titleMedium,
          ),
        ),
        Slider(
          key: const Key('settings-scan-volume'),
          value: volume,
          max: 100,
          divisions: 10,
          label: l10n.scanVolumeValue(volume.round()),
          semanticFormatterCallback: (v) => l10n.scanVolumeValue(v.round()),
          onChanged: settings.sound
              ? (v) => setState(() => _dragVolume = v)
              : null,
          onChangeEnd: (v) async {
            await repo.setScanVolume(v.round());
            if (mounted) setState(() => _dragVolume = null);
          },
        ),
        SwitchListTile(
          key: const Key('settings-scan-vibration'),
          minTileHeight: 56,
          title: Text(l10n.scanVibrationSetting),
          value: settings.vibration,
          onChanged: repo.setScanVibration,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: OutlinedButton.icon(
            key: const Key('settings-scan-test'),
            onPressed: () => unawaited(_test()),
            icon: const Icon(Icons.volume_up_outlined),
            label: Text(l10n.scanTestSound),
          ),
        ),
      ],
    );
  }
}
