import 'package:feedback_app/core/utils/validators.dart';
import 'package:test/test.dart';

void main() {
  group('Validators.validateEmail', () {
    test('accepts a normal email', () {
      expect(Validators.validateEmail('priya@example.com'), isNull);
    });

    test('rejects a missing @', () {
      expect(Validators.validateEmail('priyaexample.com'), isNotNull);
    });

    test('rejects an empty value', () {
      expect(Validators.validateEmail(''), isNotNull);
    });
  });

  group('Validators.validatePhone', () {
    test('accepts empty input (contact is optional)', () {
      expect(Validators.validatePhone(''), isNull);
    });

    test('accepts an international number', () {
      expect(Validators.validatePhone('+91 98765 43210'), isNull);
    });

    test('rejects too few digits', () {
      expect(Validators.validatePhone('123'), isNotNull);
    });
  });

  group('Validators.isUserDetailsValid', () {
    test('is true for valid details', () {
      expect(
        Validators.isUserDetailsValid(
          name: 'Priya',
          email: 'priya@example.com',
          contact: '',
        ),
        isTrue,
      );
    });

    test('is false for a bad email', () {
      expect(
        Validators.isUserDetailsValid(
          name: 'Priya',
          email: 'not-an-email',
          contact: '',
        ),
        isFalse,
      );
    });
  });

  group('Validators.isBugDetailsValid', () {
    test('is true for a complete bug report', () {
      expect(
        Validators.isBugDetailsValid(
          title: 'Crash on checkout',
          description: 'The app closes when I tap the Pay button.',
        ),
        isTrue,
      );
    });

    test('is false for a too-short description', () {
      expect(
        Validators.isBugDetailsValid(
          title: 'Crash',
          description: 'bad',
        ),
        isFalse,
      );
    });
  });
}
