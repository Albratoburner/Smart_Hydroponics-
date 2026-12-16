/// Application-wide constants.
///
/// The credentials below belong to a local demo account only. They are not
/// connected to Firebase or any other backend and are safe to ship in this
/// offline demonstration build.
abstract final class AppConstants {
  static const String appName = 'Smart Hydroponics';
  static const String appTagline = 'Intelligent Solar-Powered Vertical Farming';
  static const String appVersion = '1.0.0';

  static const String demoEmail = 'demo@smarthydro.app';
  static const String demoPassword = 'hydro1234';
  static const String demoUserName = 'Farm Manager';

  static const String sessionPrefsKey = 'smart_hydroponics.session_email';
  static const String themePrefsKey = 'smart_hydroponics.theme_mode';

  static const Duration authLatency = Duration(milliseconds: 700);
}
