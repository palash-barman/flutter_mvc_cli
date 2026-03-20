import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:flutter_mvc/src/package_renamer.dart';
import 'package:flutter_mvc/src/template_registry.dart';

void main() {
  // ── TemplateRegistry ────────────────────────────────────────────────────────
  group('TemplateRegistry', () {
    test('resolve returns the registered URL for a known alias', () {
      final url = TemplateRegistry.resolve('default');
      expect(url, isNotEmpty);
      expect(url, startsWith('https://'));
    });

    test('resolve returns the input unchanged for an unknown value', () {
      const customUrl = 'https://github.com/custom/repo.git';
      expect(TemplateRegistry.resolve(customUrl), equals(customUrl));
    });

    test('availableNames is not empty', () {
      expect(TemplateRegistry.availableNames, isNotEmpty);
    });
  });

  // ── PackageRenamer ──────────────────────────────────────────────────────────
  group('PackageRenamer', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('flutter_mvc_test_');
    });

    tearDown(() {
      if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
    });

    /// Helper: write a file relative to [tempDir].
    void writeFile(String relPath, String content) {
      final file = File(p.join(tempDir.path, relPath));
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(content);
    }

    /// Helper: read a file relative to [tempDir].
    String readFile(String relPath) =>
        File(p.join(tempDir.path, relPath)).readAsStringSync();

    test('renames pubspec.yaml name field', () async {
      writeFile('pubspec.yaml', 'name: old_name\nversion: 1.0.0\n');

      final renamer = PackageRenamer(
        projectDir: tempDir,
        projectName: 'new_app',
        packageId: 'com.example.new_app',
      );
      await renamer.rename();

      expect(readFile('pubspec.yaml'), contains('name: new_app'));
    });

    test('renames applicationId in build.gradle', () async {
      writeFile(
        p.join('android', 'app', 'build.gradle'),
        '''
android {
    defaultConfig {
        applicationId = "com.old.package"
        minSdkVersion 21
    }
}
''',
      );

      final renamer = PackageRenamer(
        projectDir: tempDir,
        projectName: 'new_app',
        packageId: 'com.example.new_app',
      );
      await renamer.rename();

      expect(
        readFile(p.join('android', 'app', 'build.gradle')),
        contains('com.example.new_app'),
      );
    });

    test('renames package attribute in AndroidManifest.xml', () async {
      writeFile(
        p.join('android', 'app', 'src', 'main', 'AndroidManifest.xml'),
        '<manifest xmlns:android="http://schemas.android.com/apk/res/android" package="com.old.package">',
      );

      final renamer = PackageRenamer(
        projectDir: tempDir,
        projectName: 'new_app',
        packageId: 'com.example.new_app',
      );
      await renamer.rename();

      expect(
        readFile(
            p.join('android', 'app', 'src', 'main', 'AndroidManifest.xml')),
        contains('package="com.example.new_app"'),
      );
    });

    test('renames PRODUCT_BUNDLE_IDENTIFIER in project.pbxproj', () async {
      writeFile(
        p.join('ios', 'Runner.xcodeproj', 'project.pbxproj'),
        'PRODUCT_BUNDLE_IDENTIFIER = com.old.bundle;',
      );

      final renamer = PackageRenamer(
        projectDir: tempDir,
        projectName: 'new_app',
        packageId: 'com.example.new_app',
      );
      await renamer.rename();

      expect(
        readFile(p.join('ios', 'Runner.xcodeproj', 'project.pbxproj')),
        contains('PRODUCT_BUNDLE_IDENTIFIER = com.example.new_app;'),
      );
    });

    test('does not throw when optional files are missing', () async {
      // Only pubspec exists — all platform files are absent.
      writeFile('pubspec.yaml', 'name: old_name\nversion: 1.0.0\n');

      final renamer = PackageRenamer(
        projectDir: tempDir,
        projectName: 'new_app',
        packageId: 'com.example.new_app',
      );

      // Should complete without throwing.
      expect(() async => renamer.rename(), returnsNormally);
    });
  });
}
