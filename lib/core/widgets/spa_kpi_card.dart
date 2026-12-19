import 'package:material_ui/material_ui.dart';
import '../theme/spa_colors.dart';
import '../theme/spa_spacing.dart';
import '../theme/spa_typography.dart';
import 'spa_card.dart';

/// Ô lối vào nhanh (4 ô: Lịch làm việc, Kỳ lương, Yêu cầu, Lịch sử công) theo Formatchinh.png
class SpaQuickShortcutTile extends StatelessWidget {
  const SpaQuickShortcutTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(SpaSpacing.radiusMd),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: SpaColors.goldTint,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: SpaColors.goldBorder.withValues(alpha: 0.9),
                      ),
                    ),
                    child: Icon(icon, size: 20, color: SpaColors.goldDeep),
                  ),
                  if (badgeCount > 0)
                    Positioned(
                      right: -4,
                      top: -4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: SpaColors.error,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          '$badgeCount',
                          style: const TextStyle(
                            fontFamily: SpaTypography.fontFamily,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: SpaTypography.caption.copyWith(
                  color: SpaColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Thẻ số liệu KPI gọn cân đối (3 thẻ theo vai trò trên Trang chủ)
class SpaKpiCard extends StatelessWidget {
  const SpaKpiCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: SpaCard(
        onTap: onTap,
        color: SpaColors.surfaceWarm,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        radius: 14,
        elevated: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 15, color: SpaColors.goldDeep),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: SpaTypography.caption.copyWith(
                      color: SpaColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                      height: 1.2,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: SpaTypography.kpiValue.copyWith(
                color: valueColor ?? SpaColors.goldDeep,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
