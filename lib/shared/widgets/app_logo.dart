import 'package:material_ui/material_ui.dart';

/// The Smart Hydroponics brand mark: a white sprout with a mint leaf and a
/// teal water droplet on a forest-green rounded tile. It is drawn as a vector
/// so it stays crisp at every size and needs no image asset.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 48, this.showShadow = true});

  final double size;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'Smart Hydroponics logo',
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * 0.30),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF24704E), Color(0xFF0F3B29)],
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.14),
            width: size * 0.02,
          ),
          boxShadow: showShadow
              ? [
                  BoxShadow(
                    color: const Color(0xFF0D3324).withValues(alpha: 0.24),
                    blurRadius: size * 0.36,
                    offset: Offset(0, size * 0.14),
                  ),
                ]
              : null,
        ),
        child: CustomPaint(painter: _SproutMarkPainter()),
      ),
    );
  }
}

class _SproutMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);

    final stemPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final stem = Path()
      ..moveTo(50, 89)
      ..cubicTo(51, 78, 49, 67, 50, 56);
    canvas.drawPath(stem, stemPaint);

    final leftLeaf = Path()
      ..moveTo(49, 67)
      ..cubicTo(30, 64, 15, 50, 17, 27)
      ..cubicTo(37, 28, 51, 42, 52, 63)
      ..close();
    canvas.drawPath(leftLeaf, Paint()..color = Colors.white);

    final rightLeaf = Path()
      ..moveTo(53, 67)
      ..cubicTo(54, 46, 66, 27, 86, 21)
      ..cubicTo(86, 41, 75, 60, 53, 67)
      ..close();
    canvas.drawPath(rightLeaf, Paint()..color = const Color(0xFFC6F1E2));

    final veinPaint = Paint()
      ..color = const Color(0xFF145B3F).withValues(alpha: 0.42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round;

    final leftVein = Path()
      ..moveTo(47, 62)
      ..cubicTo(39, 52, 31, 42, 25, 33);
    canvas.drawPath(leftVein, veinPaint);

    final rightVein = Path()
      ..moveTo(57, 60)
      ..cubicTo(64, 49, 72, 36, 79, 28);
    canvas.drawPath(rightVein, veinPaint);

    final droplet = Path()
      ..moveTo(74, 68)
      ..cubicTo(72, 75, 64, 79, 65, 86)
      ..cubicTo(66, 92, 82, 92, 83, 86)
      ..cubicTo(84, 79, 76, 75, 74, 68)
      ..close();
    canvas.drawPath(droplet, Paint()..color = const Color(0xFF63DCCF));

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
