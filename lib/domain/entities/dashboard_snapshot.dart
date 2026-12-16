import 'sensor_reading.dart';

enum AlertSeverity { warning, critical }

enum AlertKind {
  waterLevel,
  battery,
  temperature,
  humidity,
  ph,
  nutrient,
  device,
}

class PumpInfo {
  const PumpInfo({
    required this.isRunning,
    required this.modeLabel,
    required this.cycleLabel,
    required this.flowRateLabel,
    required this.lastCycleLabel,
    required this.nextCycleLabel,
  });

  final bool isRunning;
  final String modeLabel;
  final String cycleLabel;
  final String flowRateLabel;
  final String lastCycleLabel;
  final String nextCycleLabel;
}

class SystemAlert {
  const SystemAlert({
    required this.kind,
    required this.severity,
    required this.title,
    required this.message,
    required this.recommendation,
    required this.timeLabel,
  });

  final AlertKind kind;
  final AlertSeverity severity;
  final String title;
  final String message;
  final String recommendation;
  final String timeLabel;
}

/// Everything the home dashboard needs for one presentation of demo data.
class DashboardSnapshot {
  const DashboardSnapshot({
    required this.sensors,
    required this.pump,
    required this.alerts,
    required this.updatedAt,
  });

  final List<SensorReading> sensors;
  final PumpInfo pump;
  final List<SystemAlert> alerts;
  final DateTime updatedAt;

  int countStatus(SensorStatus status) =>
      sensors.where((sensor) => sensor.status == status).length;

  int get optimalCount => countStatus(SensorStatus.optimal);
  int get warningCount => countStatus(SensorStatus.warning);
  int get criticalCount => countStatus(SensorStatus.critical);

  /// A transparent demo health score: every warning costs 7 points and every
  /// critical reading costs 16 points. It is not a medical or agronomic index.
  int get healthScore {
    final score = 100 - (warningCount * 7) - (criticalCount * 16);
    if (score < 0) return 0;
    if (score > 100) return 100;
    return score;
  }

  String get healthLabel {
    if (healthScore >= 90) return 'Thriving';
    if (healthScore >= 70) return 'Needs attention';
    return 'Action required';
  }

  String get healthSummary {
    if (criticalCount > 0) {
      final warnings = warningCount > 0 ? ' and $warningCount warning' : '';
      return '$criticalCount critical$warnings reading'
          '${criticalCount == 1 ? '' : 's'}';
    }
    if (warningCount > 0) {
      return '$warningCount reading${warningCount == 1 ? '' : 's'} '
          'outside the target range';
    }
    return 'All readings are within their target ranges';
  }
}
