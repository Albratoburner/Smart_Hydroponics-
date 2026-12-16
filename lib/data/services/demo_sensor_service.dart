import 'dart:math';

import '../../domain/entities/dashboard_snapshot.dart';
import '../../domain/entities/sensor_reading.dart';

/// Generates clearly-labelled **DEMO DATA** for the home dashboard.
///
/// Values stay inside realistic operating bands with a small amount of random
/// jitter so the refresh action feels alive. Nothing here reads from Firebase
/// or from an ESP32. A future live data source only needs to return a
/// [DashboardSnapshot] with the same shape.
class DemoSensorService {
  DemoSensorService({Random? random}) : _random = random ?? Random();

  final Random _random;

  DashboardSnapshot snapshot() {
    final now = DateTime.now();

    // --- Temperature (DHT22) ------------------------------------------------
    final temperature = _jitter(24.6, 0.25);
    final (temperatureStatus, temperatureLabel) = _rangeStatus(
      temperature,
      optimalMin: 18,
      optimalMax: 28,
      warningMin: 15,
      warningMax: 32,
    );

    // --- Humidity (DHT22) ---------------------------------------------------
    final humidity = _jitter(68, 1.5).round();
    final (humidityStatus, humidityLabel) = _rangeStatus(
      humidity.toDouble(),
      optimalMin: 50,
      optimalMax: 75,
      warningMin: 40,
      warningMax: 82,
    );

    // --- pH (analog pH sensor) ---------------------------------------------
    final ph = _round(_jitter(6.2, 0.04), 1);
    final (phStatus, phLabel) = _rangeStatus(
      ph,
      optimalMin: 5.8,
      optimalMax: 6.8,
      warningMin: 5.5,
      warningMax: 7.2,
    );

    // --- Nutrient concentration (TDS/EC sensor) -----------------------------
    final ec = _round(_jitter(1.42, 0.03), 2);
    final (ecStatus, ecLabel) = _rangeStatus(
      ec,
      optimalMin: 1.0,
      optimalMax: 1.8,
      warningMin: 0.7,
      warningMax: 2.2,
    );

    // --- Water level (tank level sensor) ------------------------------------
    final waterLevel = _jitter(37, 1).round().clamp(34, 39).toInt();
    final (waterStatus, waterLabel) = _minStatus(
      waterLevel.toDouble(),
      optimalMin: 50,
      warningMin: 30,
    );

    // --- Light intensity (LDR) ----------------------------------------------
    final light = _round(_jitter(18.4, 0.3), 1);
    final (lightStatus, lightLabel) = _rangeStatus(
      light,
      optimalMin: 10,
      optimalMax: 25,
      warningMin: 6,
      warningMax: 30,
    );

    // --- Solar battery voltage (voltage divider) ----------------------------
    final battery = _round(_jitter(11.66, 0.04), 1);
    final (batteryStatus, batteryLabel) = _minStatus(
      battery,
      optimalMin: 12.2,
      warningMin: 11.5,
    );

    final sensors = <SensorReading>[
      SensorReading(
        type: SensorType.temperature,
        displayValue: _fixed(temperature, 1),
        unit: '°C',
        status: temperatureStatus,
        statusLabel: temperatureLabel,
        trend: TrendDirection.up,
        trendText: '+0.4°',
        targetLabel: '18–28°C',
        sparkline: const [
          23.8,
          24.0,
          24.3,
          24.1,
          24.4,
          24.7,
          24.5,
          24.8,
          24.6,
          24.9,
          24.7,
          25.0,
        ],
      ),
      SensorReading(
        type: SensorType.humidity,
        displayValue: '$humidity',
        unit: '%',
        status: humidityStatus,
        statusLabel: humidityLabel,
        trend: TrendDirection.up,
        trendText: '+2%',
        targetLabel: '50–75%',
        sparkline: const [64, 65, 67, 66, 68, 69, 67, 68, 70, 68, 69, 70],
      ),
      SensorReading(
        type: SensorType.ph,
        displayValue: _fixed(ph, 1),
        unit: 'pH',
        status: phStatus,
        statusLabel: phLabel,
        trend: TrendDirection.down,
        trendText: '-0.1',
        targetLabel: '5.8–6.8',
        sparkline: const [
          6.40,
          6.35,
          6.30,
          6.32,
          6.25,
          6.28,
          6.20,
          6.22,
          6.18,
          6.20,
          6.15,
          6.10,
        ],
      ),
      SensorReading(
        type: SensorType.nutrient,
        displayValue: _fixed(ec, 2),
        unit: 'mS/cm',
        status: ecStatus,
        statusLabel: ecLabel,
        trend: TrendDirection.up,
        trendText: '+0.03',
        targetLabel: '1.0–1.8',
        sparkline: const [
          1.34,
          1.36,
          1.35,
          1.38,
          1.37,
          1.40,
          1.39,
          1.41,
          1.40,
          1.42,
          1.41,
          1.43,
        ],
      ),
      SensorReading(
        type: SensorType.waterLevel,
        displayValue: '$waterLevel',
        unit: '%',
        status: waterStatus,
        statusLabel: waterLabel,
        trend: TrendDirection.down,
        trendText: '-4%',
        targetLabel: '50–100%',
        sparkline: const [82, 74, 68, 62, 58, 54, 50, 47, 44, 41, 39, 37],
      ),
      SensorReading(
        type: SensorType.light,
        displayValue: _fixed(light, 1),
        unit: 'klx',
        status: lightStatus,
        statusLabel: lightLabel,
        trend: TrendDirection.up,
        trendText: '+0.6',
        targetLabel: '10–25 klx',
        sparkline: const [
          15.2,
          16.8,
          17.4,
          16.2,
          18.0,
          19.2,
          18.6,
          17.9,
          19.1,
          18.8,
          18.2,
          18.4,
        ],
      ),
      SensorReading(
        type: SensorType.battery,
        displayValue: _fixed(battery, 1),
        unit: 'V',
        status: batteryStatus,
        statusLabel: batteryLabel,
        trend: TrendDirection.down,
        trendText: '-0.1V',
        targetLabel: '12.2–13.6V',
        sparkline: const [
          12.4,
          12.3,
          12.2,
          12.1,
          12.0,
          12.0,
          11.9,
          11.9,
          11.8,
          11.8,
          11.7,
          11.7,
        ],
      ),
    ];

    final alerts = <SystemAlert>[];

    if (waterLevel < 40) {
      alerts.add(
        SystemAlert(
          kind: AlertKind.waterLevel,
          severity: AlertSeverity.warning,
          title: 'Water level is low',
          message: 'Reservoir is at $waterLevel%, below the 40% refill line.',
          recommendation:
              'Top up the nutrient reservoir and check that the float sensor '
              'moves freely.',
          timeLabel: 'Ongoing',
        ),
      );
    }

    if (battery < 12.0) {
      alerts.add(
        SystemAlert(
          kind: AlertKind.battery,
          severity: AlertSeverity.warning,
          title: 'Battery voltage is low',
          message:
              'Solar battery is at ${_fixed(battery, 1)} V, below the 12.0 V '
              'reserve.',
          recommendation:
              'Check the solar panel for shading and confirm the charge '
              'controller is actively charging.',
          timeLabel: 'Ongoing',
        ),
      );
    }

    if (temperatureStatus != SensorStatus.optimal) {
      alerts.add(
        SystemAlert(
          kind: AlertKind.temperature,
          severity: _severityFor(temperatureStatus),
          title: 'Temperature is ${temperatureLabel.toLowerCase()}',
          message:
              'Air temperature is ${_fixed(temperature, 1)}°C against a target '
              'of 18–28°C.',
          recommendation:
              'Improve airflow around the tower and check that it is not in '
              'direct afternoon sun.',
          timeLabel: 'Ongoing',
        ),
      );
    }

    if (humidityStatus != SensorStatus.optimal) {
      alerts.add(
        SystemAlert(
          kind: AlertKind.humidity,
          severity: _severityFor(humidityStatus),
          title: 'Humidity is ${humidityLabel.toLowerCase()}',
          message:
              'Relative humidity is $humidity% against a target of 50–75%.',
          recommendation:
              'Adjust ventilation and inspect the grow-area enclosure for '
              'unusual drafts.',
          timeLabel: 'Ongoing',
        ),
      );
    }

    if (phStatus != SensorStatus.optimal) {
      alerts.add(
        SystemAlert(
          kind: AlertKind.ph,
          severity: _severityFor(phStatus),
          title: 'pH is ${phLabel.toLowerCase()}',
          message:
              'Nutrient solution pH is ${_fixed(ph, 1)} against a target '
              'of 5.8–6.8.',
          recommendation:
              'Recalibrate the pH probe, then adjust the reservoir gradually '
              'with pH down or pH up solution.',
          timeLabel: 'Ongoing',
        ),
      );
    }

    if (ecStatus != SensorStatus.optimal) {
      alerts.add(
        SystemAlert(
          kind: AlertKind.nutrient,
          severity: _severityFor(ecStatus),
          title: 'Nutrient concentration is ${ecLabel.toLowerCase()}',
          message:
              'Electrical conductivity is ${_fixed(ec, 2)} mS/cm against a '
              'target of 1.0–1.8 mS/cm.',
          recommendation:
              'Mix fresh nutrient solution to the crop schedule and stir the '
              'reservoir before re-testing.',
          timeLabel: 'Ongoing',
        ),
      );
    }

    return DashboardSnapshot(
      sensors: sensors,
      pump: const PumpInfo(
        isRunning: true,
        modeLabel: 'Automatic mode',
        cycleLabel: 'Cycle 2 of 6',
        flowRateLabel: '1.8 L/min',
        lastCycleLabel: '12 min ago',
        nextCycleLabel: 'in 18 min',
      ),
      alerts: alerts,
      updatedAt: now,
    );
  }

