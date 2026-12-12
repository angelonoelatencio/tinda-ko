import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tindako/features/scanner/data/device_scan_feedback.dart';
import 'package:tindako/features/scanner/domain/scan_feedback.dart';

// TK-SCAN-001 regression tests: assets, tone mapping, gate, player lifecycle.

class FakeTonePlayer implements TonePlayer {
  FakeTonePlayer(this.log, this.id);
  final List<String> log;
  final int id;
  bool fail = false;

  @override
  Future<void> preload(String asset) async => log.add('p$id preload $asset');

  @override
  Future<void> play(String asset, double volume) async {
    if (fail) throw StateError('no audio device');
    log.add('p$id play $asset @$volume');
  }

  @override
  Future<void> dispose() async => log.add('p$id dispose');
}

({int rate, int channels, int bits, List<int> samples}) readWav(String path) {
  final b = ByteData.sublistView(File(path).readAsBytesSync());
  String tag(int o) =>
      String.fromCharCodes([for (var i = 0; i < 4; i++) b.getUint8(o + i)]);
  expect(tag(0), 'RIFF', reason: path);
  expect(tag(8), 'WAVE', reason: path);
  expect(tag(12), 'fmt ', reason: path);
  expect(b.getUint16(20, Endian.little), 1, reason: 'PCM: $path');
  expect(tag(36), 'data', reason: path);
  final bytes = b.getUint32(40, Endian.little);
  expect(44 + bytes, b.lengthInBytes, reason: 'data size: $path');
  expect(b.getUint32(4, Endian.little), b.lengthInBytes - 8, reason: path);
  return (
    rate: b.getUint32(24, Endian.little),
    channels: b.getUint16(22, Endian.little),
    bits: b.getUint16(34, Endian.little),
    samples: [
      for (var i = 0; i < bytes ~/ 2; i++)
        b.getInt16(44 + i * 2, Endian.little),
    ],
  );
}

/// Lengths (ms) of the loud parts of a clip, split by ≥ 40 ms of quiet.
List<int> bursts(({int rate, List<int> samples}) w) {
  final out = <int>[];
  int? start;
  var quiet = 0;
  final gap = w.rate * 40 ~/ 1000;
  for (var i = 0; i < w.samples.length; i++) {
    final loud = w.samples[i].abs() > 3000;
    if (loud) {
      start ??= i;
      quiet = 0;
    } else if (start != null && ++quiet >= gap) {
      out.add((i - quiet - start) * 1000 ~/ w.rate);
      start = null;
    }
  }
  if (start != null) out.add((w.samples.length - start) * 1000 ~/ w.rate);
  return out;
}

