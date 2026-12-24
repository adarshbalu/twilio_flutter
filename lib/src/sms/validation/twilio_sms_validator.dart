import 'package:twilio_flutter/src/shared/validation/base_validator.dart';

/// Input validator for SMS operations.
class TwilioSmsValidator extends BaseValidator {
  /// Validates that [number] for [field] is not null.
  void validateNullNumber(String? number, String field) {
    if (number == null) {
      throw Exception('Input $field number is null');
    }
  }

  /// Validates that [number] is a valid E.164 phone number.
  void validateNumber(String number) => validatePhoneNumber(number);
}
