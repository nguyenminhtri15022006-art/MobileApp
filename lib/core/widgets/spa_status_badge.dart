import 'package:material_ui/material_ui.dart';
import '../theme/spa_colors.dart';
import '../theme/spa_spacing.dart';
import '../theme/spa_typography.dart';

/// 4 ngữ nghĩa trạng thái chuẩn theo mục B.7 (không dùng xanh lá/xanh dương):
/// - active: vàng đậm / vàng nhạt (đang làm, đã duyệt, hoàn thành, hợp lệ)
/// - warning: cam (sắp đến, chờ duyệt, chuẩn bị, đi muộn)
/// - error: đỏ (lỗi, thiếu giờ ra, từ chối, đã xóa, dưới ngưỡng)
/// - neutral: xám (chưa bắt đầu, đã ra ca, chỉ xem, trung tính)
enum SpaBadgeTone { active, warning, error, neutral, solidGold }

class SpaStatusBadge extends StatelessWidget {
  const SpaStatusBadge({
    super.key,
    required this.label,
    this.tone = SpaBadgeTone.active,
    this.icon,
    this.showDot = false,
  });

  final String label;
  final SpaBadgeTone tone;
  final IconData? icon;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    late final Color bg;
    late final Color fg;
    late final Color border;

    switch (tone) {
      case SpaBadgeTone.active:
        bg = SpaColors.activeBg;
        fg = SpaColors.active;
        border = SpaColors.activeBorder;
        break;
      case SpaBadgeTone.solidGold:
        bg = SpaColors.goldPrimary;
        fg = SpaColors.textOnGold;
        border = SpaColors.goldDeep;
        break;
      case SpaBadgeTone.warning:
        bg = SpaColors.warningBg;
        fg = SpaColors.warning;
        border = SpaColors.warningBorder;
        break;
      case SpaBadgeTone.error:
        bg = SpaColors.errorBg;
        fg = SpaColors.error;
        border = SpaColors.errorBorder;
        break;
      case SpaBadgeTone.neutral:
        bg = SpaColors.neutralBg;
        fg = SpaColors.neutral;
        border = SpaColors.neutralBorder;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(SpaSpacing.radiusPill),
        border: Border.all(color: border, width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
          ] else if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SpaTypography.caption.copyWith(
                color: fg,
                fontWeight: FontWeight.w700,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
