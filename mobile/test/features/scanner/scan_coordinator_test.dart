import 'package:flutter_test/flutter_test.dart';
import 'package:tindako/features/scanner/domain/barcode_codes.dart';
import 'package:tindako/features/scanner/domain/scan_coordinator.dart';

void main() {
  group('barcode forms', () {
    test('leading zeros kept; UPC-A ↔ EAN-13 equivalence only', () {
      expect(BarcodeCodes.normalize('  0048000123456 '), '0048000123456');
      expect(BarcodeCodes.normalize('   '), isNull);
      expect(BarcodeCodes.forms('048000123456'), [
        '048000123456',
        '0048000123456',
      ]);
      expect(BarcodeCodes.forms('0048000123456'), [
        '0048000123456',
        '048000123456',
      ]);
      expect(BarcodeCodes.forms('4800016644290'), ['4800016644290']);
      expect(BarcodeCodes.forms('01234565'), [
        '01234565',
      ], reason: 'UPC-E/EAN-8 not expanded');
      expect(BarcodeCodes.forms('DEMO-NOODLE-001'), ['DEMO-NOODLE-001']);
    });
  });

  group('scan coordinator', () {
    test('locks after the first accepted code; repeated frames ignored', () {
      final c = ScanCoordinator()..start();
      expect(
        c.onDetections(const [DetectedCode('', ScanFormat.ean13)]),
        isNull,
      );
      expect(
        c.onDetections(const [DetectedCode('x', ScanFormat.other)]),
        isNull,
      );
      expect(
        c.onDetections(const [DetectedCode('4800016644290', ScanFormat.ean13)]),
        '4800016644290',
      );
      expect(c.phase, ScanPhase.locked);
      for (var i = 0; i < 5; i++) {
        expect(
          c.onDetections(const [
            DetectedCode('4800016644290', ScanFormat.ean13),
          ]),
          isNull,
        );
      }
      c.rearm();
      expect(
        c.onDetections(const [DetectedCode('123', ScanFormat.code128)]),
        '123',
      );
    });

    test('stop ignores detections; stale lookups are dropped', () async {
      final c = ScanCoordinator()..start();
      c.onDetections(const [DetectedCode('a', ScanFormat.code128)]);
      final stale = c.guard(() async => 'result for a');
      c.rearm();
      expect(await stale, isNull);
      expect(await c.guard(() async => 'fresh'), 'fresh');
      c.stop();
      expect(
        c.onDetections(const [DetectedCode('b', ScanFormat.code128)]),
        isNull,
      );
      c.rearm();
      expect(
        c.phase,
        ScanPhase.stopped,
        reason: 'rearm after stop needs start',
      );
    });
  });

  group('continuous (POS)', () {
    List<DetectedCode> frame(List<String> codes) => [
      for (final c in codes) DetectedCode(c, ScanFormat.ean13),
    ];

    test('a code held in view is accepted once', () {
      final c = ScanCoordinator()..start();
      expect(c.onDetections(frame(['A'])), 'A');
      c.rearmContinuous();
      for (var i = 0; i < 20; i++) {
        expect(c.onDetections(frame(['A'])), isNull);
      }
      expect(c.suppressed, {'A'});
    });

    test('the same code counts again after it left the view', () {
      final c = ScanCoordinator()..start();
      c.onDetections(frame(['A']));
      c.rearmContinuous();
      expect(c.onDetections(frame([])), isNull);
      expect(c.suppressed, isEmpty);
      expect(c.onDetections(frame(['A'])), 'A');
    });

    test('rapid distinct codes are each accepted', () {
      final c = ScanCoordinator()..start();
      expect(c.onDetections(frame(['A'])), 'A');
      c.rearmContinuous();
      expect(c.onDetections(frame(['A', 'B'])), 'B');
      c.rearmContinuous();
      // Both still in view: neither is added again.
      expect(c.onDetections(frame(['A', 'B'])), isNull);
      expect(c.onDetections(frame(['B', 'C'])), 'C');
      c.rearmContinuous();
      // A left the view in the previous frame.
      expect(c.onDetections(frame(['A'])), 'A');
    });

    test('an explicit rearm accepts the same code at once', () {
      final c = ScanCoordinator()..start();
      c.onDetections(frame(['A']));
      c.rearmContinuous();
      c.rearm();
      expect(c.onDetections(frame(['A'])), 'A');
    });

    test('a stale lookup is dropped after continuing', () async {
      final c = ScanCoordinator()..start();
      c.onDetections(frame(['A']));
      final pending = c.guard(() async => 'A result');
      c.rearmContinuous();
      expect(await pending, isNull);
    });
  });
}
