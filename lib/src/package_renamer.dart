import 'dart:io';
import 'package:path/path.dart' as p;
import 'logger.dart';

/// Handles renaming the package / bundle identifier across all
/// platform-specific configuration files in a Flutter project.
///
/// Files updated:
///   - `pubspec.yaml`                                         (name field)
///   - `android/app/build.gradle`                             (applicationId)
///   - `android/app/src/main/AndroidManifest.xml`             (package attribute)
///   - `android/app/src/debug/AndroidManifest.xml`            (package attribute)
///   - `android/app/src/profile/AndroidManifest.xml`          (package attribute)
///   - `ios/Runner.xcodeproj/project.pbxproj`                 (PRODUCT_BUNDLE_IDENTIFIER)
///   - `ios/Runner/Info.plist`                                 (CFBundleIdentifier)
///   - `lib/main.dart` (if it imports the old package name)
///
/// The renamer is forgiving: files that are missing (e.g. a template that
/// only targets one platform) emit a warning rather than aborting.
class PackageRenamer {
  final Directory projectDir;

  /// New project name, e.g. `my_app`.
  final String projectName;

  /// New reverse-domain package identifier, e.g. `com.example.my_app`.
  final String packageId;

  PackageRenamer({
    required this.projectDir,
    required this.projectName,
    required this.packageId,
  });

  Future<void> rename() async {
    await _renamePubspec();
    await _renameAndroidGradle();
    await _renameAndroidManifests();
    await _renameIosPbxproj();
    await _renameIosPlist();
    await _renameMacosPlist();
    await _renameWebIndex();

    Logger.success('Package identifiers updated.');
  }

  // ── pubspec.yaml ───────────────────────────────────────────────────────────

  Future<void> _renamePubspec() async {
    final file = _file('pubspec.yaml');
    if (!file.existsSync()) {
      Logger.warning('pubspec.yaml not found – skipping.');
      return;
    }

    var content = await file.readAsString();

    // Replace `name: <anything>` at the start of a line.
    content =
        content.replaceFirst(RegExp(r'^name:\s*.+', multiLine: true), 'name: $projectName');

    await file.writeAsString(content);
    Logger.info('  • pubspec.yaml — name updated.');
  }

  // ── Android ───────────────────────────────────────────────────────────────

  Future<void> _renameAndroidGradle() async {
    // Supports both the legacy `build.gradle` and new `build.gradle.kts`.
    for (final name in ['build.gradle', 'build.gradle.kts']) {
      final file = _file(p.join('android', 'app', name));
      if (!file.existsSync()) continue;

      var content = await file.readAsString();

      // applicationId "com.old.package"   or   applicationId = "com.old.package"
      content = content.replaceAll(
        RegExp(r'applicationId\s*[=\s]\s*"[^"]*"'),
        'applicationId = "$packageId"',
      );

      // namespace "com.old.package"
      content = content.replaceAll(
        RegExp(r'namespace\s*[=\s]\s*"[^"]*"'),
        'namespace = "$packageId"',
      );

      await file.writeAsString(content);
      Logger.info('  • android/app/$name — applicationId updated.');
      return; // Only one gradle file should exist.
    }

    Logger.warning('android/app/build.gradle not found – skipping.');
  }

  Future<void> _renameAndroidManifests() async {
    final manifests = [
      p.join('android', 'app', 'src', 'main', 'AndroidManifest.xml'),
      p.join('android', 'app', 'src', 'debug', 'AndroidManifest.xml'),
      p.join('android', 'app', 'src', 'profile', 'AndroidManifest.xml'),
    ];

    for (final relPath in manifests) {
      final file = _file(relPath);
      if (!file.existsSync()) continue;

      var content = await file.readAsString();

      // Replace package="com.old.package" attribute.
      content = content.replaceAll(
        RegExp(r'package="[^"]*"'),
        'package="$packageId"',
      );

      await file.writeAsString(content);
      Logger.info('  • $relPath — package attribute updated.');
    }
  }

  // ── iOS ───────────────────────────────────────────────────────────────────

  Future<void> _renameIosPbxproj() async {
    final file =
        _file(p.join('ios', 'Runner.xcodeproj', 'project.pbxproj'));
    if (!file.existsSync()) {
      Logger.warning(
          'ios/Runner.xcodeproj/project.pbxproj not found – skipping.');
      return;
    }

    var content = await file.readAsString();

    // PRODUCT_BUNDLE_IDENTIFIER = com.old.package;
    content = content.replaceAll(
      RegExp(r'PRODUCT_BUNDLE_IDENTIFIER\s*=\s*[^;]+;'),
      'PRODUCT_BUNDLE_IDENTIFIER = $packageId;',
    );

    // PRODUCT_NAME might be set to the old project name.
    content = content.replaceAll(
      RegExp(r'PRODUCT_NAME\s*=\s*"[^"]*"'),
      'PRODUCT_NAME = "$projectName"',
    );

    await file.writeAsString(content);
    Logger.info(
        '  • ios/Runner.xcodeproj/project.pbxproj — bundle identifier updated.');
  }

  Future<void> _renameIosPlist() async {
    final file = _file(p.join('ios', 'Runner', 'Info.plist'));
    if (!file.existsSync()) {
      Logger.warning('ios/Runner/Info.plist not found – skipping.');
      return;
    }

    var content = await file.readAsString();

    // CFBundleIdentifier is usually a variable reference in modern projects
    // ($(PRODUCT_BUNDLE_IDENTIFIER)). We still handle the rare hardcoded case.
    content = content.replaceAll(
      RegExp(
          r'(<key>CFBundleIdentifier</key>\s*<string>)[^<]*(</string>)'),
      r'$1' + packageId + r'$2',
    );

    // CFBundleName / CFBundleDisplayName
    content = content.replaceAll(
      RegExp(
          r'(<key>CFBundleDisplayName</key>\s*<string>)[^<]*(</string>)'),
      '\$1$projectName\$2',
    );

    await file.writeAsString(content);
    Logger.info('  • ios/Runner/Info.plist — bundle identifier updated.');
  }

  // ── macOS ─────────────────────────────────────────────────────────────────

  Future<void> _renameMacosPlist() async {
    // macOS projects have a similar Info.plist structure.
    final file =
        _file(p.join('macos', 'Runner', 'Info.plist'));
    if (!file.existsSync()) return; // macOS support is optional.

    var content = await file.readAsString();

    content = content.replaceAll(
      RegExp(
          r'(<key>CFBundleIdentifier</key>\s*<string>)[^<]*(</string>)'),
      '\$1$packageId\$2',
    );

    await file.writeAsString(content);
    Logger.info('  • macos/Runner/Info.plist — bundle identifier updated.');
  }

  // ── Web ───────────────────────────────────────────────────────────────────

  Future<void> _renameWebIndex() async {
    final file = _file(p.join('web', 'index.html'));
    if (!file.existsSync()) return; // Web support is optional.

    var content = await file.readAsString();

    // Replace any occurrence of the template's app name in the <title> tag.
    content = content.replaceAll(
      RegExp(r'<title>[^<]*</title>'),
      '<title>$projectName</title>',
    );

    await file.writeAsString(content);
    Logger.info('  • web/index.html — title updated.');
  }

  // ── Utility ───────────────────────────────────────────────────────────────

  File _file(String relativePath) =>
      File(p.join(projectDir.path, relativePath));
}
