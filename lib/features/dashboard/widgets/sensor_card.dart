import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/sensor_reading.dart';
import '../../../shared/widgets/sparkline.dart';
import '../../../shared/widgets/soft_card.dart';
import '../../../shared/widgets/status_pill.dart';
import 'dashboard_style.dart';

/// A rounded sensor card showing the current demo value, a trend chip, a
/// 12-reading sparkline and a status pill.
class SensorCard extends StatelessWidget {
  const SensorCard({super.key, required this.reading});

  final SensorReading reading;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final palette = statusPaletteFor(reading.status, colors);

    return SoftCard(
      padding: const EdgeInsets.all(14),
      radius: 22,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: palette.soft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  reading.type.icon,
                  size: 20,
                  color: palette.foreground,
                ),
              ),
              const Spacer(),
              _TrendChip(direction: reading.trend, text: reading.trendText),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            reading.type.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              height: 1.2,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 240),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  layoutBuilder: (currentChild, previousChildren) {
                    return Stack(
                      alignment: Alignment.bottomLeft,
                      children: [...previousChildren, ?currentChild],
                    );
                  },
                  child: Text(
                    reading.displayValue,
                    key: ValueKey(
                      '${reading.type.name}-${reading.displayValue}',
                    ),
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                      letterSpacing: -0.7,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text(
                  reading.unit,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Sparkline(
            values: reading.sparkline,
            color: palette.accent,
            height: 28,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              StatusPill(
                label: reading.statusLabel,
                foreground: palette.foreground,
                background: palette.soft,
                compact: true,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  reading.targetLabel,
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.1,
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TrendChip extends StatelessWidget {
  const _TrendChip({required this.direction, required this.text});

  final TrendDirection direction;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final icon = switch (direction) {
      TrendDirection.up => Icons.north_east_rounded,
      TrendDirection.down => Icons.south_east_rounded,
      TrendDirection.flat => Icons.east_rounded,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: colors.tealText),
          const SizedBox(width: 2),
          Text(
            text,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              height: 1,
              color: colors.tealText,
            ),
          ),
        ],
      ),
    );
  }
}
