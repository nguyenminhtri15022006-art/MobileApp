import 'package:material_ui/material_ui.dart';

/// Design Tokens: Bảng màu chuẩn vàng–kem của Spa Bảo Thy
/// Dựa trên Formatchinh.png và mục B.7 / C.1 (không dùng xanh lá/xanh dương chủ đạo).
abstract final class SpaColors {
  // Primary Gold Palette
  static const Color goldPrimary = Color(0xFFC58A22);
  static const Color goldDeep = Color(0xFF9A610F);
  static const Color goldSoft = Color(0xFFF6DEAB);
  static const Color goldTint = Color(0xFFFBF0D9);
  static const Color goldBorder = Color(0xFFEBD2A4);

  // Surface & Background Palette
  static const Color backgroundCream = Color(0xFFFFF9EF);
  static const Color cardSurface = Color(0xFFFFFCF7);
  static const Color surfaceWarm = Color(0xFFFDF3E1);
  static const Color divider = Color(0xFFEEE1CC);

  // Text Palette
  static const Color textPrimary = Color(0xFF30231D);
  static const Color textSecondary = Color(0xFF705D50);
  static const Color textMuted = Color(0xFF9A887A);
  static const Color textOnGold = Color(0xFFFFFCF7);

  // Semantic Status Colors (Đỏ lỗi, Cam cảnh báo, Xám trung tính, Vàng đậm hoàn tất/hoạt động)
  static const Color error = Color(0xFFC63D2F);
  static const Color errorBg = Color(0xFFFDECE9);
  static const Color errorBorder = Color(0xFFF4C5BE);

  static const Color warning = Color(0xFFD97706);
  static const Color warningBg = Color(0xFFFEF3E2);
  static const Color warningBorder = Color(0xFFF7D59C);

  static const Color neutral = Color(0xFF6E655F);
  static const Color neutralBg = Color(0xFFF2ECE6);
  static const Color neutralBorder = Color(0xFFDFD6CE);

  // Active / Completed state uses deep warm gold-bronze (NO green per B.7 spec)
  static const Color active = Color(0xFF9A610F);
  static const Color activeBg = Color(0xFFF9E9C6);
  static const Color activeBorder = Color(0xFFE5C27D);

  // Gradients
  static const LinearGradient goldButtonGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFD59B34), Color(0xFF9A610F)],
  );

  static const LinearGradient headerWashGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFF7E1B6), Color(0xFFFFF9EF)],
  );

  static const LinearGradient navActiveGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFD79F3A), Color(0xFFA76B14)],
  );

  static const BoxShadow cardShadow = BoxShadow(
    color: Color(0x169A610F),
    blurRadius: 14,
    offset: Offset(0, 4),
  );

  static const BoxShadow softShadow = BoxShadow(
    color: Color(0x0E30231D),
    blurRadius: 8,
    offset: Offset(0, 2),
  );
}
