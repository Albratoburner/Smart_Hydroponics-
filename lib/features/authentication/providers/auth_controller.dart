import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/providers/shared_preferences_provider.dart';
import '../../../data/services/local_auth_service.dart';
import '../../../domain/entities/app_user.dart';
import '../../../domain/entities/auth_state.dart';

final localAuthServiceProvider = Provider<LocalAuthService>(
  (ref) => const LocalAuthService(),
);

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

/// Owns the local session and exposes sign-in / sign-out actions to the UI.
///
/// A session is restored only when "Remember me" was selected. No token or
/// password is ever written to disk — only the demo account's email address.
class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    final savedEmail = ref
        .watch(sharedPreferencesProvider)
        .getString(AppConstants.sessionPrefsKey);

    if (savedEmail == AppUser.demo.email) {
      return const AuthState.signedIn(AppUser.demo);
    }

    return const AuthState.signedOut();
  }

  Future<void> signIn({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    if (state.isBusy) return;

    state = const AuthState.signingIn();

    try {
      final user = await ref
          .read(localAuthServiceProvider)
          .signIn(email: email, password: password);

      final preferences = ref.read(sharedPreferencesProvider);
      if (rememberMe) {
        await preferences.setString(AppConstants.sessionPrefsKey, user.email);
      } else {
        await preferences.remove(AppConstants.sessionPrefsKey);
      }

      state = AuthState.signedIn(user);
    } on AuthException catch (error) {
      state = AuthState.signedOut(error.message);
    } catch (_) {
      state = const AuthState.signedOut(
        'Something went wrong while signing in. Please try again.',
      );
    }
  }

  /// Clears a previous error as soon as the user edits the form again.
  void clearError() {
    if (state.errorMessage != null) {
      state = const AuthState.signedOut();
    }
  }

  Future<void> signOut() async {
    await ref
        .read(sharedPreferencesProvider)
        .remove(AppConstants.sessionPrefsKey);
    state = const AuthState.signedOut();
  }
}