  double _jitter(double base, double amplitude) {
    return base + ((_random.nextDouble() * 2) - 1) * amplitude;
  }

  double _round(double value, int decimals) {
    final factor = pow(10, decimals);
    return (value * factor).round() / factor;
  }

  String _fixed(double value, int decimals) => value.toStringAsFixed(decimals);

  AlertSeverity _severityFor(SensorStatus status) =>
      status == SensorStatus.critical
      ? AlertSeverity.critical
      : AlertSeverity.warning;

  /// Classifies a reading against target ([optimalMin]–[optimalMax]) and
  /// tolerated warning ([warningMin]–[warningMax]) bands.
  (SensorStatus, String) _rangeStatus(
    double value, {
    required double optimalMin,
    required double optimalMax,
    required double warningMin,
    required double warningMax,
  }) {
    if (value >= optimalMin && value <= optimalMax) {
      return (SensorStatus.optimal, 'Optimal');
    }

    final isHigh = value > optimalMax;

    if (value >= warningMin && value <= warningMax) {
      return (SensorStatus.warning, isHigh ? 'High' : 'Low');
    }

    return (SensorStatus.critical, isHigh ? 'Critical high' : 'Critical low');
  }

  /// Classifies a reading where only the lower bound matters (tank level and
  /// battery reserve).
  (SensorStatus, String) _minStatus(
    double value, {
    required double optimalMin,
    required double warningMin,
  }) {
    if (value >= optimalMin) return (SensorStatus.optimal, 'Optimal');
    if (value >= warningMin) return (SensorStatus.warning, 'Low');
    return (SensorStatus.critical, 'Critical');
  }
}
