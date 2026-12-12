import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../domain/scan_feedback.dart';

/// Plays one bundled clip. A seam so tests can check what is played and
/// when players are created and disposed, without a platform channel.
abstract class TonePlayer {
  /// Copies the asset to the audio cache ahead of the first scan.
  Future<void> preload(String asset);

  /// Plays [asset] from its start at [volume] (0–1).
  Future<void> play(String asset, double volume);

  Future<void> dispose();
}

/// [TonePlayer] on audioplayers.
///
/// TK-SCAN-001: each play starts a **fresh** native player
/// ([ReleaseMode.release]: stop releases it, the next play prepares the
/// clip again) instead of stop → seek(0) → start on a finished one, and
/// each tone has its own player, so the two clips never swap sources on
/// one Android MediaPlayer. Audio focus is a short "duck others" request,
/// so a beep never takes over the phone's music.
class AudioplayersTonePlayer implements TonePlayer {
  AudioplayersTonePlayer();

  AudioPlayer? _player;

  Future<AudioPlayer> _ready() async {
    final existing = _player;
    if (existing != null) return existing;
    final p = _player = AudioPlayer();
    await p.setReleaseMode(ReleaseMode.release);
    await p.setAudioContext(
      AudioContextConfig(focus: AudioContextConfigFocus.duckOthers).build(),
    );
    return p;
  }

  @override
  Future<void> preload(String asset) => AudioCache.instance.load(asset);

  @override
  Future<void> play(String asset, double volume) async {
    final p = await _ready();
    await p.stop();
    await p.play(AssetSource(asset), volume: volume);
  }

  @override
  Future<void> dispose() async => _player?.dispose();
}

/// Beeps from bundled WAV assets (offline) and vibration through the
/// platform haptics. Every failure is swallowed: a missing speaker or
/// muted phone must never stop a scan. Failures are reported to [log]
/// (debug builds only by default), naming the tone and the error, never
/// the scanned code or product.
class DeviceScanFeedback implements ScanFeedback {
  DeviceScanFeedback({
    ScanFeedbackGate? gate,
    TonePlayer Function()? playerFactory,
    Future<void> Function(ScanTone tone)? vibrate,
    void Function(String message)? log,
  }) : _gate = gate ?? ScanFeedbackGate(),
       _newPlayer = playerFactory ?? AudioplayersTonePlayer.new,
       _vibrate = vibrate ?? _haptics,
       _log = log ?? _debugLog;

  /// Asset keys relative to `assets/` (audioplayers' cache prefix).
  static const foundAsset = 'sounds/scan_found.wav';
  static const unknownAsset = 'sounds/scan_unknown.wav';

  static String assetFor(ScanTone tone) => switch (tone) {
    ScanTone.found => foundAsset,
    ScanTone.unknown => unknownAsset,
  };

  final ScanFeedbackGate _gate;
  final TonePlayer Function() _newPlayer;
  final Future<void> Function(ScanTone) _vibrate;
  final void Function(String) _log;

  /// One player per tone, created on first use.
  final _players = <ScanTone, TonePlayer>{};
  bool _disposed = false;

  TonePlayer _playerFor(ScanTone tone) =>
      _players.putIfAbsent(tone, _newPlayer);

  @override
  Future<void> warmUp() async {
    if (_disposed) return;
    for (final tone in ScanTone.values) {
      try {
        await _playerFor(tone).preload(assetFor(tone));
      } on Object catch (e) {
        _log('scan feedback: ${tone.name} preload failed (${e.runtimeType})');
      }
    }
  }

  @override
  Future<void> play(ScanTone tone, ScanFeedbackSettings settings) async {
    if (_disposed || settings.silent || !_gate.allow()) return;
    await _emit(tone, settings);
  }

  @override
  Future<void> preview(ScanTone tone, ScanFeedbackSettings settings) async {
    if (_disposed || settings.silent) return;
    await _emit(tone, settings);
  }

  Future<void> _emit(ScanTone tone, ScanFeedbackSettings settings) async {
    if (settings.vibration) unawaited(_safeVibrate(tone));
    if (!settings.sound || settings.volume <= 0) return;
    try {
      await _playerFor(tone).play(assetFor(tone), settings.volume / 100);
    } on Object catch (e) {
      // No sound; scanning goes on.
      _log('scan feedback: ${tone.name} sound failed (${e.runtimeType}): $e');
    }
  }

  Future<void> _safeVibrate(ScanTone tone) async {
    try {
      await _vibrate(tone);
    } on Object catch (e) {
      _log('scan feedback: vibration failed (${e.runtimeType})');
    }
  }

  static Future<void> _haptics(ScanTone tone) async {
    await HapticFeedback.mediumImpact();
    if (tone == ScanTone.unknown) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      await HapticFeedback.mediumImpact();
    }
  }

  static void _debugLog(String message) {
    if (kDebugMode) debugPrint(message);
  }

  Future<void> dispose() async {
    _disposed = true;
    final players = _players.values.toList();
    _players.clear();
    for (final p in players) {
      try {
        await p.dispose();
      } on Object catch (e) {
        _log('scan feedback: dispose failed (${e.runtimeType})');
      }
    }
  }
}
