import 'package:material_ui/material_ui.dart';

/// Quy chuẩn kích thước & khoảng cách (khung tham chiếu 390 x 844dp, lề ngang 16dp)
abstract final class SpaSpacing {
  static const double referenceWidth = 390;
  static const double referenceHeight = 844;

  static const double pagePadding = 16;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;

  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusPill = 999;

  // Kích thước chuẩn cố định theo mục B.7
  static const double attendanceCardMinHeight = 116;
  static const double attendanceCardMaxHeight = 124;
  static const double bottomNavHeight = 68; // trong khoảng 64–72dp
  static const double buttonHeight = 44;
  static const double compactButtonHeight = 36;

  static const EdgeInsets pageHorizontal =
      EdgeInsets.symmetric(horizontal: pagePadding);
  static const EdgeInsets cardPadding = EdgeInsets.all(14);
}
