import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_hydroponics/data/services/demo_sensor_service.dart';
import 'package:smart_hydroponics/domain/entities/dashboard_snapshot.dart';
import 'package:smart_hydroponics/domain/entities/sensor_reading.dart';

void main() {
  group('DemoSensorService', () {
    test('always returns seven clearly bounded demo readings', () {
      final service = DemoSensorService(random: Random(42));

      for (var i = 0; i < 40; i++) {
        final snapshot = service.snapshot();

        expect(snapshot.sensors, hasLength(7));
        expect(
          snapshot.sensors.map((sensor) => sensor.type).toSet(),
          SensorType.values.toSet(),
        );
        expect(snapshot.optimalCount, 5);
        expect(snapshot.warningCount, 2);
        expect(snapshot.criticalCount, 0);
        expect(snapshot.healthScore, 86);
        expect(snapshot.healthLabel, 'Needs attention');
        expect(snapshot.alerts, hasLength(2));
        expect(
          snapshot.alerts.map((alert) => alert.kind),
          containsAll(<AlertKind>[AlertKind.waterLevel, AlertKind.battery]),
        );
        expect(
          snapshot.alerts.every((a) => a.severity == AlertSeverity.warning),
          isTrue,
        );
        expect(snapshot.pump.isRunning, isTrue);
      }
    });

    test('keeps simulated values inside safe bands across refreshes', () {
      final service = DemoSensorService(random: Random(7));

      for (var i = 0; i < 40; i++) {
        final snapshot = service.snapshot();
        double valueOf(SensorType type) {
          final sensor = snapshot.sensors.firstWhere((s) => s.type == type);
          return double.parse(sensor.displayValue);
        }

        expect(valueOf(SensorType.temperature), inInclusiveRange(24.3, 24.9));
        expect(valueOf(SensorType.humidity), inInclusiveRange(66, 70));
        expect(valueOf(SensorType.ph), inInclusiveRange(6.1, 6.2));
        expect(valueOf(SensorType.nutrient), inInclusiveRange(1.39, 1.45));
        expect(valueOf(SensorType.waterLevel), inInclusiveRange(36, 38));
        expect(valueOf(SensorType.light), inInclusiveRange(18.1, 18.7));
        expect(valueOf(SensorType.battery), inInclusiveRange(11.6, 11.7));
      }
    });
  });

  group('DashboardSnapshot', () {
    test('derives health score from warning and critical counts', () {
      final now = DateTime(2026, 12, 16, 9);
      SensorReading reading(SensorStatus status) => SensorReading(
        type: SensorType.temperature,
        displayValue: '0',
        unit: '',
        status: status,
        statusLabel: status.name,
        trend: TrendDirection.flat,
        trendText: '0',
        targetLabel: '',
        sparkline: const <double>[0, 1],
      );

      final snapshot = DashboardSnapshot(
        sensors: [
          reading(SensorStatus.optimal),
          reading(SensorStatus.warning),
          reading(SensorStatus.warning),
          reading(SensorStatus.critical),
        ],
        pump: const PumpInfo(
          isRunning: true,
          modeLabel: 'Auto',
          cycleLabel: '1',
          flowRateLabel: '1 L/min',
          lastCycleLabel: 'now',
          nextCycleLabel: 'later',
        ),
        alerts: const <SystemAlert>[],
        updatedAt: now,
      );

      expect(snapshot.healthScore, 70);
      expect(snapshot.healthLabel, 'Needs attention');
      expect(snapshot.optimalCount, 1);
      expect(snapshot.warningCount, 2);
      expect(snapshot.criticalCount, 1);
    });
  });
}
