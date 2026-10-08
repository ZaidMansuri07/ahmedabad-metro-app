import 'package:flutter/material.dart';
import 'colors.dart';

/// Reusable Gujarat Metro Logo Widget that loads HD logo image with vector fallback
class GujaratMetroLogoWidget extends StatelessWidget {
  final double size;
  const GujaratMetroLogoWidget({super.key, this.size = 120.0});

  @override
  Widget build(BuildContext context) {
    const logoUrl =
        "https://upload.wikimedia.org/wikipedia/commons/thumb/1/1a/Gujarat_Metro_Rail_Corporation_logo.svg/1024px-Gujarat_Metro_Rail_Corporation_logo.svg.png";

    return SizedBox(
      width: size,
      height: size,
      child: Image.network(
        logoUrl,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return CustomPaint(
            size: Size(size, size),
            painter: GujaratMetroLogoPainter(),
          );
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return CustomPaint(
            size: Size(size, size),
            painter: GujaratMetroLogoPainter(),
          );
        },
      ),
    );
  }
}

/// Custom Painter for the official Gujarat Metro / આપણી મેટ્રો Emblem
class GujaratMetroLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Orange Outer Arc
    final arcPaint = Paint()
      ..color = MetroColors.primaryOrange
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.12
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius * 0.75),
      -1.2,
      4.2,
      false,
      arcPaint,
    );

    // Metro Train Front Symbol inside emblem
    final trainPaint = Paint()
      ..color = MetroColors.primaryOrange
      ..style = PaintingStyle.fill;

    final path = Path();
    double w = size.width;
    double h = size.height;

    // Train Body
    path.moveTo(w * 0.35, h * 0.35);
    path.lineTo(w * 0.65, h * 0.35);
    path.lineTo(w * 0.70, h * 0.65);
    path.lineTo(w * 0.30, h * 0.65);
    path.close();
    canvas.drawPath(path, trainPaint);

    // Track pillars
    final linePaint = Paint()
      ..color = MetroColors.primaryOrange
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.08;

    canvas.drawLine(Offset(w * 0.4, h * 0.65), Offset(w * 0.4, h * 0.85), linePaint);
    canvas.drawLine(Offset(w * 0.6, h * 0.65), Offset(w * 0.6, h * 0.85), linePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
