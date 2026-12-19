import 'package:material_ui/material_ui.dart';
import '../theme/spa_colors.dart';
import '../theme/spa_typography.dart';
import 'spa_status_badge.dart';

/// Dòng công việc có đường nối timeline đứng đúng chuẩn Formatchinh.png
class SpaTaskTimelineTile extends StatelessWidget {
  const SpaTaskTimelineTile({
    super.key,
    required this.timeLabel,
    required this.title,
    required this.statusLabel,
    required this.statusTone,
    this.isFirst = false,
    this.isLast = false,
    this.onTap,
  });

  final String timeLabel;
  final String title;
  final String statusLabel;
  final SpaBadgeTone statusTone;
  final bool isFirst;
  final bool isLast;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 16,
                child: Column(
                  children: [
                    Expanded(
                      child: Container(
                        width: 2,
                        color: isFirst
                            ? Colors.transparent
                            : SpaColors.goldPrimary.withValues(alpha: 0.5),
                      ),
                    ),
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: SpaColors.cardSurface,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: SpaColors.goldDeep,
                          width: 2,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        width: 2,
                        color: isLast
                            ? Colors.transparent
                            : SpaColors.goldPrimary.withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                timeLabel,
                style: SpaTypography.bodyMedium.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: Text('•', style: TextStyle(color: SpaColors.goldPrimary)),
              ),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SpaTypography.bodyMedium,
                ),
              ),
              const SizedBox(width: 8),
              SpaStatusBadge(label: statusLabel, tone: statusTone),
              const SizedBox(width: 2),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: SpaColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
