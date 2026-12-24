import 'package:logging/logging.dart';

/// Structured logger wrapper backed by `package:logging`.
class LogHelper {
  final Logger _logger;

  /// Creates a [LogHelper] scoped to [className] under `twilio_flutter`.
  LogHelper({required String className})
      : _logger = Logger('twilio_flutter.$className');

  /// Enables hierarchical logging and sets the root `twilio_flutter` log [level].
  static void configure({
    Level level = Level.INFO,
    void Function(LogRecord record)? onRecord,
  }) {
    hierarchicalLoggingEnabled = true;
    final root = Logger('twilio_flutter')..level = level;
    if (onRecord != null) {
      root.onRecord.listen(onRecord);
    }
  }

  /// Redacts Bearer/Basic credentials and long token-like substrings from [input].
  static String redact(String input) {
    return input
        .replaceAllMapped(
          RegExp(r'(Bearer|Basic)\s+[A-Za-z0-9\-._~+/]+=*',
              caseSensitive: false),
          (m) => '${m.group(1)} [REDACTED]',
        )
        .replaceAll(
            RegExp(r'\b(AC|SK|SG\.)[A-Za-z0-9._-]{8,}\b'), '[REDACTED]');
  }

  void fine(String message, [Object? error, StackTrace? stackTrace]) =>
      _logger.fine(message, error, stackTrace);

  void info(String message) => _logger.info(message);

  void warning(String message, [Object? error, StackTrace? stackTrace]) =>
      _logger.warning(message, error, stackTrace);

  void severe(String message, [Object? error, StackTrace? stackTrace]) =>
      _logger.severe(message, error, stackTrace);
}
