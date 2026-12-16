import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// A compact rounded icon button with a tooltip and accessible semantics.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.tooltip,
    this.size = 42,
    this.iconSize = 20,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;
  final double size;
  final double iconSize;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: SizedBox(
          width: size,
          height: size,
          child: Material(
            color: backgroundColor ?? colors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(size * 0.34),
              side: BorderSide(color: borderColor ?? colors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Icon(
                icon,
                size: iconSize,
                color: foregroundColor ?? colors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
