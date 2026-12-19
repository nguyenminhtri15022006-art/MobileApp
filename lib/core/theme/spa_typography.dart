import 'package:material_ui/material_ui.dart';
import 'spa_colors.dart';

/// Quy chuẩn Typography Be Vietnam Pro (mục B.7 & C.1):
/// - Tiêu đề màn hình: ~20sp
/// - Tiêu đề mục: 16sp
/// - Nội dung: 13–14sp
/// - Nhãn phụ: 10–12sp
/// - Số liệu nổi bật: 20–22sp
abstract final class SpaTypography {
  static const String fontFamily = 'BeVietnamPro';

  static const TextStyle screenTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: SpaColors.textPrimary,
    height: 1.25,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: SpaColors.textPrimary,
    height: 1.3,
  );

  static const TextStyle cardTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: SpaColors.textPrimary,
    height: 1.35,
  );

  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13.5,
    fontWeight: FontWeight.w400,
    color: SpaColors.textPrimary,
    height: 1.4,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13.5,
    fontWeight: FontWeight.w500,
    color: SpaColors.textPrimary,
    height: 1.35,
  );

  static const TextStyle bodySecondary = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: SpaColors.textSecondary,
    height: 1.4,
  );

  static const TextStyle label = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: SpaColors.textPrimary,
    height: 1.3,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: SpaColors.textSecondary,
    height: 1.3,
  );

  static const TextStyle micro = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w600,
    color: SpaColors.textSecondary,
    height: 1.25,
  );

  static const TextStyle kpiValue = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w800,
    color: SpaColors.goldDeep,
    height: 1.15,
  );

  static const TextStyle kpiValueSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w800,
    color: SpaColors.goldDeep,
    height: 1.15,
  );

  static const TextStyle button = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13.5,
    fontWeight: FontWeight.w700,
    color: SpaColors.textOnGold,
    height: 1.2,
  );

  static const TextTheme textTheme = TextTheme(
    headlineSmall: screenTitle,
    titleLarge: screenTitle,
    titleMedium: sectionTitle,
    titleSmall: cardTitle,
    bodyLarge: body,
    bodyMedium: body,
    bodySmall: bodySecondary,
    labelLarge: button,
    labelMedium: label,
    labelSmall: caption,
  );
}
