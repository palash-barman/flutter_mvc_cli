/// Central registry of available Flutter MVC templates.
///
/// Add new entries to [_templates] to make them accessible via
/// named shortcuts (future feature) or simply update [defaultUrl]
/// to change the built-in template.
abstract class TemplateRegistry {
  // ── Default Template ───────────────────────────────────────────────────────

  /// The Git URL used when the user does NOT supply `--template`.
  ///
  /// Points to @palash-barman's Flutter Classic MVC template.
  static const String defaultUrl =
      'https://github.com/palash-barman/flutter_classic_mvc.git';

  // ── Named Templates (extensible) ──────────────────────────────────────────

  /// A map of short alias → Git URL for known template presets.
  ///
  /// Usage:
  /// ```
  /// flutter_mvc create my_app             # uses classic_mvc (default)
  /// flutter_mvc create my_app --template classic_mvc
  /// ```
  static const Map<String, String> _templates = {
    // Default: Palash Barman's Flutter Classic MVC template.
    'classic_mvc':
        'https://github.com/palash-barman/flutter_classic_mvc.git',
  };

  /// Resolves a [nameOrUrl] to a full Git URL.
  ///
  /// If [nameOrUrl] matches a key in [_templates], the registered URL is
  /// returned. Otherwise [nameOrUrl] is assumed to already be a full URL.
  static String resolve(String nameOrUrl) {
    return _templates[nameOrUrl] ?? nameOrUrl;
  }

  /// Returns every registered template name.
  static List<String> get availableNames => _templates.keys.toList();
}
