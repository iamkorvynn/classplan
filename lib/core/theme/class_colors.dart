import 'package:material_ui/material_ui.dart';

/// Curated, accessible class block color option.
class ClassColorOption {
  const ClassColorOption({
    required this.name,
    required this.swatch,
  });

  final String name;
  final Color swatch;

  Color containerFor(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return Color.alphaBlend(
        swatch.withValues(alpha: 0.24),
        const Color(0xFF171A21),
      );
    }
    return Color.alphaBlend(
      swatch.withValues(alpha: 0.13),
      Colors.white,
    );
  }

  Color borderFor(Brightness brightness) {
    return swatch.withValues(alpha: brightness == Brightness.dark ? 0.45 : 0.30);
  }

  Color textFor(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return Color.alphaBlend(Colors.white.withValues(alpha: 0.36), swatch);
    }
    return Color.alphaBlend(Colors.black.withValues(alpha: 0.26), swatch);
  }
}

/// 12 harmonious colors users can assign to individual classes.
abstract final class ClassColors {
  static const List<ClassColorOption> palette = [
    ClassColorOption(name: 'Blue', swatch: Color(0xFF2E6CE6)),
    ClassColorOption(name: 'Teal', swatch: Color(0xFF0D8A88)),
    ClassColorOption(name: 'Violet', swatch: Color(0xFF6B4CE6)),
    ClassColorOption(name: 'Emerald', swatch: Color(0xFF1E8A5B)),
    ClassColorOption(name: 'Coral', swatch: Color(0xFFD95B43)),
    ClassColorOption(name: 'Amber', swatch: Color(0xFFD18210)),
    ClassColorOption(name: 'Rose', swatch: Color(0xFFC93B6B)),
    ClassColorOption(name: 'Cyan', swatch: Color(0xFF0E88B5)),
    ClassColorOption(name: 'Plum', swatch: Color(0xFF93429A)),
    ClassColorOption(name: 'Sage', swatch: Color(0xFF5C7C47)),
    ClassColorOption(name: 'Slate', swatch: Color(0xFF4B647F)),
    ClassColorOption(name: 'Crimson', swatch: Color(0xFFBA3A3A)),
  ];

  static ClassColorOption byIndex(int index) {
    final safe = index % palette.length;
    return palette[safe < 0 ? safe + palette.length : safe];
  }
}
