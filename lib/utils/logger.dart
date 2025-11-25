import 'dart:developer' as developer;

enum LogLevel { verbose, debug, info, warning, error, wtf }

class Logger {
  static const String _tag = 'LabLink';

  static void log(
    String message, {
    LogLevel level = LogLevel.debug,
    dynamic error,
    StackTrace? stackTrace,
  }) {
    final timestamp = DateTime.now().toIso8601String();
    final levelString = level.name.toUpperCase();
    final fullMessage = '[$timestamp] [$levelString] $_tag: $message';

    developer.log(
      fullMessage,
      level: level.index * 100,
      name: _tag,
      error: error,
      stackTrace: stackTrace,
    );
  }

  static void debug(String message) => log(message, level: LogLevel.debug);
  static void info(String message) => log(message, level: LogLevel.info);
  static void warning(String message) => log(message, level: LogLevel.warning);
  static void error(String message, [dynamic error, StackTrace? stackTrace]) {
    log(message, level: LogLevel.error, error: error, stackTrace: stackTrace);
  }
}
