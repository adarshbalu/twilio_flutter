import 'package:twilio_flutter/src/shared/validation/base_validator.dart';

/// Input validator for WhatsApp operations.
class TwilioWhatsAppValidator extends BaseValidator {
  /// Validates that [fromNumber] is a valid E.164 phone number.
  void validateFromNumber(String fromNumber) =>
      validatePhoneNumber(fromNumber);
}
