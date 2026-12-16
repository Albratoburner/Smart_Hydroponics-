import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_hydroponics/core/constants/app_constants.dart';
import 'package:smart_hydroponics/core/providers/shared_preferences_provider.dart';
import 'package:smart_hydroponics/data/services/local_auth_service.dart';
import 'package:smart_hydroponics/domain/entities/auth_state.dart';
import 'package:smart_hydroponics/features/authentication/providers/auth_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<({ProviderContainer container, SharedPreferences prefs})> build({
    Map<String, Object> initialValues = const <String, Object>{},
  }) async {
    SharedPreferences.setMockInitialValues(initialValues);
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        localAuthServiceProvider.overrideWithValue(
          const LocalAuthService(latency: Duration.zero),
        ),
      ],
    );
    addTearDown(container.dispose);
    return (container: container, prefs: prefs);
  }

  test('starts signed out when there is no stored session', () async {
    final env = await build();

    final state = env.container.read(authControllerProvider);
    expect(state.status, AuthStatus.signedOut);
    expect(state.isSignedIn, isFalse);
    expect(state.errorMessage, isNull);
  });

  test('signs in with the demo account and remembers the session', () async {
    final env = await build();
    final notifier = env.container.read(authControllerProvider.notifier);

    await notifier.signIn(
      email: '  DEMO@smarthydro.app ',
      password: AppConstants.demoPassword,
      rememberMe: true,
    );

    final state = env.container.read(authControllerProvider);
    expect(state.isSignedIn, isTrue);
    expect(state.user?.name, AppConstants.demoUserName);
    expect(
      env.prefs.getString(AppConstants.sessionPrefsKey),
      AppConstants.demoEmail,
    );
    // Only the email is stored; the password never touches disk.
    expect(
      env.prefs.getKeys().any((key) => key.toLowerCase().contains('password')),
      isFalse,
    );
  });

  test('does not persist a session when Remember me is off', () async {
    final env = await build();
    final notifier = env.container.read(authControllerProvider.notifier);

    await notifier.signIn(
      email: AppConstants.demoEmail,
      password: AppConstants.demoPassword,
      rememberMe: false,
    );

    expect(env.container.read(authControllerProvider).isSignedIn, isTrue);
    expect(env.prefs.getString(AppConstants.sessionPrefsKey), isNull);
  });

  test('returns a clear error for wrong credentials', () async {
    final env = await build();
    final notifier = env.container.read(authControllerProvider.notifier);

    await notifier.signIn(
      email: AppConstants.demoEmail,
      password: 'wrong-password',
      rememberMe: true,
    );

    final state = env.container.read(authControllerProvider);
    expect(state.status, AuthStatus.signedOut);
    expect(state.user, isNull);
    expect(
      state.errorMessage,
      'Incorrect email or password. Use the demo account below.',
    );
    expect(env.prefs.getString(AppConstants.sessionPrefsKey), isNull);
  });

  test('clearError removes the error without changing the session', () async {
    final env = await build();
    final notifier = env.container.read(authControllerProvider.notifier);

    await notifier.signIn(
      email: 'not-an-account@example.com',
      password: 'hydro1234',
      rememberMe: true,
    );
    expect(env.container.read(authControllerProvider).errorMessage, isNotNull);

    notifier.clearError();
    expect(env.container.read(authControllerProvider).errorMessage, isNull);
  });

  test('restores and clears a remembered session', () async {
    final restored = await build(
      initialValues: {AppConstants.sessionPrefsKey: AppConstants.demoEmail},
    );

    final restoredState = restored.container.read(authControllerProvider);
    expect(restoredState.isSignedIn, isTrue);
    expect(restoredState.user?.email, AppConstants.demoEmail);

    await restored.container.read(authControllerProvider.notifier).signOut();
    expect(restored.container.read(authControllerProvider).isSignedIn, isFalse);
    expect(restored.prefs.getString(AppConstants.sessionPrefsKey), isNull);
  });

  test('does not restore a session saved for a different account', () async {
    final env = await build(
      initialValues: {AppConstants.sessionPrefsKey: 'someone@example.com'},
    );

    expect(env.container.read(authControllerProvider).isSignedIn, isFalse);
  });
}
