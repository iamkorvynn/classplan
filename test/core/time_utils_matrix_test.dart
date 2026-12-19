import 'package:classplan/core/utils/time_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TimeUtils 24h axis matrix', () {
    for (var h = 0; h < 24; h++) {
      test('hour $h formats cleanly in both 24h and 12h modes', () {
        final h24 = TimeUtils.formatHourAxis(h, use24Hour: true);
        final h12 = TimeUtils.formatHourAxis(h, use24Hour: false);
        expect(h24, '${h.toString().padLeft(2, '0')}:00');
        expect(h12, endsWith(h < 12 ? 'AM' : 'PM'));
      });
    }
  });

  group('TimeUtils formatMinutes boundary matrix', () {
    final samples = <int, (String, String)>{
      0: ('12:00 AM', '00:00'),
      1: ('12:01 AM', '00:01'),
      59: ('12:59 AM', '00:59'),
      60: ('1:00 AM', '01:00'),
      360: ('6:00 AM', '06:00'),
      540: ('9:00 AM', '09:00'),
      719: ('11:59 AM', '11:59'),
      720: ('12:00 PM', '12:00'),
      721: ('12:01 PM', '12:01'),
      779: ('12:59 PM', '12:59'),
      780: ('1:00 PM', '13:00'),
      1020: ('5:00 PM', '17:00'),
      1260: ('9:00 PM', '21:00'),
      1439: ('11:59 PM', '23:59'),
    };
    for (final entry in samples.entries) {
      test('minute ${entry.key} formats as ${entry.value.$1} / ${entry.value.$2}', () {
        expect(TimeUtils.formatMinutes(entry.key, use24Hour: false), entry.value.$1);
        expect(TimeUtils.formatMinutes(entry.key, use24Hour: true), entry.value.$2);
      });
    }
  });

  group('TimeUtils snapMinutes step invariants', () {
    for (final step in [1, 5, 10, 15, 30, 60]) {
      test('snapMinutes with step=$step snaps multiples cleanly', () {
        for (final base in [0, 60, 540, 720, 1080]) {
          expect(TimeUtils.snapMinutes(base, step: step), base);
        }
        final snapped = TimeUtils.snapMinutes(544, step: step);
        expect(snapped % step, 0);
        expect(snapped, inInclusiveRange(0, 1439));
      });
    }
  });

  group('TimeUtils overlap symmetry invariants', () {
    final pairs = [
      (480, 540, 540, 600, false, 0),
      (480, 570, 540, 600, true, 30),
      (480, 600, 500, 560, true, 60),
      (480, 600, 480, 600, true, 120),
      (480, 510, 600, 660, false, 0),
      (540, 555, 554, 570, true, 1),
    ];
    for (final p in pairs) {
      test('interval [${p.$1},${p.$2}) vs [${p.$3},${p.$4}) overlap=${p.$6}', () {
        expect(TimeUtils.intervalsOverlap(p.$1, p.$2, p.$3, p.$4), p.$5);
        expect(TimeUtils.intervalsOverlap(p.$3, p.$4, p.$1, p.$2), p.$5);
        expect(TimeUtils.overlapMinutes(p.$1, p.$2, p.$3, p.$4), p.$6);
        expect(TimeUtils.overlapMinutes(p.$3, p.$4, p.$1, p.$2), p.$6);
      });
    }
  });
}
