import 'package:material_ui/material_ui.dart';
import '../theme/spa_colors.dart';
import '../theme/spa_spacing.dart';
import '../theme/spa_typography.dart';
import 'spa_button.dart';

/// Bottom sheet xác nhận dùng chung (Chấm công, Ra ca, Xác nhận xóa/duyệt...)
Future<T?> showSpaBottomSheet<T>({
  required BuildContext context,
  required String title,
  String? subtitle,
  required Widget child,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: SpaColors.cardSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            left: SpaSpacing.pagePadding,
            right: SpaSpacing.pagePadding,
            top: 10,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: SpaColors.goldBorder,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: SpaTypography.sectionTitle),
                          if (subtitle != null) ...[
                            const SizedBox(height: 2),
                            Text(subtitle, style: SpaTypography.bodySecondary),
                          ],
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: SpaColors.textSecondary,
                        size: 20,
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                child,
              ],
            ),
          ),
        ),
      );
    },
  );
}

Future<bool> showSpaConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  String confirmLabel = 'Xác nhận',
  String cancelLabel = 'Quay lại',
  bool danger = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: SpaColors.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SpaSpacing.radiusLg),
        side: const BorderSide(color: SpaColors.goldBorder),
      ),
      title: Text(title, style: SpaTypography.sectionTitle),
      content: Text(message, style: SpaTypography.body),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      actions: [
        Row(
          children: [
            Expanded(
              child: SpaButton(
                label: cancelLabel,
                variant: SpaButtonVariant.secondary,
                compact: true,
                onPressed: () => Navigator.of(ctx).pop(false),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SpaButton(
                label: confirmLabel,
                variant:
                    danger ? SpaButtonVariant.danger : SpaButtonVariant.primary,
                compact: true,
                onPressed: () => Navigator.of(ctx).pop(true),
              ),
            ),
          ],
        ),
      ],
    ),
  );
  return result ?? false;
}
