import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_hydroponics/core/constants/app_constants.dart';
import 'package:smart_hydroponics/features/authentication/screens/login_screen.dart';
import 'package:smart_hydroponics/features/dashboard/screens/home_screen.dart';

import 'font_loader.dart';
import 'test_helpers.dart';

void main() {
  setUpAll(loadAppFonts);

  group('Login screen', () {
    testWidgets('shows the brand, demo access and validation messages', (
      tester,
    ) async {
      await pumpSmartHydroponics(
        tester,
        initialValues: {AppConstants.themePrefsKey: 'light'},
      );

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Demo access'), findsOneWidget);
      expect(find.textContaining(AppConstants.demoEmail), findsOneWidget);

      final submit = find.byKey(const ValueKey('login_submit_button'));
      await tester.ensureVisible(submit);
      await tester.pumpAndSettle();
      await tester.tap(submit);
      await tester.pumpAndSettle();

      expect(find.text('Email address is required.'), findsOneWidget);
      expect(find.text('Password is required.'), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('validates malformed email and short password', (tester) async {
      await pumpSmartHydroponics(tester);

      await tester.enterText(
        find.byKey(const ValueKey('login_email_field')),
        'not-an-email',
      );
      await tester.enterText(
        find.byKey(const ValueKey('login_password_field')),
        'short',
      );

      final submit = find.byKey(const ValueKey('login_submit_button'));
      await tester.ensureVisible(submit);
      await tester.pumpAndSettle();
      await tester.tap(submit);
      await tester.pumpAndSettle();

      expect(find.text('Enter a valid email address.'), findsOneWidget);
      expect(
        find.text('Password must be at least 8 characters.'),
        findsOneWidget,
      );
    });

    testWidgets('toggles password visibility', (tester) async {
      await pumpSmartHydroponics(tester);

      final passwordField = find.byKey(const ValueKey('login_password_field'));
      EditableText editableText() => tester.widget<EditableText>(
        find.descendant(of: passwordField, matching: find.byType(EditableText)),
      );

      expect(editableText().obscureText, isTrue);

      final toggle = find.byKey(const ValueKey('login_password_visibility'));
      await tester.ensureVisible(toggle);
      await tester.pumpAndSettle();
      await tester.tap(toggle);
      await tester.pumpAndSettle();

      expect(editableText().obscureText, isFalse);

      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(editableText().obscureText, isTrue);
    });

    testWidgets('shows an error for wrong credentials and clears it on edit', (
      tester,
    ) async {
      await pumpSmartHydroponics(tester);

      final emailField = find.byKey(const ValueKey('login_email_field'));
      final passwordField = find.byKey(const ValueKey('login_password_field'));
      await tester.enterText(emailField, 'farmer@example.com');
      await tester.enterText(passwordField, 'wrongpass1');

      final submit = find.byKey(const ValueKey('login_submit_button'));
      await tester.ensureVisible(submit);
      await tester.pumpAndSettle();
      await tester.tap(submit);
      await tester.pumpAndSettle();

      const errorText =
          'Incorrect email or password. Use the demo account below.';
      expect(find.text(errorText), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);

      await tester.enterText(emailField, 'farmer2@example.com');
      await tester.pumpAndSettle();
      expect(find.text(errorText), findsNothing);
    });

    testWidgets(
      'forgot password dialog explains the offline demo and autofills',
      (tester) async {
        await pumpSmartHydroponics(tester);

        final forgotButton = find.byKey(
          const ValueKey('forgot_password_button'),
        );
        await tester.ensureVisible(forgotButton);
        await tester.pumpAndSettle();
        await tester.tap(forgotButton);
        await tester.pumpAndSettle();

        expect(find.textContaining('Password recovery needs'), findsOneWidget);

        await tester.tap(find.text('Use demo account'));
        await tester.pumpAndSettle();

        expect(find.textContaining('Password recovery needs'), findsNothing);
        final email = tester.widget<TextFormField>(
          find.byKey(const ValueKey('login_email_field')),
        );
        final password = tester.widget<TextFormField>(
          find.byKey(const ValueKey('login_password_field')),
        );
        expect(email.controller?.text, AppConstants.demoEmail);
        expect(password.controller?.text, AppConstants.demoPassword);
      },
    );

    testWidgets('autofill + submit signs in, opens home and signs out again', (
      tester,
    ) async {
      final preferences = await pumpSmartHydroponics(
        tester,
        initialValues: {AppConstants.themePrefsKey: 'light'},
      );

      await signInWithDemoAccount(tester);

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);
      expect(find.text('Sensor readings'), findsOneWidget);
      expect(find.text(AppConstants.demoUserName), findsWidgets);
      expect(
        preferences.getString(AppConstants.sessionPrefsKey),
        AppConstants.demoEmail,
      );
      expect(tester.takeException(), isNull);

      final profileMenu = find.byKey(const ValueKey('profile_menu_button'));
      await tester.ensureVisible(profileMenu);
      await tester.pumpAndSettle();
      await tester.tap(profileMenu);
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('sign_out_menu_item')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('sign_out_menu_item')));
      await tester.pumpAndSettle();

      expect(find.text('Sign out?'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('logout_confirm_button')));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
      expect(find.text('Welcome back'), findsOneWidget);
      expect(preferences.getString(AppConstants.sessionPrefsKey), isNull);
      expect(tester.takeException(), isNull);
    });

    testWidgets('cancelling sign out keeps the user on the dashboard', (
      tester,
    ) async {
      await pumpSmartHydroponics(
        tester,
        initialValues: {
          AppConstants.sessionPrefsKey: AppConstants.demoEmail,
          AppConstants.themePrefsKey: 'light',
        },
      );

      await tester.tap(find.byKey(const ValueKey('profile_menu_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('sign_out_menu_item')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('logout_cancel_button')));
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('Sign out?'), findsNothing);
    });

    testWidgets('wide screens show the brand panel alongside the form', (
      tester,
    ) async {
      await pumpSmartHydroponics(
        tester,
        initialValues: {AppConstants.themePrefsKey: 'light'},
        size: const Size(1280, 900),
      );

      expect(find.text('DEMO PREVIEW'), findsOneWidget);
      expect(find.text('Welcome back'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await signInWithDemoAccount(tester);
      expect(find.byType(HomeScreen), findsOneWidget);
    });
  });
}
