import 'package:material_ui/material_ui.dart';

/// A selectable Material 3 seed accent color option in Settings.
class AccentOption {
  const AccentOption({
    required this.name,
    required this.seed,
  });

  final String name;
  final Color seed;
}

/// Curated accent colour palette choices persisted by index.
abstract final class AccentPalette {
  static const List<AccentOption> options = [
    AccentOption(name: 'Cobalt', seed: Color(0xFF2E5BE0)),
    AccentOption(name: 'Teal', seed: Color(0xFF0E7C7B)),
    AccentOption(name: 'Indigo', seed: Color(0xFF4F46E5)),
    AccentOption(name: 'Emerald', seed: Color(0xFF1F7A52)),
    AccentOption(name: 'Terracotta', seed: Color(0xFFC25B3A)),
    AccentOption(name: 'Plum', seed: Color(0xFF7E3B8A)),
    AccentOption(name: 'Amber', seed: Color(0xFFB4690E)),
    AccentOption(name: 'Rose', seed: Color(0xFFBE3455)),
  ];

  static AccentOption byIndex(int index) {
    if (index < 0 || index >= options.length) return options.first;
    return options[index];
  }

  static Color seedAt(int index) => byIndex(index).seed;
}
