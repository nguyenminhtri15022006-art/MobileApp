import 'package:material_ui/material_ui.dart';
import '../theme/spa_colors.dart';
import '../theme/spa_spacing.dart';
import '../theme/spa_typography.dart';
import 'spa_button.dart';

class SpaEmptyState extends StatelessWidget {
  const SpaEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: SpaColors.goldTint,
                shape: BoxShape.circle,
                border: Border.all(color: SpaColors.goldBorder),
              ),
              child: Icon(icon, size: 26, color: SpaColors.goldDeep),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: SpaTypography.sectionTitle.copyWith(fontSize: 15),
            ),
            const SizedBox(height: 6),
            Text(
              description,
              textAlign: TextAlign.center,
              style: SpaTypography.bodySecondary,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 14),
              SpaButton(
                label: actionLabel!,
                onPressed: onAction,
                compact: true,
                expand: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

enum SpaNoticeTone { info, warning, error }

class SpaNoticeBanner extends StatelessWidget {
  const SpaNoticeBanner({
    super.key,
    required this.message,
    this.title,
    this.tone = SpaNoticeTone.info,
    this.icon,
  });

  final String message;
  final String? title;
  final SpaNoticeTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    late final Color bg;
    late final Color border;
    late final Color accent;
    late final IconData defaultIcon;

    switch (tone) {
      case SpaNoticeTone.info:
        bg = SpaColors.goldTint;
        border = SpaColors.goldBorder;
        accent = SpaColors.goldDeep;
        defaultIcon = Icons.info_outline_rounded;
        break;
      case SpaNoticeTone.warning:
        bg = SpaColors.warningBg;
        border = SpaColors.warningBorder;
        accent = SpaColors.warning;
        defaultIcon = Icons.warning_amber_rounded;
        break;
      case SpaNoticeTone.error:
        bg = SpaColors.errorBg;
        border = SpaColors.errorBorder;
        accent = SpaColors.error;
        defaultIcon = Icons.error_outline_rounded;
        break;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(SpaSpacing.radiusMd),
        border: Border.all(color: border, width: 0.9),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon ?? defaultIcon, size: 18, color: accent),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) ...[
                  Text(
                    title!,
                    style: SpaTypography.label.copyWith(color: accent),
                  ),
                  const SizedBox(height: 2),
                ],
                Text(
                  message,
                  style: SpaTypography.bodySecondary.copyWith(
                    color: SpaColors.textPrimary,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
