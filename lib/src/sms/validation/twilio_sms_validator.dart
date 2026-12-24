import 'package:twilio_flutter/src/shared/validation/base_validator.dart';

/// Input validator for SMS operations.
class TwilioSmsValidator extends BaseValidator {
  static final RegExp _alphanumericSenderRegex =
      RegExp(r'^(?=.*[a-zA-Z])[a-zA-Z0-9 ]{1,11}$');

  /// Validates that [number] for [field] is not null.
  void validateNullNumber(String? number, String field) {
    if (number == null) {
      throw Exception('Input $field number is null');
    }
  }

  /// Validates that [number] is a valid E.164 phone number.
  void validateNumber(String number) => validatePhoneNumber(number);

  /// Validates that [senderId] is a valid Twilio Alphanumeric Sender ID
  /// (1-11 alphanumeric characters or spaces, containing at least one letter).
  void validateAlphanumericSenderId(String senderId) {
    if (!_alphanumericSenderRegex.hasMatch(senderId)) {
      throw FormatException(
          'Invalid Alphanumeric Sender ID: $senderId (must be 1-11 alphanumeric/space chars with at least one letter)');
    }
  }
}
