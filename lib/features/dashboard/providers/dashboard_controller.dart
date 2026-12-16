import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/services/demo_sensor_service.dart';
import '../../../domain/entities/dashboard_snapshot.dart';

final demoSensorServiceProvider = Provider<DemoSensorService>(
  (ref) => DemoSensorService(),
);

final dashboardControllerProvider =
    NotifierProvider<DashboardController, DashboardSnapshot>(
      DashboardController.new,
    );

/// Holds the simulated dashboard snapshot. Calling [refresh] generates a new
/// snapshot with slightly different readings and a fresh timestamp.
class DashboardController extends Notifier<DashboardSnapshot> {
  @override
  DashboardSnapshot build() {
    return ref.watch(demoSensorServiceProvider).snapshot();
  }

  void refresh() {
    state = ref.read(demoSensorServiceProvider).snapshot();
  }
}
