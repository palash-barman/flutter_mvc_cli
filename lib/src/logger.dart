import 'dart:io';

/// Simple logger that prints colour-coded messages to stdout/stderr.
///
/// Uses ANSI escape codes. On Windows the codes are supported on Windows 10+
/// (version 1511) and later via the Virtual Terminal Processing mode which
/// Dart enables automatically when writing to a terminal.
abstract class Logger {
  // ANSI colour codes
  static const _reset = '\x1B[0m';
  static const _green = '\x1B[32m';
  static const _yellow = '\x1B[33m';
  static const _red = '\x1B[31m';
  static const _cyan = '\x1B[36m';
  static const _bold = '\x1B[1m';

  /// Print a neutral informational message.
  static void info(String message) {
    stdout.writeln(message);
  }

  /// Print a success message (green ✓).
  static void success(String message) {
    stdout.writeln('$_green$_bold✓$_reset $_green$message$_reset');
  }

  /// Print a step / progress message (cyan →).
  static void step(String message) {
    stdout.writeln('$_cyan→$_reset $message');
  }

  /// Print a warning message (yellow ⚠).
  static void warning(String message) {
    stdout.writeln('$_yellow⚠$_reset $_yellow$message$_reset');
  }

  /// Print an error message (red ✗) to stderr.
  static void error(String message) {
    stderr.writeln('$_red${_bold}✗$_reset $_red$message$_reset');
  }

  /// Print a section header for better visual grouping.
  static void header(String message) {
    stdout.writeln('\n$_bold$message$_reset');
    stdout.writeln('─' * message.length);
  }
}
