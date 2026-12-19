import 'package:classplan/core/utils/time_utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('TimeUtils conversions', () {
    test('toMinutes converts TimeOfDay accurately', () {
      expect(TimeUtils.toMinutes(const TimeOfDay(hour: 0, minute: 0)), 0);
      expect(TimeUtils.toMinutes(const TimeOfDay(hour: 9, minute: 30)), 570);
      expect(TimeUtils.toMinutes(const TimeOfDay(hour: 14, minute: 45)), 885);
      expect(TimeUtils.toMinutes(const TimeOfDay(hour: 23, minute: 59)), 1439);
    });

    test('fromMinutes clamps out-of-range values', () {
      expect(TimeUtils.fromMinutes(-50), const TimeOfDay(hour: 0, minute: 0));
      expect(TimeUtils.fromMinutes(0), const TimeOfDay(hour: 0, minute: 0));
      expect(TimeUtils.fromMinutes(785), const TimeOfDay(hour: 13, minute: 5));
      expect(TimeUtils.fromMinutes(1439), const TimeOfDay(hour: 23, minute: 59));
      expect(TimeUtils.fromMinutes(1500), const TimeOfDay(hour: 23, minute: 59));
    });

    test('fromDateTime extracts hour and minute only', () {
      expect(TimeUtils.fromDateTime(DateTime(2026, 12, 19, 8, 15, 42)), 495);
      expect(TimeUtils.fromDateTime(DateTime(2026, 12, 19, 0, 0, 59)), 0);
      expect(TimeUtils.fromDateTime(DateTime(2026, 12, 19, 23, 59, 0)), 1439);
    });

    test('roundtrip fromMinutes and toMinutes preserves valid values', () {
      for (final m in [0, 15, 90, 540, 720, 975, 1200, 1439]) {
        expect(TimeUtils.toMinutes(TimeUtils.fromMinutes(m)), m);
      }
    });
  });

  group('TimeUtils formatting', () {
    test('formatMinutes 12-hour handles midnight, noon, AM, PM', () {
      expect(TimeUtils.formatMinutes(0), '12:00 AM');
      expect(TimeUtils.formatMinutes(5), '12:05 AM');
      expect(TimeUtils.formatMinutes(9 * 60), '9:00 AM');
      expect(TimeUtils.formatMinutes(11 * 60 + 59), '11:59 AM');
      expect(TimeUtils.formatMinutes(12 * 60), '12:00 PM');
      expect(TimeUtils.formatMinutes(12 * 60 + 30), '12:30 PM');
      expect(TimeUtils.formatMinutes(15 * 60 + 5), '3:05 PM');
      expect(TimeUtils.formatMinutes(23 * 60 + 59), '11:59 PM');
    });

    test('formatMinutes 24-hour pads hours and minutes', () {
      expect(TimeUtils.formatMinutes(0, use24Hour: true), '00:00');
      expect(TimeUtils.formatMinutes(9 * 60 + 5, use24Hour: true), '09:05');
      expect(TimeUtils.formatMinutes(12 * 60, use24Hour: true), '12:00');
      expect(TimeUtils.formatMinutes(14 * 60 + 30, use24Hour: true), '14:30');
      expect(TimeUtils.formatMinutes(23 * 60 + 59, use24Hour: true), '23:59');
    });

    test('formatHourAxis handles 12-hour and 24-hour modes', () {
      expect(TimeUtils.formatHourAxis(0), '12 AM');
      expect(TimeUtils.formatHourAxis(7), '7 AM');
      expect(TimeUtils.formatHourAxis(12), '12 PM');
      expect(TimeUtils.formatHourAxis(19), '7 PM');
      expect(TimeUtils.formatHourAxis(0, use24Hour: true), '00:00');
      expect(TimeUtils.formatHourAxis(9, use24Hour: true), '09:00');
      expect(TimeUtils.formatHourAxis(17, use24Hour: true), '17:00');
      expect(TimeUtils.formatHourAxis(29, use24Hour: true), '23:00');
      expect(TimeUtils.formatHourAxis(-3), '12 AM');
    });

    test('formatTimeOfDay delegates properly', () {
      const tod = TimeOfDay(hour: 16, minute: 20);
      expect(TimeUtils.formatTimeOfDay(tod), '4:20 PM');
      expect(TimeUtils.formatTimeOfDay(tod, use24Hour: true), '16:20');
    });

    test('formatRange builds en-dash interval label', () {
      expect(
        TimeUtils.formatRange(9 * 60, 10 * 60 + 30),
        '9:00 AM – 10:30 AM',
      );
      expect(
        TimeUtils.formatRange(9 * 60, 10 * 60 + 30, use24Hour: true),
        '09:00 – 10:30',
      );
    });

    test('formatDuration formats minutes, hours, and mixed', () {
      expect(TimeUtils.formatDuration(-5), '0m');
      expect(TimeUtils.formatDuration(0), '0m');
      expect(TimeUtils.formatDuration(45), '45m');
      expect(TimeUtils.formatDuration(60), '1h');
      expect(TimeUtils.formatDuration(120), '2h');
      expect(TimeUtils.formatDuration(90), '1h 30m');
      expect(TimeUtils.formatDuration(185), '3h 5m');
    });

    test('formatHoursDecimal formats exact and fractional hours', () {
      expect(TimeUtils.formatHoursDecimal(0), '0h');
      expect(TimeUtils.formatHoursDecimal(-10), '0h');
      expect(TimeUtils.formatHoursDecimal(60), '1h');
      expect(TimeUtils.formatHoursDecimal(90), '1.5h');
      expect(TimeUtils.formatHoursDecimal(120), '2h');
      expect(TimeUtils.formatHoursDecimal(135), '2.3h');
      expect(TimeUtils.formatHoursDecimal(61), '1h');
    });
  });

  group('TimeUtils snapping and interval overlap', () {
    test('snapMinutes rounds to nearest step and clamps', () {
      expect(TimeUtils.snapMinutes(542), 540);
      expect(TimeUtils.snapMinutes(543), 545);
      expect(TimeUtils.snapMinutes(547, step: 15), 540);
      expect(TimeUtils.snapMinutes(550, step: 15), 555);
      expect(TimeUtils.snapMinutes(1445), 1439);
      expect(TimeUtils.snapMinutes(-10), 0);
      expect(TimeUtils.snapMinutes(542, step: 1), 542);
    });

    test('intervalsOverlap treats touching endpoints as non-overlapping', () {
      expect(TimeUtils.intervalsOverlap(540, 600, 600, 660), isFalse);
      expect(TimeUtils.intervalsOverlap(600, 660, 540, 600), isFalse);
    });

    test('intervalsOverlap detects partial, identical, and contained overlaps', () {
      expect(TimeUtils.intervalsOverlap(540, 600, 570, 630), isTrue);
      expect(TimeUtils.intervalsOverlap(540, 600, 540, 600), isTrue);
      expect(TimeUtils.intervalsOverlap(540, 720, 600, 660), isTrue);
      expect(TimeUtils.intervalsOverlap(600, 660, 540, 720), isTrue);
      expect(TimeUtils.intervalsOverlap(540, 599, 600, 660), isFalse);
    });

    test('overlapMinutes computes exact intersection length', () {
      expect(TimeUtils.overlapMinutes(540, 600, 600, 660), 0);
      expect(TimeUtils.overlapMinutes(540, 600, 570, 630), 30);
      expect(TimeUtils.overlapMinutes(540, 720, 600, 660), 60);
      expect(TimeUtils.overlapMinutes(600, 660, 540, 720), 60);
      expect(TimeUtils.overlapMinutes(540, 600, 700, 800), 0);
    });
  });
}
