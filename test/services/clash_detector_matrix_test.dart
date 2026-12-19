import 'package:classplan/core/constants/day_of_week.dart';
import 'package:classplan/data/services/clash_detector.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_fixtures.dart';

void main() {
  group('ClashDetector lane packing invariants', () {
    for (var count = 1; count <= 6; count++) {
      test('packs $count identical simultaneous classes into $count distinct lanes', () {
        final sessions = [
          for (var i = 0; i < count; i++)
            makeSession(id: i + 1, subject: 'C$i', start: 540, end: 660),
        ];
        final lanes = ClashDetector.assignColumns(sessions);
        expect(lanes.length, count);
        final usedCols = lanes.values.map((e) => e.$1).toSet();
        expect(usedCols.length, count);
        for (final pair in lanes.values) {
          expect(pair.$2, count);
        }
      });
    }

    test('disjoint clusters compute independent totalColumns', () {
      final a1 = makeSession(id: 1, start: 480, end: 540);
      final a2 = makeSession(id: 2, start: 510, end: 570);
      final b1 = makeSession(id: 3, start: 720, end: 780);
      final b2 = makeSession(id: 4, start: 720, end: 780);
      final b3 = makeSession(id: 5, start: 720, end: 780);

      final lanes = ClashDetector.assignColumns([a1, a2, b1, b2, b3]);
      expect(lanes[a1]?.$2, 2);
      expect(lanes[a2]?.$2, 2);
      expect(lanes[b1]?.$2, 3);
      expect(lanes[b2]?.$2, 3);
      expect(lanes[b3]?.$2, 3);
    });

    test('no clashes across 7 sessions placed at same slot on distinct weekdays', () {
      final sessions = [
        for (final day in DayOfWeek.values)
          makeSession(id: day.isoValue, day: day, start: 540, end: 600),
      ];
      final report = ClashDetector.detectAll(sessions);
      expect(report.hasClashes, isFalse);
      expect(report.clashingDays, isEmpty);
    });

    test('k pairwise clashes match k*(k-1)/2 for complete overlap clique', () {
      for (var k = 2; k <= 5; k++) {
        final sessions = [
          for (var i = 0; i < k; i++)
            makeSession(id: i + 1, start: 540, end: 720),
        ];
        final report = ClashDetector.detectAll(sessions);
        expect(report.clashCount, k * (k - 1) ~/ 2);
        expect(report.clashingSessionIds.length, k);
      }
    });
  });
}
