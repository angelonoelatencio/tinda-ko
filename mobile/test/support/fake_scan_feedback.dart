import 'package:tindako/features/scanner/domain/scan_feedback.dart';

/// Records scan feedback instead of beeping or vibrating.
class RecordingScanFeedback implements ScanFeedback {
  final played = <(ScanTone, ScanFeedbackSettings)>[];

  /// Settings test-button plays (no duplicate gate).
  final previewed = <(ScanTone, ScanFeedbackSettings)>[];
  int warmUps = 0;

  List<ScanTone> get tones => [for (final p in played) p.$1];

  @override
  Future<void> play(ScanTone tone, ScanFeedbackSettings settings) async =>
      played.add((tone, settings));

  @override
  Future<void> preview(ScanTone tone, ScanFeedbackSettings settings) async =>
      previewed.add((tone, settings));

  @override
  Future<void> warmUp() async => warmUps++;
}
