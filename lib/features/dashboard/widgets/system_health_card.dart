import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../domain/entities/dashboard_snapshot.dart';

const Color _mint = Color(0xFF9AE6B8);
const Color _aqua = Color(0xFF63DCCF);
const Color _amber = Color(0xFFFFD58A);
const Color _salmon = Color(0xFFFF9C97);

/// Hero card on the home screen summarising overall system health.
///
/// It is always rendered on a forest-green surface and explicitly labels its
/// values as `DEMO DATA`, so simulated readings can never be mistaken for live
/// ESP32 telemetry.
class SystemHealthCard extends StatelessWidget {
  const SystemHealthCard({super.key, required this.snapshot});

  final DashboardSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final score = snapshot.healthScore;
    final statusColor = score >= 90 ? _mint : (score >= 70 ? _amber : _salmon);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0D3324).withValues(alpha: 0.20),
            blurRadius: 24,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1C5B41), Color(0xFF113F2D), Color(0xFF0B2D20)],
              stops: [0, 0.52, 1],
            ),
          ),
          child: Stack(
            children: [
              const Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(painter: _HealthBackdropPainter()),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: const [
                          _GlassPill(label: 'DEMO DATA', dotColor: _aqua),
                          _GlassPill(
                            label: 'ESP32 · SIMULATED',
                            dotColor: _aqua,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'System health',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.2,
                                  color: Colors.white.withValues(alpha: 0.80),
                                ),
                              ),
                              const SizedBox(height: 6),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '$score',
                                      style: const TextStyle(
                                        fontSize: 46,
                                        fontWeight: FontWeight.w800,
                                        height: 1,
                                        letterSpacing: -1.8,
                                        color: Colors.white,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        left: 4,
                                        bottom: 5,
                                      ),
                                      child: Text(
                                        '/100',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white.withValues(
                                            alpha: 0.72,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 6.5,
                                    height: 6.5,
                                    decoration: BoxDecoration(
                                      color: statusColor,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      snapshot.healthLabel,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: statusColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                snapshot.healthSummary,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  height: 1.4,
                                  color: Colors.white.withValues(alpha: 0.78),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        _HealthRing(progress: score / 100, size: 92),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Container(
                      height: 1,
                      color: Colors.white.withValues(alpha: 0.10),
                    ),
                    const SizedBox(height: 13),
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          _CountIndicator(
                            color: _mint,
                            label: '${snapshot.optimalCount} Optimal',
                          ),
                          _CountIndicator(
                            color: _amber,
                            label: '${snapshot.warningCount} Warning',
                          ),
                          _CountIndicator(
                            color: _salmon,
                            label: '${snapshot.criticalCount} Critical',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassPill extends StatelessWidget {
  const _GlassPill({required this.label, required this.dotColor});

  final String label;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.13)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            maxLines: 1,
            style: TextStyle(
              fontSize: 9.8,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.65,
              color: Colors.white.withValues(alpha: 0.90),
            ),
          ),
        ],
      ),
    );
  }
}

class _CountIndicator extends StatelessWidget {
  const _CountIndicator({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          maxLines: 1,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: Colors.white.withValues(alpha: 0.90),
          ),
        ),
      ],
    );
  }
}

class _HealthRing extends StatelessWidget {
  const _HealthRing({required this.progress, required this.size});

  final double progress;
  final double size;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: progress.clamp(0.0, 1.0).toDouble()),
      duration: const Duration(milliseconds: 950),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _HealthRingPainter(progress: value),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.eco_rounded, size: 21, color: _mint),
                  const SizedBox(height: 3),
                  Text(
                    'HEALTH',
                    style: TextStyle(
                      fontSize: 8.2,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                      color: Colors.white.withValues(alpha: 0.72),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HealthRingPainter extends CustomPainter {
  const _HealthRingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - 10) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8.5
        ..color = Colors.white.withValues(alpha: 0.10),
    );

    final sweep = 2 * math.pi * progress;
    if (sweep <= 0) return;

    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8.5
      ..strokeCap = StrokeCap.round
      ..shader = const SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 3 * math.pi / 2,
        colors: [_mint, _aqua],
      ).createShader(rect);

    canvas.drawArc(rect, -math.pi / 2, sweep, false, arcPaint);
  }

  @override
  bool shouldRepaint(covariant _HealthRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _HealthBackdropPainter extends CustomPainter {
  const _HealthBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;
    if (width <= 0 || height <= 0) return;

    // Soft teal glow in the lower-left corner.
    final glowCenter = Offset(width * 0.05, height * 0.96);
    final glowRadius = math.max(width * 0.58, 220.0);
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [_aqua.withValues(alpha: 0.20), _aqua.withValues(alpha: 0.0)],
      ).createShader(Rect.fromCircle(center: glowCenter, radius: glowRadius));
    canvas.drawRect(Offset.zero & size, glowPaint);

    // Concentric rings bleeding in from the top-right.
    final ringCenter = Offset(width * 0.95, height * 0.08);
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Colors.white.withValues(alpha: 0.055);
    for (final factor in const [0.20, 0.34, 0.48, 0.62]) {
      canvas.drawCircle(ringCenter, width * factor, ringPaint);
    }

    // Two subtle leaf-vein curves in the lower-right corner.
    final leafPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.05);
    final leaf = Path()
      ..moveTo(width * 0.72, height * 1.02)
      ..quadraticBezierTo(
        width * 0.82,
        height * 0.82,
        width * 0.99,
        height * 0.72,
      )
      ..moveTo(width * 0.79, height * 1.02)
      ..quadraticBezierTo(
        width * 0.88,
        height * 0.90,
        width * 0.99,
        height * 0.84,
      );
    canvas.drawPath(leaf, leafPaint);
  }

  @override
  bool shouldRepaint(covariant _HealthBackdropPainter oldDelegate) => false;
}
