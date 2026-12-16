import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/dashboard_snapshot.dart';
import '../../../shared/widgets/soft_card.dart';
import '../../../shared/widgets/status_pill.dart';

/// Read-only summary of the water pump for the home dashboard.
class PumpStatusCard extends StatelessWidget {
  const PumpStatusCard({super.key, required this.pump});

  final PumpInfo pump;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isRunning = pump.isRunning;

    return SoftCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: colors.tealSoft,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  Icons.water_drop_rounded,
                  size: 21,
                  color: colors.tealText,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Water pump',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      isRunning ? 'Running smoothly' : 'Currently stopped',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusPill(
                label: isRunning ? 'Running' : 'Stopped',
                foreground: isRunning
                    ? colors.successText
                    : colors.textSecondary,
                background: isRunning
                    ? colors.successSoft
                    : colors.surfaceMuted,
                dotColor: isRunning ? colors.success : colors.textSecondary,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              color: colors.surfaceMuted,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(Icons.autorenew_rounded, size: 17, color: colors.tealText),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${pump.modeLabel} · ${pump.cycleLabel}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _PumpStat(label: 'Flow rate', value: pump.flowRateLabel),
              ),
              const _StatDivider(),
              Expanded(
                child: _PumpStat(
                  label: 'Last cycle',
                  value: pump.lastCycleLabel,
                ),
              ),
              const _StatDivider(),
              Expanded(
                child: _PumpStat(
                  label: 'Next cycle',
                  value: pump.nextCycleLabel,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PumpStat extends StatelessWidget {
  const _PumpStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 10.8,
            fontWeight: FontWeight.w600,
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12.8,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.1,
            color: colors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 28,
      margin: const EdgeInsets.symmetric(horizontal: 9),
      color: context.colors.border,
    );
  }
}
