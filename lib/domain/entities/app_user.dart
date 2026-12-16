import '../../core/constants/app_constants.dart';

/// A signed-in user of the application.
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  /// The only account available in this offline demonstration build.
  static const AppUser demo = AppUser(
    id: 'demo-farm-manager',
    name: AppConstants.demoUserName,
    email: AppConstants.demoEmail,
    role: 'Farm Manager · Tower 01',
  );

  final String id;
  final String name;
  final String email;
  final String role;

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();

    if (parts.isEmpty) return 'SH';
    if (parts.length == 1) {
      final single = parts.first;
      return (single.length >= 2 ? single.substring(0, 2) : single)
          .toUpperCase();
    }

    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
