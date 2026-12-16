import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/dashboard_snapshot.dart';
import '../../../domain/entities/sensor_reading.dart';

typedef StatusPalette = ({Color soft, Color foreground, Color accent});

extension SensorTypeVisuals on SensorType {
  String get label => switch (this) {
    SensorType.temperature => 'Temperature',
    SensorType.humidity => 'Humidity',
    SensorType.ph => 'pH',
    SensorType.nutrient => 'Nutrient (EC)',
    SensorType.waterLevel => 'Water level',
    SensorType.light => 'Light intensity',
    SensorType.battery => 'Battery voltage',
  };

  IconData get icon => switch (this) {
    SensorType.temperature => Icons.thermostat_rounded,
    SensorType.humidity => Icons.water_drop_outlined,
    SensorType.ph => Icons.science_outlined,
    SensorType.nutrient => Icons.grass_rounded,
    SensorType.waterLevel => Icons.waves_rounded,
    SensorType.light => Icons.wb_sunny_outlined,
    SensorType.battery => Icons.battery_charging_full_rounded,
  };
}

StatusPalette statusPaletteFor(SensorStatus status, AppColors colors) {
  return switch (status) {
    SensorStatus.optimal => (
      soft: colors.successSoft,
      foreground: colors.successText,
      accent: colors.teal,
    ),
    SensorStatus.warning => (
      soft: colors.warningSoft,
      foreground: colors.warningText,
      accent: colors.warning,
    ),
    SensorStatus.critical => (
      soft: colors.dangerSoft,
      foreground: colors.dangerText,
      accent: colors.danger,
    ),
  };
}

extension AlertKindVisuals on AlertKind {
  IconData get icon => switch (this) {
    AlertKind.waterLevel => Icons.water_drop_rounded,
    AlertKind.battery => Icons.battery_alert_rounded,
    AlertKind.temperature => Icons.device_thermostat_rounded,
    AlertKind.humidity => Icons.air_rounded,
    AlertKind.ph => Icons.science_rounded,
    AlertKind.nutrient => Icons.grass_rounded,
    AlertKind.device => Icons.sensors_off_rounded,
  };
}

StatusPalette alertPaletteFor(AlertSeverity severity, AppColors colors) {
  return severity == AlertSeverity.critical
      ? (
          soft: colors.dangerSoft,
          foreground: colors.dangerText,
          accent: colors.danger,
        )
      : (
          soft: colors.warningSoft,
          foreground: colors.warningText,
          accent: colors.warning,
        );
}
