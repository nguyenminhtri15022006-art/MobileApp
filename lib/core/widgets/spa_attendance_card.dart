import 'package:material_ui/material_ui.dart';
import '../theme/spa_colors.dart';
import '../theme/spa_spacing.dart';
import '../theme/spa_typography.dart';
import 'spa_button.dart';
import 'spa_card.dart';
import 'spa_status_badge.dart';

/// Thẻ Chấm công hôm nay nổi bật (chiều cao 116–124dp) đúng chuẩn Formatchinh.png
class SpaAttendanceCard extends StatelessWidget {
  const SpaAttendanceCard({
    super.key,
    required this.shiftName,
    required this.shiftHours,
    required this.checkInText,
    required this.statusLabel,
    required this.statusTone,
    required this.actionLabel,
    required this.actionIcon,
    required this.onAction,
    required this.onHistoryTap,
    this.actionEnabled = true,
  });

  final String shiftName;
  final String shiftHours;
  final String checkInText;
  final String statusLabel;
  final SpaBadgeTone statusTone;
  final String actionLabel;
  final IconData actionIcon;
  final VoidCallback? onAction;
  final VoidCallback onHistoryTap;
  final bool actionEnabled;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: SpaSpacing.attendanceCardMinHeight,
      ),
      child: SpaCard(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.event_available_rounded,
                  size: 18,
                  color: SpaColors.goldDeep,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    'Chấm công hôm nay',
                    style: SpaTypography.cardTitle.copyWith(fontSize: 14.5),
                  ),
                ),
                InkWell(
                  onTap: onHistoryTap,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.history_rounded,
                          size: 14,
                          color: SpaColors.goldDeep,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Lịch sử công',
                          style: SpaTypography.caption.copyWith(
                            color: SpaColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 16,
                          color: SpaColors.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_rounded,
                            size: 14,
                            color: SpaColors.textSecondary,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: RichText(
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: shiftName,
                                    style: SpaTypography.bodyMedium.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  TextSpan(
                                    text: ' · $shiftHours',
                                    style: SpaTypography.bodySecondary.copyWith(
                                      color: SpaColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.access_time_rounded,
                            size: 14,
                            color: SpaColors.textSecondary,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              checkInText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: SpaTypography.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    SpaStatusBadge(label: statusLabel, tone: statusTone),
                    const SizedBox(height: 7),
                    SizedBox(
                      width: 112,
                      child: SpaButton(
                        label: actionLabel,
                        icon: actionIcon,
                        compact: true,
                        onPressed: actionEnabled ? onAction : null,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
