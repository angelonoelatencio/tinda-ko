import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

import '../domain/scan_feedback.dart';

/// Beeps from bundled WAV assets (offline) and vibration through the
/// platform haptics. Every failure is swallowed: a missing speaker or
/// muted phone must never stop a scan.
class DeviceScanFeedback implements ScanFeedback {
  DeviceScanFeedback({ScanFeedbackGate? gate})
    : _gate = gate ?? ScanFeedbackGate();

  static const foundAsset = 'sounds/scan_found.wav';
  static const unknownAsset = 'sounds/scan_unknown.wav';

  final ScanFeedbackGate _gate;
  AudioPlayer? _player;

  @override
  Future<void> play(ScanTone tone, ScanFeedbackSettings settings) async {
    if (settings.silent || !_gate.allow()) return;
    if (settings.vibration) unawaited(_vibrate(tone));
    if (settings.sound && settings.volume > 0) {
      try {
        final player = _player ??= AudioPlayer()
          ..setReleaseMode(ReleaseMode.stop);
        await player.stop();
        await player.setVolume(settings.volume / 100);
        await player.play(
          AssetSource(switch (tone) {
            ScanTone.found => foundAsset,
            ScanTone.unknown => unknownAsset,
          }),
        );
      } on Object {
        // No sound; scanning goes on.
      }
    }
  }

  Future<void> _vibrate(ScanTone tone) async {
    try {
      await HapticFeedback.mediumImpact();
      if (tone == ScanTone.unknown) {
        await Future<void>.delayed(const Duration(milliseconds: 200));
        await HapticFeedback.mediumImpact();
      }
    } on Object {
      // No vibration motor.
    }
  }

  Future<void> dispose() async {
    try {
      await _player?.dispose();
    } on Object {
      // Ignore.
    }
  }
}
