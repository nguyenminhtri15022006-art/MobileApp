import 'package:material_ui/material_ui.dart';
import '../theme/spa_colors.dart';
import '../theme/spa_spacing.dart';
import '../theme/spa_typography.dart';

/// Khung bọc thích ứng:
/// - Trên điện thoại thật: tràn màn hình bình thường kèm SafeArea
/// - Trên Chrome/Windows màn rộng: căn giữa khung tham chiếu ~390–430dp
///   kèm thanh công cụ Demo (chuyển vai trò, xem UI Kit, reset dữ liệu mẫu)
class SpaResponsiveFrame extends StatelessWidget {
  const SpaResponsiveFrame({
    super.key,
    required this.child,
    this.demoToolbar,
  });

  final Widget child;
  final Widget? demoToolbar;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 520;
        if (!isWide) {
          return Column(
            children: [
              ?demoToolbar,
              Expanded(
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: demoToolbar != null,
                  child: child,
                ),
              ),
            ],
          );
        }

        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFF6E9D3), Color(0xFFFFF9EF)],
            ),
          ),
          child: Column(
            children: [
              ?demoToolbar,
              Expanded(
                child: Center(
                  child: Container(
                    width: SpaSpacing.referenceWidth + 12,
                    height: constraints.maxHeight > 900
                        ? SpaSpacing.referenceHeight
                        : constraints.maxHeight - (demoToolbar != null ? 58 : 24),
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: SpaColors.backgroundCream,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: SpaColors.goldPrimary.withValues(alpha: 0.45),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: SpaColors.textPrimary.withValues(alpha: 0.14),
                          blurRadius: 28,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: child,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Header phụ dùng chung cho các màn con có nút quay lại + thông tin nhân viên
class SpaSubHeader extends StatelessWidget {
  const SpaSubHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 6, 12, 8),
      decoration: const BoxDecoration(
        color: SpaColors.backgroundCream,
        border: Border(
          bottom: BorderSide(color: SpaColors.divider, width: 0.9),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 19),
            color: SpaColors.textPrimary,
            visualDensity: VisualDensity.compact,
          ),
          const SizedBox(width: 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SpaTypography.screenTitle.copyWith(fontSize: 18),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SpaTypography.caption,
                  ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
