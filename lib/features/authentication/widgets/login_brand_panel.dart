import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/app_logo.dart';

const List<Color> _panelGradient = [
  Color(0xFF1C5B41),
  Color(0xFF0F3A2A),
  Color(0xFF0A2A1E),
];

const Color _mint = Color(0xFF8FE6C0);
const Color _aqua = Color(0xFF63DCCF);
const Color _softAmber = Color(0xFFFFD58A);

/// Decorative circles, dots and a soft teal glow used on dark brand surfaces.
class BrandBackdrop extends StatelessWidget {
  const BrandBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    return const IgnorePointer(
      child: CustomPaint(painter: _BrandBackdropPainter()),
    );
  }
}

class _BrandBackdropPainter extends CustomPainter {
  const _BrandBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;
    if (width <= 0 || height <= 0) return;

    // Soft teal glow behind the headline.
    final glowCenter = Offset(width * 0.10, height * 0.44);
    final glowRadius = math.max(width, 360) * 0.72;
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [_aqua.withValues(alpha: 0.20), _aqua.withValues(alpha: 0.0)],
      ).createShader(Rect.fromCircle(center: glowCenter, radius: glowRadius));
    canvas.drawRect(Offset.zero & size, glowPaint);

    // Concentric rings bleeding in from the top-right corner.
    final ringCenter = Offset(width * 0.96, height * 0.05);
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Colors.white.withValues(alpha: 0.06);
    for (final factor in const [0.26, 0.40, 0.54, 0.68, 0.82]) {
      canvas.drawCircle(ringCenter, width * factor, ringPaint);
    }

    // Soft ring at the bottom-left.
    canvas.drawCircle(
      Offset(-width * 0.06, height * 0.94),
      width * 0.34,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Colors.white.withValues(alpha: 0.05),
    );

    // A quiet dot matrix in the bottom-right corner.
    final dotPaint = Paint()..color = Colors.white.withValues(alpha: 0.13);
    for (var row = 0; row < 5; row++) {
      for (var column = 0; column < 6; column++) {
        final dx = width - 34 - (column * 17);
        final dy = height - 34 - (row * 17);
        if (dx > 0 && dy > 0) {
          canvas.drawCircle(Offset(dx, dy), 1.4, dotPaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BrandBackdropPainter oldDelegate) => false;
}

/// Left-hand storytelling panel shown on wide login layouts.
class LoginBrandPanel extends StatelessWidget {
  const LoginBrandPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(32),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _panelGradient,
            stops: [0, 0.58, 1],
          ),
        ),
        child: Stack(
          children: [
            const Positioned.fill(child: BrandBackdrop()),
            LayoutBuilder(
              builder: (context, constraints) {
                final isWidePanel = constraints.maxWidth >= 600;
                final horizontalPadding = isWidePanel ? 64.0 : 40.0;
                final verticalPadding = isWidePanel ? 44.0 : 36.0;
                final headlineSize = isWidePanel ? 46.0 : 38.0;
                final minHeight = math.max(
                  0.0,
                  constraints.maxHeight - (verticalPadding * 2),
                );

                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: verticalPadding,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: minHeight),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const _BrandLockup(),
                        const SizedBox(height: 54),
                        const _CategoryPill(),
                        const SizedBox(height: 20),
                        Text.rich(
                          TextSpan(
                            style: TextStyle(
                              fontSize: headlineSize,
                              fontWeight: FontWeight.w800,
                              height: 1.08,
                              letterSpacing: -1.4,
                              color: Colors.white,
                            ),
                            children: const [
                              TextSpan(text: 'Grow smarter.\n'),
                              TextSpan(text: 'Harvest '),
                              TextSpan(
                                text: 'better.',
                                style: TextStyle(color: _mint),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 400),
                          child: Text(
                            "Monitor your tower's climate, nutrients and solar "
                            'reserve in one calm, clear dashboard.',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w500,
                              height: 1.6,
                              color: Colors.white.withValues(alpha: 0.80),
                            ),
                          ),
                        ),
                        const SizedBox(height: 34),
                        const _PreviewCard(),
                        const SizedBox(height: 26),
                        Row(
                          children: [
                            Icon(
                              Icons.wb_sunny_outlined,
                              size: 15,
                              color: Colors.white.withValues(alpha: 0.72),
                            ),
                            const SizedBox(width: 7),
                            Flexible(
                              child: Text(
                                'Designed for solar-powered vertical farms',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white.withValues(alpha: 0.72),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _BrandLockup extends StatelessWidget {
  const _BrandLockup();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const AppLogo(size: 46),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                AppConstants.appName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 17.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'TOWER 01 · CONTROL ROOM',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.35,
                  color: Colors.white.withValues(alpha: 0.72),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6.5,
            height: 6.5,
            decoration: const BoxDecoration(
              color: _aqua,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 7),
          Flexible(
            child: Text(
              'INTELLIGENT SOLAR-POWERED VERTICAL FARMING',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 9.8,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.85,
                color: Colors.white.withValues(alpha: 0.86),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.075),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.13)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: _aqua.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.monitor_heart_outlined,
                  color: _mint,
                  size: 21,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DEMO PREVIEW',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: Colors.white.withValues(alpha: 0.72),
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Growing conditions',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    '86%',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      height: 1,
                      letterSpacing: -0.5,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'health score',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.72),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(height: 1, color: Colors.white.withValues(alpha: 0.10)),
          const SizedBox(height: 13),
          const Row(
            children: [
              Expanded(
                child: _PreviewMetric(value: '24.6°C', label: 'Temperature'),
              ),
              _PreviewDivider(),
              Expanded(
                child: _PreviewMetric(value: '6.2', label: 'pH level'),
              ),
              _PreviewDivider(),
              Expanded(
                child: _PreviewMetric(
                  value: '37%',
                  label: 'Water level',
                  highlight: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PreviewMetric extends StatelessWidget {
  const _PreviewMetric({
    required this.value,
    required this.label,
    this.highlight = false,
  });

  final String value;
  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
            color: highlight ? _softAmber : Colors.white,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: Colors.white.withValues(alpha: 0.72),
          ),
        ),
      ],
    );
  }
}

class _PreviewDivider extends StatelessWidget {
  const _PreviewDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 27,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      color: Colors.white.withValues(alpha: 0.10),
    );
  }
}
