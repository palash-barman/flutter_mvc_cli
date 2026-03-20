# flutter_mvc CLI

> A Dart CLI tool that scaffolds a new Flutter project from  
> **[@palash-barman/flutter_classic_mvc](https://github.com/palash-barman/flutter_classic_mvc)**,
> renames every platform package identifier automatically, and removes the
> original Git history — so every developer starts fresh.

---

## ✨ Features

| Feature | Details |
|---|---|
| **Clone any template** | Pass any public Git URL with `--template`, or use the built-in MVC starter. |
| **Auto package rename** | Updates `pubspec.yaml`, `build.gradle`, `AndroidManifest.xml`, `project.pbxproj`, `Info.plist` and more. |
| **Fresh git history** | Removes the template's `.git` folder automatically. |
| **Cross-platform** | Works on macOS, Linux, and Windows 10+. |
| **Extensible** | Add new templates to `TemplateRegistry` in one line. |

---

## 📦 Installation (Other Developers)

### Step 1 — Clone the CLI tool

```bash
git clone https://github.com/palash-barman/flutter_mvc_cli.git
cd flutter_mvc_cli
```

### Step 2 — Get dependencies

```bash
dart pub get
```

### Step 3 — Activate globally

```bash
dart pub global activate --source path .
```

> **macOS / Linux** — Add this to your `~/.zshrc` or `~/.bashrc` if not already there:
> ```bash
> export PATH="$HOME/.pub-cache/bin:$PATH"
> source ~/.zshrc
> ```
>
> **Windows** — Make sure `%USERPROFILE%\AppData\Local\Pub\Cache\bin` is in your `PATH`.

---

## 🚀 Usage

```bash
flutter_mvc create <project_name>
```

This will automatically:
1. Clone the `flutter_classic_mvc` template
2. Rename the folder to `<project_name>`
3. Update the package ID to `com.example.<project_name>` everywhere
4. Remove the template's `.git` history

### Examples

```bash
# Default — uses flutter_classic_mvc template
flutter_mvc create my_app

# Custom template URL
flutter_mvc create my_app --template https://github.com/example/other-template.git

# Help
flutter_mvc create --help
```

### After creation

```bash
cd my_app
flutter pub get
flutter run
```

---

## 📁 Project Structure

```
flutter_mvc/
├── bin/
│   └── flutter_mvc.dart          # CLI entry point
├── lib/
│   ├── flutter_mvc.dart          # Public library barrel
│   └── src/
│       ├── project_creator.dart  # Orchestrates all steps
│       ├── git_helper.dart       # Git clone / init wrapper
│       ├── package_renamer.dart  # Updates all package IDs
│       ├── template_registry.dart# Named template presets
│       └── logger.dart           # Coloured console output
├── test/
│   └── flutter_mvc_test.dart     # Unit tests
├── pubspec.yaml
└── analysis_options.yaml
```

---

## 🔧 What Gets Renamed

| File | What changes |
|---|---|
| `pubspec.yaml` | `name:` field |
| `android/app/build.gradle` | `applicationId`, `namespace` |
| `android/app/src/*/AndroidManifest.xml` | `package` attribute |
| `ios/Runner.xcodeproj/project.pbxproj` | `PRODUCT_BUNDLE_IDENTIFIER`, `PRODUCT_NAME` |
| `ios/Runner/Info.plist` | `CFBundleIdentifier`, `CFBundleDisplayName` |
| `macos/Runner/Info.plist` | `CFBundleIdentifier` |
| `web/index.html` | `<title>` tag |

---

## 🧩 Adding Templates

Open `lib/src/template_registry.dart` and add an entry to `_templates`:

```dart
static const Map<String, String> _templates = {
  'default': 'https://github.com/your-org/flutter-mvc-template.git',
  'bloc':    'https://github.com/example/flutter-bloc-template.git',  // ← add here
};
```

Then use it:

```bash
flutter_mvc create counter_app --template bloc
```

---

## 🧪 Running Tests

```bash
dart test
```

---

## 📋 Requirements

- **Dart SDK** ≥ 3.0.0
- **git** must be installed and on your `PATH`

---

## 🗺️ Roadmap

- [ ] `flutter_mvc list` — list available named templates
- [ ] `flutter_mvc add feature <name>` — generate a new MVC feature scaffold inside an existing project
- [ ] Interactive prompt mode (no args needed)
- [ ] Optional `git init` + first commit after creation

---

## 📄 Licence

MIT © Your Organisation
