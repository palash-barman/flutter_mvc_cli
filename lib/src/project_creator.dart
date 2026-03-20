import 'dart:io';
import 'package:path/path.dart' as p;

import 'logger.dart';
import 'git_helper.dart';
import 'package_renamer.dart';
import 'template_registry.dart';

/// Orchestrates the end-to-end creation of a new Flutter MVC project.
class ProjectCreator {
  /// The desired name for the new project (e.g. `my_app`).
  final String projectName;

  /// Optional Git URL for the template. Falls back to [TemplateRegistry.defaultUrl].
  final String? templateUrl;

  /// The bundle/package identifier derived from the project name.
  /// Format: `com.example.<projectName>`
  String get packageId => 'com.example.$projectName';

  ProjectCreator({
    required this.projectName,
    this.templateUrl,
  });

  /// Runs all creation steps in sequence.
  Future<void> create() async {
    Logger.header('flutter_mvc — Creating project "$projectName"');

    final targetDir = Directory(p.join(Directory.current.path, projectName));

    // ── Step 1: Guard – target folder must not already exist ─────────────────
    _ensureTargetDoesNotExist(targetDir);

    // ── Step 2: Determine template URL ───────────────────────────────────────
    final repoUrl = templateUrl ?? TemplateRegistry.defaultUrl;
    Logger.info('Template : $repoUrl');
    Logger.info('Package  : $packageId\n');

    // ── Step 3: Clone into a temporary directory ──────────────────────────────
    final tempDir = await _cloneTemplate(repoUrl);

    // ── Step 4: Move / rename temp folder → project folder ───────────────────
    await _renameToProject(tempDir, targetDir);

    // ── Step 5: Remove the original .git history ─────────────────────────────
    await _removeGitHistory(targetDir);

    // ── Step 6: Update package identifiers across the project ─────────────────
    await _updatePackageName(targetDir);

    // ── Done ──────────────────────────────────────────────────────────────────
    _printSummary(targetDir);
  }

  // ── Private Helpers ────────────────────────────────────────────────────────

  /// Aborts if [targetDir] already exists to prevent accidental overwrites.
  void _ensureTargetDoesNotExist(Directory targetDir) {
    if (targetDir.existsSync()) {
      Logger.error(
        'Directory "${targetDir.path}" already exists. '
        'Please choose a different project name or remove the existing folder.',
      );
      exit(1);
    }
  }

  /// Clones [repoUrl] into a uniquely-named temp folder and returns its path.
  Future<Directory> _cloneTemplate(String repoUrl) async {
    Logger.step('Cloning template from $repoUrl …');

    // Place the temp folder in the system temp directory so partial clones
    // do not pollute the working directory on failure.
    final tempPath = p.join(
      Directory.systemTemp.path,
      'flutter_mvc_${DateTime.now().millisecondsSinceEpoch}',
    );
    final tempDir = Directory(tempPath);

    try {
      await GitHelper.clone(repoUrl, tempPath);
    } catch (e) {
      // Clean up temp folder on failure.
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
      Logger.error('Failed to clone repository: $e');
      exit(1);
    }

    Logger.success('Template cloned successfully.');
    return tempDir;
  }

  /// Moves [tempDir] to [targetDir] (rename across file-system boundaries).
  Future<void> _renameToProject(
      Directory tempDir, Directory targetDir) async {
    Logger.step('Renaming project folder to "${targetDir.path}" …');

    try {
      // Directory.rename works on the same volume.
      // For cross-volume moves we fall back to copy + delete.
      await _moveDirectory(tempDir, targetDir);
    } catch (e) {
      Logger.error('Failed to move project folder: $e');
      // Best-effort cleanup.
      if (tempDir.existsSync()) await tempDir.delete(recursive: true);
      if (targetDir.existsSync()) await targetDir.delete(recursive: true);
      exit(1);
    }

    Logger.success('Project folder created at "${targetDir.path}".');
  }

  /// Deletes the `.git` directory inside [projectDir] to remove history.
  Future<void> _removeGitHistory(Directory projectDir) async {
    Logger.step('Removing original .git history …');

    final gitDir = Directory(p.join(projectDir.path, '.git'));
    if (gitDir.existsSync()) {
      try {
        await gitDir.delete(recursive: true);
        Logger.success('.git directory removed. Fresh history ready.');
      } catch (e) {
        // Non-fatal — user can remove it manually.
        Logger.warning('Could not remove .git directory: $e');
      }
    } else {
      Logger.warning('.git directory not found — skipping removal.');
    }
  }

  /// Delegates package renaming to [PackageRenamer].
  Future<void> _updatePackageName(Directory projectDir) async {
    Logger.step('Updating package name to "$packageId" …');

    final renamer = PackageRenamer(
      projectDir: projectDir,
      projectName: projectName,
      packageId: packageId,
    );

    await renamer.rename();
  }

  /// Prints a final summary to the user.
  void _printSummary(Directory targetDir) {
    Logger.header('Project created successfully!');
    Logger.info('''
  Project : $projectName
  Path    : ${targetDir.path}
  Package : $packageId

Next steps:
  cd $projectName
  flutter pub get
  flutter run
''');
  }

  // ── Cross-Platform Directory Move ─────────────────────────────────────────

  /// Moves [source] to [destination].
  ///
  /// Tries a fast `rename` first; falls back to recursive copy+delete when
  /// source and destination are on different file-system volumes.
  Future<void> _moveDirectory(
      Directory source, Directory destination) async {
    try {
      await source.rename(destination.path);
    } on FileSystemException {
      // Cross-volume move: copy then delete.
      await _copyDirectory(source, destination);
      await source.delete(recursive: true);
    }
  }

  /// Recursively copies [source] into [destination].
  Future<void> _copyDirectory(
      Directory source, Directory destination) async {
    await destination.create(recursive: true);

    await for (final entity in source.list(recursive: false)) {
      final relativePath = p.relative(entity.path, from: source.path);
      final destPath = p.join(destination.path, relativePath);

      if (entity is Directory) {
        await _copyDirectory(entity, Directory(destPath));
      } else if (entity is File) {
        await entity.copy(destPath);
      }
    }
  }
}
