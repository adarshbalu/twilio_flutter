import 'package:twilio_flutter/src/shared/exceptions/http_exception.dart';
import 'package:twilio_flutter/src/shared/exceptions/twilio_flutter_exception.dart';

/// Executes [action] and wraps any [HttpCallException] into a
/// [TwilioFlutterException] with [errorMessage].
Future<T> guardHttpCall<T>(
  Future<T> Function() action,
  String errorMessage,
) async {
  try {
    return await action();
  } on HttpCallException catch (e) {
    throw TwilioFlutterException(
      message: errorMessage,
      thrownException: e,
    );
  }
}
