import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_hydroponics/core/constants/app_constants.dart';
import 'package:smart_hydroponics/features/authentication/screens/login_screen.dart';
import 'package:smart_hydroponics/features/dashboard/screens/home_screen.dart';

import 'font_loader.dart';
import 'test_helpers.dart';

Map<String, Object> get _rememberedSession => {
  AppConstants.sessionPrefsKey: AppConstants.demoEmail,
  AppConstants.themePrefsKey: 'light',
};

void main() {
  setUpAll(loadAppFonts);

  group('Home dashboard', () {
    testWidgets('shows demo health, all seven sensors, pump and alerts', (
      tester,
    ) async {
      await pumpSmartHydroponics(tester, initialValues: _rememberedSession);

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);

      // Explicitly labelled demo data.
      expect(find.text('DEMO DATA'), findsOneWidget);
      expect(find.text('ESP32 · SIMULATED'), findsOneWidget);
      expect(
        find.textContaining('all sensor values are simulated'),
        findsOneWidget,
      );

      // Health summary: 5 optimal, 2 warning => 86/100.
      expect(find.text('86'), findsOneWidget);
      expect(find.text('Needs attention'), findsOneWidget);
      expect(find.text('5 Optimal'), findsOneWidget);
      expect(find.text('2 Warning'), findsOneWidget);
      expect(find.text('0 Critical'), findsOneWidget);

      // Seven sensor cards.
      expect(find.text('Temperature'), findsOneWidget);
      expect(find.text('Humidity'), findsOneWidget);
      expect(find.text('pH'), findsWidgets);
      expect(find.text('Nutrient (EC)'), findsOneWidget);
      expect(find.text('Water level'), findsOneWidget);
      expect(find.text('Light intensity'), findsOneWidget);
      expect(find.text('Battery voltage'), findsOneWidget);
      expect(find.text('Optimal'), findsNWidgets(5));
      expect(find.text('Low'), findsNWidgets(2));

      // Water pump summary.
      expect(find.text('Water pump'), findsOneWidget);
      expect(find.text('Running smoothly'), findsOneWidget);
      expect(find.text('Automatic mode · Cycle 2 of 6'), findsOneWidget);
      expect(find.text('1.8 L/min'), findsOneWidget);

      // Active alerts summary.
      expect(find.text('Active alerts'), findsOneWidget);
      expect(find.text('Water level is low'), findsOneWidget);
      expect(find.text('Battery voltage is low'), findsOneWidget);
      expect(find.textContaining('Reservoir is at'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('opens alert details with recommendations and closes', (
      tester,
    ) async {
      await pumpSmartHydroponics(tester, initialValues: _rememberedSession);

      final detailsButton = find.byKey(const ValueKey('alerts_details_button'));
      await tester.ensureVisible(detailsButton);
      await tester.pumpAndSettle();
      await tester.tap(detailsButton);
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('alerts_sheet_close')), findsOneWidget);
      expect(find.text('RECOMMENDED ACTION'), findsNWidgets(2));
      expect(
        find.textContaining('Top up the nutrient reservoir'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Check the solar panel for shading'),
        findsOneWidget,
      );
      expect(find.text('Simulated readings · demo workspace'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('alerts_sheet_close')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('alerts_sheet_close')), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('theme toggle switches to dark mode and persists it', (
      tester,
    ) async {
      final preferences = await pumpSmartHydroponics(
        tester,
        initialValues: _rememberedSession,
      );

      Brightness brightness() =>
          Theme.of(tester.element(find.byType(HomeScreen))).brightness;

      expect(brightness(), Brightness.light);

      await tester.tap(find.byKey(const ValueKey('home_theme_toggle')));
      await tester.pumpAndSettle();

      expect(brightness(), Brightness.dark);
      expect(preferences.getString(AppConstants.themePrefsKey), 'dark');
      expect(find.text('DEMO DATA'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const ValueKey('home_theme_toggle')));
      await tester.pumpAndSettle();

      expect(brightness(), Brightness.light);
      expect(preferences.getString(AppConstants.themePrefsKey), 'light');
    });

    testWidgets('refresh regenerates demo readings without errors', (
      tester,
    ) async {
      await pumpSmartHydroponics(tester, initialValues: _rememberedSession);

      expect(find.textContaining('Last updated'), findsOneWidget);

      final refresh = find.byKey(const ValueKey('dashboard_refresh_button'));
      await tester.ensureVisible(refresh);
      await tester.pumpAndSettle();
      await tester.tap(refresh);
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();

      expect(find.text('DEMO DATA'), findsOneWidget);
      expect(find.text('Water level is low'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'renders without overflow across phone, tablet and desktop sizes',
      (tester) async {
        const homeSizes = <Size>[
          Size(320, 640),
          Size(360, 800),
          Size(390, 844),
          Size(768, 1024),
          Size(1024, 768),
          Size(1280, 900),
        ];

        for (final theme in ['light', 'dark']) {
          for (final size in homeSizes) {
            await pumpSmartHydroponics(
              tester,
              initialValues: {
                AppConstants.sessionPrefsKey: AppConstants.demoEmail,
                AppConstants.themePrefsKey: theme,
              },
              size: size,
            );

            expect(
              tester.takeException(),
              isNull,
              reason: 'Home overflowed at $size in $theme mode',
            );
            expect(find.byType(HomeScreen), findsOneWidget);
            expect(find.text('Temperature'), findsOneWidget);
          }
        }
      },
    );
  });

  group('Accessibility text scaling', () {
    testWidgets('login and home stay overflow-free at 1.3x text on a phone', (
      tester,
    ) async {
      for (final theme in ['light', 'dark']) {
        await pumpSmartHydroponics(
          tester,
          initialValues: {AppConstants.themePrefsKey: theme},
          size: const Size(360, 800),
          textScaleFactor: 1.3,
        );

        expect(
          tester.takeException(),
          isNull,
          reason: 'Login overflowed at 1.3x text in $theme mode',
        );

        await signInWithDemoAccount(tester);

        expect(
          tester.takeException(),
          isNull,
          reason: 'Home overflowed at 1.3x text in $theme mode',
        );
        expect(find.byType(HomeScreen), findsOneWidget);

        final detailsButton = find.byKey(
          const ValueKey('alerts_details_button'),
        );
        await tester.ensureVisible(detailsButton);
        await tester.pumpAndSettle();
        await tester.tap(detailsButton);
        await tester.pumpAndSettle();

        expect(
          tester.takeException(),
          isNull,
          reason: 'Alerts sheet overflowed at 1.3x text in $theme mode',
        );

        await tester.tap(find.byKey(const ValueKey('alerts_sheet_close')));
        await tester.pumpAndSettle();
      }
    });
  });

  group('Login responsiveness', () {
    testWidgets('renders without overflow across compact and wide sizes', (
      tester,
    ) async {
      const loginSizes = <Size>[
        Size(320, 640),
        Size(360, 800),
        Size(390, 844),
        Size(768, 1024),
        Size(920, 600),
        Size(1280, 900),
        Size(1440, 900),
      ];

      for (final theme in ['light', 'dark']) {
        for (final size in loginSizes) {
          await pumpSmartHydroponics(
            tester,
            initialValues: {AppConstants.themePrefsKey: theme},
            size: size,
          );

          expect(
            tester.takeException(),
            isNull,
            reason: 'Login overflowed at $size in $theme mode',
          );
          expect(find.byType(LoginScreen), findsOneWidget);
          expect(find.text('Welcome back'), findsOneWidget);
        }
      }
    });
  });
}
