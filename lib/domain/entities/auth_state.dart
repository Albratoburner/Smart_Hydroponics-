import 'app_user.dart';

enum AuthStatus { signedOut, signingIn, signedIn }

/// Immutable state of the local authentication flow.
class AuthState {
  const AuthState.signedOut([this.errorMessage])
    : status = AuthStatus.signedOut,
      user = null;

  const AuthState.signingIn()
    : status = AuthStatus.signingIn,
      user = null,
      errorMessage = null;

  const AuthState.signedIn(AppUser this.user)
    : status = AuthStatus.signedIn,
      errorMessage = null;

  final AuthStatus status;
  final AppUser? user;
  final String? errorMessage;

  bool get isSignedIn => status == AuthStatus.signedIn && user != null;

  bool get isBusy => status == AuthStatus.signingIn;
}
