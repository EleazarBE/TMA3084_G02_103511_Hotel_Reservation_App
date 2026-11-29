import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/validators.dart';

void main() {
  group('Name validation', () {
    test('Empty name is rejected', () {
      expect(BookingValidators.validateName(''), 'Name is required');
    });

    test('Whitespace-only name is rejected', () {
      expect(BookingValidators.validateName('   '), 'Name is required');
    });

    test('Name shorter than 3 characters is rejected', () {
      expect(
        BookingValidators.validateName('Al'),
        'Name must have at least 3 characters',
      );
    });

    test('Valid name is accepted', () {
      expect(BookingValidators.validateName('Alex'), isNull);
    });

    test('Name with surrounding spaces is accepted after trimming', () {
      expect(BookingValidators.validateName('  Alex  '), isNull);
    });
  });

  group('Phone validation', () {
    test('Empty phone number is rejected', () {
      expect(
        BookingValidators.validatePhone(''),
        'Phone number is required',
      );
    });

    test('Nine-digit phone number is rejected', () {
      expect(
        BookingValidators.validatePhone('123456789'),
        'Use 10 or 11 digits, numbers only',
      );
    });

    test('Twelve-digit phone number is rejected', () {
      expect(
        BookingValidators.validatePhone('123456789012'),
        'Use 10 or 11 digits, numbers only',
      );
    });

    test('Phone number containing letters is rejected', () {
      expect(
        BookingValidators.validatePhone('12345abcde'),
        'Use 10 or 11 digits, numbers only',
      );
    });

    test('Valid 10-digit phone number is accepted', () {
      expect(BookingValidators.validatePhone('0123456789'), isNull);
    });

    test('Valid 11-digit phone number is accepted', () {
      expect(BookingValidators.validatePhone('01234567890'), isNull);
    });
  });

  group('Check-in date validation', () {
    test('Missing check-in date is rejected', () {
      expect(
        BookingValidators.validateCheckInDate(null),
        'Please select a check-in date',
      );
    });

    test('Valid check-in date is accepted', () {
      expect(
        BookingValidators.validateCheckInDate(DateTime(2027, 1, 15)),
        isNull,
      );
    });
  });

  group('Hotel policy validation', () {
    test('Unaccepted hotel policy is rejected', () {
      expect(
        BookingValidators.validatePolicy(false),
        'Please accept the hotel policy',
      );
    });

    test('Accepted hotel policy is valid', () {
      expect(BookingValidators.validatePolicy(true), isNull);
    });
  });
}
