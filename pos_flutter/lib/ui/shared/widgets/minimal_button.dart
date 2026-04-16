import 'package:flutter/material.dart';
import '../../core/colors.dart';
import '../../core/typography.dart';

enum MinimalButtonType { primary, secondary, outline }

class MinimalButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final MinimalButtonType type;
  final IconData? icon;
  final bool isLoading;

  const MinimalButton({
    super.key,
    required this.label,
    this.onTap,
    this.type = MinimalButtonType.primary,
    this.icon,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool isEnabled = onTap != null && !isLoading;

    Color backgroundColor;
    Color foregroundColor;
    BorderSide borderSide = BorderSide.none;

    switch (type) {
      case MinimalButtonType.primary:
        backgroundColor = AppColors.accent;
        foregroundColor = AppColors.background;
        break;
      case MinimalButtonType.secondary:
        backgroundColor = AppColors.surface;
        foregroundColor = AppColors.textPrimary;
        break;
      case MinimalButtonType.outline:
        backgroundColor = Colors.transparent;
        foregroundColor = AppColors.textPrimary;
        borderSide = const BorderSide(color: AppColors.border, width: 1);
        break;
    }

    if (!isEnabled) {
      backgroundColor = backgroundColor.withOpacity(0.5);
      foregroundColor = foregroundColor.withOpacity(0.5);
    }

    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: isEnabled ? onTap : null,
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.fromBorderSide(borderSide),
          ),
          child: Center(
            child: isLoading
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(foregroundColor),
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, color: foregroundColor, size: 20),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(
                          label,
                          style: AppTypography.body.copyWith(
                            color: foregroundColor,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
