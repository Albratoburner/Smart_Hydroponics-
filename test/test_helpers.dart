import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_hydroponics/app.dart';
import 'package:smart_hydroponics/core/providers/shared_preferences_provider.dart';
import 'package:smart_hydroponics/data/services/local_auth_service.dart';
import 'package:smart_hydroponics/features/authentication/providers/auth_controller.dart';

/// Pumps the real app with local preferences and instant demo authentication.
Future<SharedPreferences> pumpSmartHydroponics(
  WidgetTester tester, {
  Map<String, Object> initialValues = const <String, Object>{},
  Size size = const Size(390, 844),
  double textScaleFactor = 1.0,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  tester.platformDispatcher.textScaleFactorTestValue = textScaleFactor;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  SharedPreferences.setMockInitialValues(initialValues);
  final preferences = await SharedPreferences.getInstance();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        localAuthServiceProvider.overrideWithValue(
          const LocalAuthService(latency: Duration.zero),
        ),
      ],
      child: const SmartHydroponicsApp(),
    ),
  );
  await tester.pumpAndSettle();

  return preferences;
}

/// Taps "Autofill" and submits the demo login form.
Future<void> signInWithDemoAccount(WidgetTester tester) async {
  final autofill = find.byKey(const ValueKey('demo_autofill_button'));
  await tester.ensureVisible(autofill);
  await tester.pumpAndSettle();
  await tester.tap(autofill);
  await tester.pumpAndSettle();

  final submit = find.byKey(const ValueKey('login_submit_button'));
  await tester.ensureVisible(submit);
  await tester.pumpAndSettle();
  await tester.tap(submit);
  await tester.pumpAndSettle();
}
