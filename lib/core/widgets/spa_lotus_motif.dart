import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../theme/spa_colors.dart';
import '../theme/spa_typography.dart';

/// Biểu tượng hoa sen vẽ bằng vector (không dùng ảnh chụp làm nền)
class SpaLotusIcon extends StatelessWidget {
  const SpaLotusIcon({
    super.key,
    this.size = 20,
    this.color = SpaColors.goldPrimary,
    this.filled = false,
  });

  final double size;
  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size * 0.72),
      painter: _LotusPainter(color: color, filled: filled),
    );
  }
}

class _LotusPainter extends CustomPainter {
  _LotusPainter({required this.color, required this.filled});

  final Color color;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()
      ..color = color
      ..style = filled ? PaintingStyle.fill : PaintingStyle.stroke
      ..strokeWidth = math.max(1.2, size.width * 0.065)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Cánh giữa
    final centerPetal = Path()
      ..moveTo(w * 0.5, h * 0.06)
      ..quadraticBezierTo(w * 0.66, h * 0.38, w * 0.5, h * 0.88)
      ..quadraticBezierTo(w * 0.34, h * 0.38, w * 0.5, h * 0.06)
      ..close();

    // Cánh trái trong
    final leftInner = Path()
      ..moveTo(w * 0.5, h * 0.88)
      ..quadraticBezierTo(w * 0.22, h * 0.62, w * 0.23, h * 0.22)
      ..quadraticBezierTo(w * 0.41, h * 0.36, w * 0.5, h * 0.88)
      ..close();

    // Cánh phải trong
    final rightInner = Path()
      ..moveTo(w * 0.5, h * 0.88)
      ..quadraticBezierTo(w * 0.78, h * 0.62, w * 0.77, h * 0.22)
      ..quadraticBezierTo(w * 0.59, h * 0.36, w * 0.5, h * 0.88)
      ..close();

    // Cánh trái ngoài
    final leftOuter = Path()
      ..moveTo(w * 0.5, h * 0.88)
      ..quadraticBezierTo(w * 0.14, h * 0.86, w * 0.05, h * 0.52)
      ..quadraticBezierTo(w * 0.24, h * 0.54, w * 0.5, h * 0.88)
      ..close();

    // Cánh phải ngoài
    final rightOuter = Path()
      ..moveTo(w * 0.5, h * 0.88)
      ..quadraticBezierTo(w * 0.86, h * 0.86, w * 0.95, h * 0.52)
      ..quadraticBezierTo(w * 0.76, h * 0.54, w * 0.5, h * 0.88)
      ..close();

    if (filled) {
      final softPaint = Paint()
        ..color = color.withValues(alpha: 0.32)
        ..style = PaintingStyle.fill;
      canvas.drawPath(leftOuter, softPaint);
      canvas.drawPath(rightOuter, softPaint);
      final midPaint = Paint()
        ..color = color.withValues(alpha: 0.65)
        ..style = PaintingStyle.fill;
      canvas.drawPath(leftInner, midPaint);
      canvas.drawPath(rightInner, midPaint);
      canvas.drawPath(centerPetal, paint);
    } else {
      canvas.drawPath(leftOuter, paint);
      canvas.drawPath(rightOuter, paint);
      canvas.drawPath(leftInner, paint);
      canvas.drawPath(rightInner, paint);
      canvas.drawPath(centerPetal, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _LotusPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.filled != filled;
}

/// Logo chữ SBA · BẢO THY theo Formatchinh.png
class SpaBrandLogo extends StatelessWidget {
  const SpaBrandLogo({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'SBA',
          style: TextStyle(
            fontFamily: SpaTypography.fontFamily,
            fontSize: compact ? 15 : 18,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
            color: const Color(0xFF9C2C2C),
            height: 1.0,
          ),
        ),
        const SizedBox(height: 2),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 5 : 6,
            vertical: 1.5,
          ),
          decoration: BoxDecoration(
            border: Border.all(
              color: const Color(0xFF9C2C2C).withValues(alpha: 0.6),
              width: 0.9,
            ),
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(
            'BẢO THY',
            style: TextStyle(
              fontFamily: SpaTypography.fontFamily,
              fontSize: compact ? 6.5 : 7.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: const Color(0xFF9C2C2C),
              height: 1.0,
            ),
          ),
        ),
      ],
    );
  }
}

/// Dải sóng mềm và hoa sen mờ trang trí nền trang chủ (vẽ thuần vector)
class SpaWarmWaveBackground extends StatelessWidget {
  const SpaWarmWaveBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(color: SpaColors.backgroundCream),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 185,
          child: IgnorePointer(
            child: Stack(
              children: [
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: SpaColors.headerWashGradient,
                    ),
                  ),
                ),
                Positioned(
                  right: -12,
                  top: 8,
                  child: SpaLotusIcon(
                    size: 112,
                    color: SpaColors.goldPrimary.withValues(alpha: 0.16),
                  ),
                ),
              ],
            ),
          ),
        ),
        child,
      ],
    );
  }
}
