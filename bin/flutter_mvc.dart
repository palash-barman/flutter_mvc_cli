import 'dart:io';
import 'package:args/args.dart';
import 'package:flutter_mvc/src/project_creator.dart';
import 'package:flutter_mvc/src/logger.dart';

/// Entry point for the `flutter_mvc` CLI tool.
void main(List<String> arguments) async {
  // ── Argument Parser Setup ──────────────────────────────────────────────────
  final parser = ArgParser()
    ..addCommand('create')
    ..addFlag('help', abbr: 'h', negatable: false, help: 'Show usage info.');

  // Sub-command: create
  final createParser = parser.commands['create']!
    ..addOption(
      'template',
      abbr: 't',
      help: 'Git repository URL to use as the project template.',
      valueHelp: 'git_repo_url',
    )
    ..addFlag('help', abbr: 'h', negatable: false, help: 'Show create usage.');

  ArgResults results;
  try {
    results = parser.parse(arguments);
  } on FormatException catch (e) {
    Logger.error(e.message);
    _printUsage(parser);
    exit(1);
  }

  // ── Top-level --help ───────────────────────────────────────────────────────
  if (results['help'] as bool || results.command == null) {
    _printUsage(parser);
    exit(0);
  }

  // ── Route Commands ─────────────────────────────────────────────────────────
  final command = results.command!;

  if (command.name == 'create') {
    if (command['help'] as bool) {
      _printCreateUsage(createParser);
      exit(0);
    }

    if (command.rest.isEmpty) {
      Logger.error('Missing required argument: <project_name>');
      _printCreateUsage(createParser);
      exit(1);
    }

    final projectName = command.rest.first;
    final templateUrl = command['template'] as String?;

    // Validate project name (lowercase, underscores, no spaces)
    if (!RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(projectName)) {
      Logger.error(
        'Invalid project name "$projectName". '
        'Use lowercase letters, digits, and underscores only (must start with a letter).',
      );
      exit(1);
    }

    final creator = ProjectCreator(
      projectName: projectName,
      templateUrl: templateUrl,
    );

    await creator.create();
  } else {
    Logger.error('Unknown command: ${command.name}');
    _printUsage(parser);
    exit(1);
  }
}

// ── Help Printers ────────────────────────────────────────────────────────────

void _printUsage(ArgParser parser) {
  Logger.info('''
flutter_mvc — Flutter MVC Project Generator

Usage:
  flutter_mvc <command> [options]

Commands:
  create    Create a new Flutter MVC project.

Global Options:
${parser.usage}

Run "flutter_mvc create --help" for details on the create command.
''');
}

void _printCreateUsage(ArgParser createParser) {
  Logger.info('''
flutter_mvc create — Create a new Flutter MVC project

Usage:
  flutter_mvc create <project_name> [--template <git_repo_url>]

Arguments:
  project_name    Name of the new project folder (lowercase, underscores allowed).

Options:
${createParser.usage}

Examples:
  flutter_mvc create my_app
  flutter_mvc create my_app --template https://github.com/example/flutter-mvc-template.git
''');
}
