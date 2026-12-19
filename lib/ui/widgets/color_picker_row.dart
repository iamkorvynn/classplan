import 'package:material_ui/material_ui.dart';

import '../../core/icons/phosphor_icons.dart';
import '../../core/motion/motion_config.dart';
import '../../core/motion/pressable_scale.dart';
import '../../core/theme/accent_palette.dart';
import '../../core/theme/class_colors.dart';

/// Animated swatch picker for class colors (12 options).
class ClassColorPicker extends StatelessWidget {
  const ClassColorPicker({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final reduced = MotionConfig.reduceMotion(context);
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (var i = 0; i < ClassColors.palette.length; i++)
          _ColorDot(
            color: ClassColors.palette[i].swatch,
            tooltip: ClassColors.palette[i].name,
            selected: i == selectedIndex,
            reduced: reduced,
            onTap: () => onSelected(i),
          ),
      ],
    );
  }
}

/// Animated swatch picker for app theme accent seeds (8 options).
class AccentColorPicker extends StatelessWidget {
  const AccentColorPicker({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final reduced = MotionConfig.reduceMotion(context);
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (var i = 0; i < AccentPalette.options.length; i++)
          _ColorDot(
            color: AccentPalette.options[i].seed,
            tooltip: AccentPalette.options[i].name,
            selected: i == selectedIndex,
            reduced: reduced,
            size: 40,
            onTap: () => onSelected(i),
          ),
      ],
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.color,
    required this.tooltip,
    required this.selected,
    required this.reduced,
    required this.onTap,
    this.size = 34,
  });

  final Color color;
  final String tooltip;
  final bool selected;
  final bool reduced;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: PressableScale(
        pressedScale: 0.88,
        onTap: onTap,
        child: AnimatedContainer(
          duration: reduced ? Duration.zero : MotionConfig.fast,
          curve: Curves.easeOutCubic,
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: selected
                ? Border.all(
                    color: Theme.of(context).colorScheme.onSurface,
                    width: 2.5,
                  )
                : Border.all(
                    color: Colors.black.withValues(alpha: 0.12),
                    width: 1,
                  ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: AnimatedScale(
            scale: selected ? 1.0 : 0.0,
            duration: reduced ? Duration.zero : MotionConfig.fast,
            curve: Curves.easeOutBack,
            child: const Icon(
              PhosphorIcons.checkBold,
              color: Colors.white,
              size: 16,
            ),
          ),
        ),
      ),
    );
  }
}
