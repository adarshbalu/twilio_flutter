import 'package:test/test.dart';
import 'package:twilio_flutter/src/shared/validation/base_validator.dart';
import 'package:twilio_flutter/src/sms/validation/twilio_sms_validator.dart';
import 'package:twilio_flutter/src/whatsapp/validation/twilio_whatsapp_validator.dart';

void main() {
  group('BaseValidator & subclasses', () {
    final smsValidator = TwilioSmsValidator();
    final whatsAppValidator = TwilioWhatsAppValidator();

    test('validateNullNumber throws when null and passes when non-null', () {
      expect(
          () => smsValidator.validateNullNumber(null, 'to'), throwsException);
      expect(() => smsValidator.validateNullNumber('+15551234567', 'to'),
          returnsNormally);
    });

    test('validatePhoneNumber accepts valid E.164 numbers of varying lengths',
        () {
      expect(
          () => smsValidator.validateNumber('+14155552671'), returnsNormally);
      expect(
          () => smsValidator.validateNumber('+442071838750'), returnsNormally);
      expect(() => smsValidator.validateNumber('+6591234567'), returnsNormally);
      expect(() => whatsAppValidator.validateFromNumber('+919876543210'),
          returnsNormally);
    });

    test('validatePhoneNumber rejects invalid numbers', () {
      expect(() => smsValidator.validateNumber('14155552671'),
          throwsFormatException);
      expect(() => smsValidator.validateNumber('+0123456789'),
          throwsFormatException);
      expect(() => BaseValidator().validatePhoneNumber('abc'),
          throwsFormatException);
    });

    test('validateDateTime accepts ISO-8601 > 15 minutes in future', () {
      final future = DateTime.now()
          .toUtc()
          .add(const Duration(minutes: 20))
          .toIso8601String();
      expect(() => smsValidator.validateDateTime(future), returnsNormally);
      expect(() => whatsAppValidator.validateDateTime(future), returnsNormally);
    });

    test('validateDateTime rejects invalid format or < 15 minutes in future',
        () {
      expect(() => smsValidator.validateDateTime('not-a-date'),
          throwsFormatException);

      final tooSoon = DateTime.now()
          .toUtc()
          .add(const Duration(minutes: 5))
          .toIso8601String();
      expect(
        () => smsValidator.validateDateTime(tooSoon),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('after current time'),
          ),
        ),
      );
    });

    test('validateAlphanumericSenderId accepts valid IDs and rejects invalid',
        () {
      expect(() => smsValidator.validateAlphanumericSenderId('MyBrand'),
          returnsNormally);
      expect(() => smsValidator.validateAlphanumericSenderId('ACME 123'),
          returnsNormally);
      expect(() => smsValidator.validateAlphanumericSenderId('123456'),
          throwsFormatException);
      expect(
          () => smsValidator.validateAlphanumericSenderId('TooLongBrandName'),
          throwsFormatException);
      expect(() => smsValidator.validateAlphanumericSenderId('My@Brand!'),
          throwsFormatException);
    });
  });
}
