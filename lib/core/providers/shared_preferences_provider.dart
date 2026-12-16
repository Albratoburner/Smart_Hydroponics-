import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

/// Local persistence used for the demo session and theme preference.
///
/// It is overridden with a real [SharedPreferences] instance in `main()`.
/// Keeping it behind a provider makes the controllers easy to test.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden before reading it.',
  );
});

/// Stores the user's light/dark preference locally. No account or sensor data
/// leaves the device in this build.
final themeControllerProvider = NotifierProvider<ThemeController, ThemeMode>(
  ThemeController.new,
);

class ThemeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final saved = ref
        .watch(sharedPreferencesProvider)
        .getString(AppConstants.themePrefsKey);

    return ThemeMode.values.firstWhere(
      (mode) => mode.name == saved,
      orElse: () => ThemeMode.system,
    );
  }

  /// Switches to the opposite of the theme that is currently visible.
  Future<void> toggle(Brightness effectiveBrightness) async {
    final next = effectiveBrightness == Brightness.dark
        ? ThemeMode.light
        : ThemeMode.dark;

    state = next;
    await ref
        .read(sharedPreferencesProvider)
        .setString(AppConstants.themePrefsKey, next.name);
  }
}
