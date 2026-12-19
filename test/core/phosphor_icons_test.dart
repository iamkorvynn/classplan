import 'package:classplan/core/icons/phosphor_icons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('PhosphorIcons registry', () {
    test('regular, fill, bold, and light icons use bundled Phosphor families', () {
      expect(PhosphorIcons.house.fontFamily, 'ClassPlanPhosphor');
      expect(PhosphorIcons.houseFill.fontFamily, 'ClassPlanPhosphorFill');
      expect(PhosphorIcons.plusBold.fontFamily, 'ClassPlanPhosphorBold');
      expect(PhosphorIcons.calendarBlankLight.fontFamily, 'ClassPlanPhosphorLight');
    });

    test('all core navigation icons declare positive codePoints', () {
      const icons = <IconData>[
        PhosphorIcons.house,
        PhosphorIcons.houseFill,
        PhosphorIcons.calendarDots,
        PhosphorIcons.calendarDotsFill,
        PhosphorIcons.books,
        PhosphorIcons.booksFill,
        PhosphorIcons.chartBar,
        PhosphorIcons.chartBarFill,
        PhosphorIcons.magnifyingGlass,
        PhosphorIcons.gearSix,
        PhosphorIcons.plusBold,
        PhosphorIcons.bellRinging,
        PhosphorIcons.bellSlash,
        PhosphorIcons.warningFill,
        PhosphorIcons.trash,
        PhosphorIcons.pencilSimple,
      ];
      for (final icon in icons) {
        expect(icon.codePoint, greaterThan(0));
        expect(icon.fontFamily, startsWith('ClassPlanPhosphor'));
      }
    });

    testWidgets('renders Phosphor icon widget without throwing', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Icon(PhosphorIcons.calendarDotsFill, size: 24),
          ),
        ),
      );
      expect(find.byIcon(PhosphorIcons.calendarDotsFill), findsOneWidget);
    });
  });
}
