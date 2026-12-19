import 'package:material_ui/material_ui.dart';
import '../theme/spa_colors.dart';
import '../theme/spa_spacing.dart';
import '../theme/spa_typography.dart';

enum SpaButtonVariant { primary, secondary, danger, ghost }

class SpaButton extends StatelessWidget {
  const SpaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = SpaButtonVariant.primary,
    this.compact = false,
    this.expand = true,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final SpaButtonVariant variant;
  final bool compact;
  final bool expand;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null || loading;
    final height =
        compact ? SpaSpacing.compactButtonHeight : SpaSpacing.buttonHeight;
    final radius = compact ? SpaSpacing.radiusPill : SpaSpacing.radiusMd;

    BoxDecoration decoration;
    Color textColor;

    switch (variant) {
      case SpaButtonVariant.primary:
        decoration = BoxDecoration(
          gradient: disabled ? null : SpaColors.goldButtonGradient,
          color: disabled ? SpaColors.neutralBorder : null,
          borderRadius: BorderRadius.circular(radius),
          boxShadow: disabled
              ? null
              : [
                  BoxShadow(
                    color: SpaColors.goldDeep.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
        );
        textColor = disabled ? SpaColors.neutral : SpaColors.textOnGold;
        break;
      case SpaButtonVariant.secondary:
        decoration = BoxDecoration(
          color: disabled ? SpaColors.neutralBg : SpaColors.cardSurface,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
            color: disabled ? SpaColors.neutralBorder : SpaColors.goldPrimary,
            width: 1.1,
          ),
        );
        textColor = disabled ? SpaColors.neutral : SpaColors.goldDeep;
        break;
      case SpaButtonVariant.danger:
        decoration = BoxDecoration(
          color: disabled ? SpaColors.neutralBg : SpaColors.errorBg,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
            color: disabled ? SpaColors.neutralBorder : SpaColors.error,
            width: 1.1,
          ),
        );
        textColor = disabled ? SpaColors.neutral : SpaColors.error;
        break;
      case SpaButtonVariant.ghost:
        decoration = BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(radius),
        );
        textColor = disabled ? SpaColors.neutral : SpaColors.goldDeep;
        break;
    }

    final child = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading) ...[
          SizedBox(
            width: 15,
            height: 15,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(textColor),
            ),
          ),
          const SizedBox(width: 8),
        ] else if (icon != null) ...[
          Icon(icon, size: compact ? 15 : 17, color: textColor),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SpaTypography.button.copyWith(
              color: textColor,
              fontSize: compact ? 12.5 : 13.5,
            ),
          ),
        ),
      ],
    );

    final button = Container(
      height: height,
      decoration: decoration,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(radius),
        child: InkWell(
          onTap: disabled ? null : onPressed,
          borderRadius: BorderRadius.circular(radius),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 16),
            child: child,
          ),
        ),
      ),
    );

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
