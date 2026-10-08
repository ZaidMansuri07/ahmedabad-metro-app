import 'package:flutter/material.dart';
import 'colors.dart';

class MetroMapView extends StatelessWidget {
  const MetroMapView({super.key});

  @override
  Widget build(BuildContext context) {
    const mapUrl = "https://raw.githubusercontent.com/Flutter-Metro/assets/main/ahmedabad_metro_map.png";

    return Scaffold(
      appBar: AppBar(
        title: const Text("Metro Map"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFE0E0E0),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                "Ahmedabad Metro Route Map (Pinch or Drag to Zoom)",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: InteractiveViewer(
                    panEnabled: true,
                    scaleEnabled: true,
                    minScale: 0.8,
                    maxScale: 4.5,
                    child: Image.network(
                      mapUrl,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return CustomPaint(
                          size: Size.infinite,
                          painter: AhmedabadMetroVectorMapPainter(),
                        );
                      },
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return CustomPaint(
                          size: Size.infinite,
                          painter: AhmedabadMetroVectorMapPainter(),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Custom Vector Map Painter for Ahmedabad Metro System
class AhmedabadMetroVectorMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    double w = size.width;
    double h = size.height;

    // Sabarmati River curve
    final riverPaint = Paint()
      ..color = Colors.lightBlue.shade100
      ..style = PaintingStyle.stroke
      ..strokeWidth = 30;

    final riverPath = Path();
    riverPath.moveTo(w * 0.75, 0);
    riverPath.quadraticBezierTo(w * 0.50, h * 0.45, w * 0.65, h * 0.85);
    riverPath.lineTo(w * 0.55, h);
    canvas.drawPath(riverPath, riverPaint);

    // EW Blue Line (Thaltej Gam <-> Vastral Gam)
    final ewPaint = Paint()
      ..color = MetroColors.ewBlue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8;

    final ewPath = Path();
    ewPath.moveTo(w * 0.1, h * 0.55);
    ewPath.lineTo(w * 0.9, h * 0.55);
    canvas.drawPath(ewPath, ewPaint);

    // NS Red Line (APMC <-> Motera Stadium / Gandhinagar)
    final nsPaint = Paint()
      ..color = MetroColors.nsRed
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8;

    final nsPath = Path();
    nsPath.moveTo(w * 0.25, h * 0.85);
    nsPath.lineTo(w * 0.5, h * 0.55); // Old High Court Interchange
    nsPath.lineTo(w * 0.75, h * 0.15);
    canvas.drawPath(nsPath, nsPaint);

    // GIFT City Branch Line
    final branchPaint = Paint()
      ..color = Colors.purple
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6;
    final branchPath = Path();
    branchPath.moveTo(w * 0.75, h * 0.15);
    branchPath.lineTo(w * 0.90, h * 0.25);
    canvas.drawPath(branchPath, branchPaint);

    // Station Dots
    final dotPaint = Paint()..color = Colors.white;
    final dotBorder = Paint()..color = Colors.black..style = PaintingStyle.stroke..strokeWidth = 2;

    // Draw EW Station Nodes
    final ewStations = ["Thaltej", "Gurukul", "Commerce Six", "Old High Court", "Kalupur", "Vastral Gam"];
    for (int i = 0; i < ewStations.length; i++) {
      double x = w * (0.15 + i * 0.14);
      Offset pos = Offset(x, h * 0.55);
      canvas.drawCircle(pos, 6, dotPaint);
      canvas.drawCircle(pos, 6, dotBorder);
    }

    // Interchange Node (Old High Court)
    final interchangeOffset = Offset(w * 0.5, h * 0.55);
    final nodePaint = Paint()..color = Colors.amber;
    canvas.drawCircle(interchangeOffset, 12, nodePaint);
    canvas.drawCircle(interchangeOffset, 12, dotBorder);

    // Labels
    final textPainter = TextPainter(textDirection: TextDirection.ltr);

    void drawLabel(String text, Offset offset, {Color color = MetroColors.textDark, bool isBold = false}) {
      textPainter.text = TextSpan(
        text: text,
        style: TextStyle(
          fontSize: 10,
          color: color,
          fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
        ),
      );
      textPainter.layout();
      textPainter.paint(canvas, offset);
    }

    drawLabel("OLD HIGH COURT\n(Interchange)", Offset(w * 0.5 - 35, h * 0.55 + 16), color: Colors.amber.shade900, isBold: true);
    drawLabel("THALTEJ GAM", Offset(w * 0.08, h * 0.55 - 18), color: MetroColors.ewBlue, isBold: true);
    drawLabel("VASTRAL GAM", Offset(w * 0.82, h * 0.55 - 18), color: MetroColors.ewBlue, isBold: true);
    drawLabel("MOTERA STADIUM", Offset(w * 0.72, h * 0.15 - 18), color: MetroColors.nsRed, isBold: true);
    drawLabel("APMC", Offset(w * 0.22, h * 0.85 + 8), color: MetroColors.nsRed, isBold: true);
    drawLabel("GIFT CITY", Offset(w * 0.88, h * 0.25 + 8), color: Colors.purple, isBold: true);

    // Legend
    textPainter.text = const TextSpan(
      text: "● East-West Corridor (Thaltej - Vastral)\n● North-South Corridor (APMC - Motera / Gandhinagar)\n● GIFT City Branch Line\n★ Interchange Station: Old High Court",
      style: TextStyle(fontSize: 11, color: MetroColors.textDark, fontWeight: FontWeight.bold, height: 1.5),
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(16, h - 80));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
