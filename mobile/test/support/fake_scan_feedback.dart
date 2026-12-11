import 'package:tindako/features/scanner/domain/scan_feedback.dart';

/// Records scan feedback instead of beeping or vibrating.
class RecordingScanFeedback implements ScanFeedback {
  final played = <(ScanTone, ScanFeedbackSettings)>[];

  List<ScanTone> get tones => [for (final p in played) p.$1];

  @override
  Future<void> play(ScanTone tone, ScanFeedbackSettings settings) async =>
      played.add((tone, settings));
}