void main() {
  const on = ScanFeedbackSettings(sound: true, volume: 80, vibration: false);

  group('assets', () {
    test('tones map to their own files, registered in pubspec', () {
      expect(
        DeviceScanFeedback.assetFor(ScanTone.found),
        'sounds/scan_found.wav',
      );
      expect(
        DeviceScanFeedback.assetFor(ScanTone.unknown),
        'sounds/scan_unknown.wav',
      );
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec, contains(RegExp(r'assets:\s*\n\s*- assets/sounds/')));
      for (final t in ScanTone.values) {
        expect(
          File('assets/${DeviceScanFeedback.assetFor(t)}').existsSync(),
          isTrue,
        );
      }
    });

    test('success: valid PCM, one high beep after a silent lead-in', () {
      final w = readWav('assets/sounds/scan_found.wav');
      expect((w.channels, w.bits), (1, 16));
      expect(w.rate, 22050);
      final b = bursts((rate: w.rate, samples: w.samples));
      expect(b, hasLength(1));
      expect(b.single, greaterThanOrEqualTo(150), reason: 'long enough');
      final lead = w.samples.indexWhere((s) => s.abs() > 3000);
      expect(lead * 1000 ~/ w.rate, inInclusiveRange(40, 100));
      // High pitch: zero crossings inside the tone ≈ 2 × frequency.
      final tone = w.samples.sublist(lead, lead + w.rate ~/ 10);
      var zc = 0;
      for (var i = 1; i < tone.length; i++) {
        if ((tone[i] >= 0) != (tone[i - 1] >= 0)) zc++;
      }
      expect(zc ~/ 2 * 10, inInclusiveRange(1400, 1800));
    });

    test('not found: valid PCM, two distinct low beeps (unchanged)', () {
      final w = readWav('assets/sounds/scan_unknown.wav');
      expect((w.channels, w.bits, w.rate), (1, 16, 22050));
      expect(bursts((rate: w.rate, samples: w.samples)), hasLength(2));
      expect(w.samples.length, 6834, reason: 'Day 2 asset kept as is');
    });
  });

  group('playback', () {
    late List<String> log;
    late List<ScanTone> vibrated;
    late List<String> diagnostics;
    late DateTime now;
    late List<FakeTonePlayer> players;
    late DeviceScanFeedback feedback;

    setUp(() {
      log = [];
      vibrated = [];
      diagnostics = [];
      players = [];
      now = DateTime.utc(2026, 12, 12, 9);
      feedback = DeviceScanFeedback(
        gate: ScanFeedbackGate(clock: () => now),
        playerFactory: () {
          final p = FakeTonePlayer(log, players.length);
          players.add(p);
          return p;
        },
        vibrate: (t) async => vibrated.add(t),
        log: diagnostics.add,
      );
    });

    test('found plays the success asset; unknown the not-found asset, '
        'each on its own player', () async {
      await feedback.play(ScanTone.found, on);
      now = now.add(const Duration(seconds: 1));
      await feedback.play(ScanTone.unknown, on);
      now = now.add(const Duration(seconds: 1));
      await feedback.play(ScanTone.found, on);
      expect(log, [
        'p0 play sounds/scan_found.wav @0.8',
        'p1 play sounds/scan_unknown.wav @0.8',
        'p0 play sounds/scan_found.wav @0.8',
      ]);
    });

    test('duplicate requests inside the gate play once; the next scan '
        'plays again', () async {
      await feedback.play(ScanTone.found, on);
      now = now.add(const Duration(milliseconds: 100));
      await feedback.play(ScanTone.found, on);
      expect(log, hasLength(1));
      // "Scan another product" a moment later is a new accepted scan.
      now = now.add(const Duration(milliseconds: 400));
      await feedback.play(ScanTone.found, on);
      expect(log, hasLength(2));
    });

    test('settings preview ignores the gate but respects settings', () async {
      await feedback.play(ScanTone.found, on);
      await feedback.preview(ScanTone.found, on);
      await feedback.preview(ScanTone.unknown, on);
      expect(log, hasLength(3));
      await feedback.preview(
        ScanTone.found,
        const ScanFeedbackSettings(sound: false, vibration: false),
      );
      expect(log, hasLength(3));
    });

    test('sound off or volume 0: no audio, vibration still works', () async {
      await feedback.play(
        ScanTone.found,
        const ScanFeedbackSettings(sound: false, vibration: true),
      );
      now = now.add(const Duration(seconds: 1));
      await feedback.play(
        ScanTone.unknown,
        const ScanFeedbackSettings(volume: 0, vibration: true),
      );
      await pumpEventQueue();
      expect(log, isEmpty);
      expect(vibrated, [ScanTone.found, ScanTone.unknown]);
    });

    test('volume follows the setting', () async {
      await feedback.play(
        ScanTone.found,
        const ScanFeedbackSettings(volume: 30, vibration: false),
      );
      expect(log.single, endsWith('@0.3'));
    });

    test(
      'a playback failure is swallowed and logged without scan data',
      () async {
        await feedback.warmUp();
        players.first.fail = true;
        await feedback.play(ScanTone.found, on);
        expect(diagnostics.single, contains('found sound failed'));
        expect(diagnostics.single, contains('StateError'));
        // The other tone is unaffected.
        now = now.add(const Duration(seconds: 1));
        await feedback.play(ScanTone.unknown, on);
        expect(log.last, 'p1 play sounds/scan_unknown.wav @0.8');
      },
    );

    test('warm-up preloads both clips; dispose releases every player and '
        'later requests are ignored', () async {
      await feedback.warmUp();
      expect(log, [
        'p0 preload sounds/scan_found.wav',
        'p1 preload sounds/scan_unknown.wav',
      ]);
      await feedback.dispose();
      expect(log.where((l) => l.endsWith('dispose')), hasLength(2));
      log.clear();
      now = now.add(const Duration(seconds: 1));
      await feedback.play(ScanTone.found, on);
      await feedback.preview(ScanTone.unknown, on);
      expect(log, isEmpty);
    });

    test('a slow first play does not block the other tone', () async {
      final f1 = feedback.play(ScanTone.unknown, on);
      now = now.add(const Duration(seconds: 1));
      final f2 = feedback.play(ScanTone.found, on);
      await Future.wait([f1, f2]);
      expect(log.toSet(), {
        'p0 play sounds/scan_unknown.wav @0.8',
        'p1 play sounds/scan_found.wav @0.8',
      });
    });
  });
}
