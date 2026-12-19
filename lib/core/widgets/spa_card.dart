import 'package:material_ui/material_ui.dart';
import '../theme/spa_colors.dart';
import '../theme/spa_spacing.dart';

class SpaCard extends StatelessWidget {
  const SpaCard({
    super.key,
    required this.child,
    this.padding = SpaSpacing.cardPadding,
    this.margin,
    this.color = SpaColors.cardSurface,
    this.borderColor = SpaColors.goldBorder,
    this.radius = SpaSpacing.radiusLg,
    this.elevated = true,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final Color color;
  final Color borderColor;
  final double radius;
  final bool elevated;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      margin: margin,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor, width: 0.9),
        boxShadow: elevated ? const [SpaColors.cardShadow] : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(radius),
        child: onTap != null
            ? InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(radius),
                splashColor: SpaColors.goldSoft.withValues(alpha: 0.4),
                highlightColor: SpaColors.goldTint.withValues(alpha: 0.4),
                child: Padding(padding: padding, child: child),
              )
            : Padding(padding: padding, child: child),
      ),
    );
    return content;
  }
}
