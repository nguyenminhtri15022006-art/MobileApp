import 'package:material_ui/material_ui.dart';
import '../theme/spa_colors.dart';
import '../theme/spa_spacing.dart';
import '../theme/spa_typography.dart';
import 'spa_card.dart';
import 'spa_status_badge.dart';

/// Component dòng chi tiết trước → sau dùng chung (Sửa công, Đổi lịch, Đề xuất lương, Nhật ký)
class SpaBeforeAfterRow extends StatelessWidget {
  const SpaBeforeAfterRow({
    super.key,
    required this.label,
    required this.beforeValue,
    required this.afterValue,
  });

  final String label;
  final String beforeValue;
  final String afterValue;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 104,
            child: Text(label, style: SpaTypography.bodySecondary),
          ),
          Expanded(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              runSpacing: 2,
              children: [
                Text(
                  beforeValue,
                  style: SpaTypography.bodySecondary.copyWith(
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 14,
                  color: SpaColors.goldDeep,
                ),
                Text(
                  afterValue,
                  style: SpaTypography.bodyMedium.copyWith(
                    color: SpaColors.goldDeep,
                    fontWeight: FontWeight.w700,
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

/// Component lịch sử đề xuất dùng chung (CH04 / NT53: lương chức vụ, phụ cấp, phạt, lễ, tăng ca)
class SpaPolicyHistoryCard extends StatelessWidget {
  const SpaPolicyHistoryCard({
    super.key,
    required this.code,
    required this.title,
    required this.subtitle,
    required this.beforeValue,
    required this.afterValue,
    required this.effectiveDateLabel,
    required this.proposerLabel,
    required this.statusLabel,
    required this.statusTone,
    this.onTap,
  });

  final String code;
  final String title;
  final String subtitle;
  final String beforeValue;
  final String afterValue;
  final String effectiveDateLabel;
  final String proposerLabel;
  final String statusLabel;
  final SpaBadgeTone statusTone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SpaCard(
      onTap: onTap,
      padding: const EdgeInsets.all(13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: SpaColors.surfaceWarm,
                  borderRadius: BorderRadius.circular(SpaSpacing.radiusSm),
                  border: Border.all(color: SpaColors.goldBorder),
                ),
                child: Text(
                  code,
                  style: SpaTypography.micro.copyWith(
                    color: SpaColors.goldDeep,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SpaTypography.cardTitle,
                ),
              ),
              const SizedBox(width: 6),
              SpaStatusBadge(label: statusLabel, tone: statusTone),
            ],
          ),
          const SizedBox(height: 6),
          Text(subtitle, style: SpaTypography.caption),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: SpaColors.backgroundCream,
              borderRadius: BorderRadius.circular(SpaSpacing.radiusSm),
              border: Border.all(color: SpaColors.divider),
            ),
            child: Row(
              children: [
                Text(beforeValue, style: SpaTypography.bodySecondary),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 14,
                    color: SpaColors.goldDeep,
                  ),
                ),
                Expanded(
                  child: Text(
                    afterValue,
                    style: SpaTypography.bodyMedium.copyWith(
                      color: SpaColors.goldDeep,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Hiệu lực: $effectiveDateLabel · $proposerLabel',
                  style: SpaTypography.caption,
                ),
              ),
              if (onTap != null)
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: SpaColors.textSecondary,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
