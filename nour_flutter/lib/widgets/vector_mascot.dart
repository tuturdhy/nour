import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Nour's star mascot — drawn in pure Flutter, no image assets needed
class VectorMascot extends StatelessWidget {
  final double size;
  const VectorMascot({Key? key, this.size = 80}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _MascotPainter(),
      ),
    );
  }
}

class _MascotPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Body circle
    final bodyPaint = Paint()
      ..shader = RadialGradient(
        colors: [AppColors.softYellow, AppColors.candyPink],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius * 0.85, bodyPaint);

    // Eyes
    final eyePaint = Paint()..color = AppColors.textPrimary;
    canvas.drawCircle(
      Offset(center.dx - radius * 0.25, center.dy - radius * 0.1),
      radius * 0.1,
      eyePaint,
    );
    canvas.drawCircle(
      Offset(center.dx + radius * 0.25, center.dy - radius * 0.1),
      radius * 0.1,
      eyePaint,
    );

    // Smile
    final smilePaint = Paint()
      ..color = AppColors.textPrimary
      ..strokeWidth = radius * 0.06
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final smilePath = Path();
    smilePath.moveTo(center.dx - radius * 0.25, center.dy + radius * 0.15);
    smilePath.quadraticBezierTo(
      center.dx,
      center.dy + radius * 0.45,
      center.dx + radius * 0.25,
      center.dy + radius * 0.15,
    );
    canvas.drawPath(smilePath, smilePaint);
  }

  @override
  bool shouldRepaint(_MascotPainter old) => false;
}
