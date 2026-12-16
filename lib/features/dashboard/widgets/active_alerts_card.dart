import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/dashboard_snapshot.dart';
import '../../../shared/widgets/soft_card.dart';
import 'dashboard_style.dart';

/// Card listing the currently active demo alerts on the home dashboard.
class ActiveAlertsCard extends StatelessWidget {
  const ActiveAlertsCard({
    super.key,
    required this.alerts,
    required this.onViewDetails,
  });

  final List<SystemAlert> alerts;
  final VoidCallback onViewDetails;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hasAlerts = alerts.isNotEmpty;

    return SoftCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        'Active alerts',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: hasAlerts
                            ? colors.warningSoft
                            : colors.successSoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${alerts.length}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                          color: hasAlerts
                              ? colors.warningText
                              : colors.successText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                key: const ValueKey('alerts_details_button'),
                onPressed: onViewDetails,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Details'),
                    const SizedBox(width: 2),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 15,
                      color: colors.tealText,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (!hasAlerts)
            const _EmptyAlerts()
          else
            for (var index = 0; index < alerts.length; index++) ...[
              if (index > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  child: Divider(color: colors.border),
                ),
              _AlertRow(alert: alerts[index]),
            ],
        ],
      ),
    );
  }
}

class _AlertRow extends StatelessWidget {
  const _AlertRow({required this.alert});

  final SystemAlert alert;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final palette = alertPaletteFor(alert.severity, colors);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: palette.soft,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(alert.kind.icon, size: 19, color: palette.foreground),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      alert.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      alert.timeLabel,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                alert.message,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  height: 1.45,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EmptyAlerts extends StatelessWidget {
  const _EmptyAlerts();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: colors.successSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.check_circle_outline_rounded,
              size: 20,
              color: colors.successText,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              'No active alerts. Every reading is within its target range.',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                height: 1.45,
                color: colors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
