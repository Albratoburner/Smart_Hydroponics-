import '../../core/constants/app_constants.dart';
import '../../domain/entities/app_user.dart';

/// Error type thrown by [LocalAuthService] with a user-safe message.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Local-only stand-in for Firebase Authentication.
///
/// There is no network call here. The service validates the single demo
/// account and introduces a short latency so the loading state behaves like a
/// real sign-in request. Replacing it with a Firebase implementation later
/// only requires a new [LocalAuthService]-compatible service.
class LocalAuthService {
  const LocalAuthService({this.latency = AppConstants.authLatency});

  final Duration latency;

  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }

    final normalizedEmail = email.trim().toLowerCase();
    final isDemoAccount =
        normalizedEmail == AppConstants.demoEmail &&
        password == AppConstants.demoPassword;

    if (!isDemoAccount) {
      throw const AuthException(
        'Incorrect email or password. Use the demo account below.',
      );
    }

    return AppUser.demo;
  }
}
