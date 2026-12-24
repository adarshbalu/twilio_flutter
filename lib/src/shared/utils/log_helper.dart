import 'package:logging/logging.dart';

/// Structured logger wrapper backed by `package:logging`.
class LogHelper {
  final Logger _logger;

  LogHelper({required String className}) : _logger = Logger(className);

  void fine(String message) => _logger.fine(message);

  void info(String message) => _logger.info(message);

  void warning(String message, [Object? error, StackTrace? stackTrace]) =>
      _logger.warning(message, error, stackTrace);

  void severe(String message, [Object? error, StackTrace? stackTrace]) =>
      _logger.severe(message, error, stackTrace);
}
