import 'dart:io';
import 'logger.dart';

/// Provides a thin wrapper around the system `git` executable.
abstract class GitHelper {
  /// Clones [repoUrl] into [destinationPath].
  ///
  /// Throws a [ProcessException] (or a plain [Exception]) on failure.
  static Future<void> clone(String repoUrl, String destinationPath) async {
    // Verify that `git` is available on PATH before attempting the clone.
    await _assertGitAvailable();

    final result = await Process.run(
      'git',
      ['clone', '--depth', '1', repoUrl, destinationPath],
      // Merge stderr so any git output is captured in one place.
      runInShell: _runInShell,
    );

    if (result.exitCode != 0) {
      final stderr = (result.stderr as String).trim();
      throw Exception(
        'git clone failed (exit ${result.exitCode}):\n$stderr',
      );
    }
  }

  /// Initialises a new git repository at [path].
  static Future<void> init(String path) async {
    await _assertGitAvailable();

    final result = await Process.run(
      'git',
      ['init'],
      workingDirectory: path,
      runInShell: _runInShell,
    );

    if (result.exitCode != 0) {
      final stderr = (result.stderr as String).trim();
      throw Exception('git init failed (exit ${result.exitCode}):\n$stderr');
    }
  }

  // ── Internal ───────────────────────────────────────────────────────────────

  /// On Windows we must use `runInShell: true` so that `git` is resolved
  /// via `PATH` through `cmd.exe`.
  static bool get _runInShell => Platform.isWindows;

  /// Checks that `git` is available; exits with an informative error if not.
  static Future<void> _assertGitAvailable() async {
    try {
      final result = await Process.run(
        'git',
        ['--version'],
        runInShell: _runInShell,
      );
      if (result.exitCode != 0) throw const ProcessException('git', ['--version']);
    } catch (_) {
      Logger.error(
        'git is not installed or not found on PATH.\n'
        '  • macOS : brew install git\n'
        '  • Ubuntu: sudo apt install git\n'
        '  • Windows: https://git-scm.com/download/win',
      );
      exit(1);
    }
  }
}
