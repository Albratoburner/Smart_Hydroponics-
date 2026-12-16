enum SensorType {
  temperature,
  humidity,
  ph,
  nutrient,
  waterLevel,
  light,
  battery,
}

enum SensorStatus { optimal, warning, critical }

enum TrendDirection { up, down, flat }

/// A single display-ready sensor reading.
///
/// The entity is intentionally independent of Flutter so that a future
/// Firebase or ESP32 data source can produce the same type without changing
/// the dashboard widgets.
class SensorReading {
  const SensorReading({
    required this.type,
    required this.displayValue,
    required this.unit,
    required this.status,
    required this.statusLabel,
    required this.trend,
    required this.trendText,
    required this.targetLabel,
    required this.sparkline,
  });

  final SensorType type;
  final String displayValue;
  final String unit;
  final SensorStatus status;
  final String statusLabel;
  final TrendDirection trend;
  final String trendText;
  final String targetLabel;

  /// Recent normalized-ish history used only for the miniature trend chart.
  final List<double> sparkline;
}
