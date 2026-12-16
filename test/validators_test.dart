import 'package:flutter_test/flutter_test.dart';
import 'package:smart_hydroponics/core/utils/formatters.dart';
import 'package:smart_hydroponics/core/utils/validators.dart';

void main() {
  group('AppValidators.email', () {
    test('rejects empty and malformed addresses', () {
      expect(AppValidators.email(null), 'Email address is required.');
      expect(AppValidators.email(''), 'Email address is required.');
      expect(AppValidators.email('   '), 'Email address is required.');
      expect(AppValidators.email('farmer'), 'Enter a valid email address.');
      expect(
        AppValidators.email('farmer@farm'),
        'Enter a valid email address.',
      );
      expect(
        AppValidators.email('farmer@farm..app'),
        'Enter a valid email address.',
      );
    });

    test('accepts a normal email address with surrounding spaces', () {
      expect(AppValidators.email('demo@smarthydro.app'), isNull);
      expect(AppValidators.email('  demo@smarthydro.app  '), isNull);
    });
  });

  group('AppValidators.password', () {
    test('requires a value of at least eight characters', () {
      expect(AppValidators.password(null), 'Password is required.');
      expect(AppValidators.password(''), 'Password is required.');
      expect(
        AppValidators.password('short'),
        'Password must be at least 8 characters.',
      );
      expect(AppValidators.password('hydro1234'), isNull);
    });
  });

  group('AppFormatters', () {
    test('chooses a greeting for each part of the day', () {
      expect(AppFormatters.greetingForHour(2), 'Good night');
      expect(AppFormatters.greetingForHour(9), 'Good morning');
      expect(AppFormatters.greetingForHour(14), 'Good afternoon');
      expect(AppFormatters.greetingForHour(20), 'Good evening');
    });

    test('formats time and short dates for the dashboard', () {
      expect(AppFormatters.timeOfDay(DateTime(2026, 12, 16, 0, 5)), '12:05 AM');
      expect(AppFormatters.timeOfDay(DateTime(2026, 12, 16, 9, 7)), '9:07 AM');
      expect(
        AppFormatters.timeOfDay(DateTime(2026, 12, 16, 15, 45)),
        '3:45 PM',
      );
      expect(AppFormatters.shortDate(DateTime(2026, 12, 16)), 'Wed, 16 Dec');
    });
  });
}
