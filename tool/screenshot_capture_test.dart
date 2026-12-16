import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_hydroponics/app.dart';
import 'package:smart_hydroponics/core/constants/app_constants.dart';
import 'package:smart_hydroponics/core/providers/shared_preferences_provider.dart';
import 'package:smart_hydroponics/data/services/local_auth_service.dart';
import 'package:smart_hydroponics/features/authentication/providers/auth_controller.dart';

/// Development utility: renders polished reference screenshots into
/// `screenshots/` using the real widgets and bundled fonts.
///
/// Run with:
///   flutter test tool/screenshot_capture_test.dart
Future<void> main() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await _loadFonts();

  testWidgets('capture login screenshots', (tester) async {
    await _captureScenario(
      tester,
      fileName: 'login_mobile_light',
      size: const Size(390, 844),
      preferences: {AppConstants.themePrefsKey: 'light'},
    );
    await _captureScenario(
      tester,
      fileName: 'login_mobile_dark',
      size: const Size(390, 844),
      preferences: {AppConstants.themePrefsKey: 'dark'},
    );
    await _captureScenario(
      tester,
      fileName: 'login_desktop_light',
      size: const Size(1280, 900),
      preferences: {AppConstants.themePrefsKey: 'light'},
      pixelRatio: 1.5,
    );
  });

  testWidgets('capture home screenshots', (tester) async {
    final session = {
      AppConstants.sessionPrefsKey: AppConstants.demoEmail,
      AppConstants.themePrefsKey: 'light',
    };

    await _captureScenario(
      tester,
      fileName: 'home_mobile_light_top',
      size: const Size(390, 844),
      preferences: session,
    );
    await _captureScenario(
      tester,
      fileName: 'home_mobile_light_scrolled',
      size: const Size(390, 844),
      preferences: session,
      scrollBy: -760,
    );
    await _captureScenario(
      tester,
      fileName: 'home_mobile_light_bottom',
      size: const Size(390, 844),
      preferences: session,
      scrollBy: -1500,
    );
    await _captureScenario(
      tester,
      fileName: 'home_mobile_dark_top',
      size: const Size(390, 844),
      preferences: {...session, AppConstants.themePrefsKey: 'dark'},
    );
    await _captureScenario(
      tester,
      fileName: 'home_desktop_light',
      size: const Size(1280, 1000),
      preferences: session,
      pixelRatio: 1.5,
    );
    await _captureScenario(
      tester,
      fileName: 'home_desktop_light_bottom',
      size: const Size(1280, 1000),
      preferences: session,
      pixelRatio: 1.5,
      scrollBy: -700,
    );
    await _captureScenario(
      tester,
      fileName: 'home_desktop_dark',
      size: const Size(1280, 1000),
      preferences: {...session, AppConstants.themePrefsKey: 'dark'},
      pixelRatio: 1.5,
    );
  });

  testWidgets('capture alerts sheet screenshot', (tester) async {
    final boundaryKey = await _pumpApp(
      tester,
      size: const Size(390, 844),
      preferences: {
        AppConstants.sessionPrefsKey: AppConstants.demoEmail,
        AppConstants.themePrefsKey: 'light',
      },
    );

    final detailsButton = find.byKey(const ValueKey('alerts_details_button'));
    await tester.ensureVisible(detailsButton);
    await tester.pumpAndSettle();
    await tester.tap(detailsButton);
    await tester.pumpAndSettle();

    await _save(tester, boundaryKey, 'alerts_sheet_mobile_light');
  });
}

Future<void> _captureScenario(
  WidgetTester tester, {
  required String fileName,
  required Size size,
  required Map<String, Object> preferences,
  double pixelRatio = 2,
  double? scrollBy,
}) async {
  final boundaryKey = await _pumpApp(
    tester,
    size: size,
    preferences: preferences,
  );

  if (scrollBy != null) {
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      Offset(0, scrollBy),
    );
    await tester.pumpAndSettle();
  }

  await _save(tester, boundaryKey, fileName, pixelRatio: pixelRatio);
}

Future<GlobalKey> _pumpApp(
  WidgetTester tester, {
  required Size size,
  required Map<String, Object> preferences,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;

  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues(preferences);
  final prefs = await SharedPreferences.getInstance();
  final boundaryKey = GlobalKey();

  await tester.pumpWidget(
    RepaintBoundary(
      key: boundaryKey,
      child: ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          localAuthServiceProvider.overrideWithValue(
            const LocalAuthService(latency: Duration.zero),
          ),
        ],
        child: const SmartHydroponicsApp(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return boundaryKey;
}

Future<void> _save(
  WidgetTester tester,
  GlobalKey boundaryKey,
  String fileName, {
  double pixelRatio = 2,
}) async {
  final boundary =
      boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;

  final bytes = await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return byteData!.buffer.asUint8List();
  });

  final directory = Directory('screenshots');
  if (!directory.existsSync()) {
    directory.createSync(recursive: true);
  }
  final file = File('${directory.path}/$fileName.png');
  file.writeAsBytesSync(bytes!);
  // ignore: avoid_print
  print('Saved ${file.path}');
}

Future<void> _loadFonts() async {
  final loader = FontLoader('Plus Jakarta Sans')
    ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans-400.ttf'))
    ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans-500.ttf'))
    ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans-600.ttf'))
    ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans-700.ttf'))
    ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans-800.ttf'));

  // Widget tests disable asset fonts by default; load Material icons manually
  // so screenshots render real icons instead of placeholder boxes.
  final iconLoader = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));

  await Future.wait([loader.load(), iconLoader.load()]);
}
