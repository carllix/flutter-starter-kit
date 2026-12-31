<div align="center">

<img src="docs/logo.png" alt="Cat coding on a laptop" width="280">

# Flutter Starter Kit

A production-ready Flutter starter kit with feature-first architecture.

[![CI](https://github.com/carllix/flutter-starter-kit/actions/workflows/ci.yml/badge.svg)](https://github.com/carllix/flutter-starter-kit/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

</div>

Starting a Flutter app usually means repeating the same setup: flavors, networking, error handling, themes, translations, and CI. It takes time, and every project ends up slightly different. This starter kit has that setup ready. Clone it, rename it, and start building your first feature.

## Features

- Dev, staging, and production flavors with separate app names, IDs, and config
- Dio client with timeouts, debug logging, and typed errors
- Error messages in Indonesian and English
- Light and dark themes generated from one color
- Import rules between folders, checked by a test
- GitHub Actions for generated code, formatting, analysis, and tests

## Tech stack

| Purpose | Package |
|---|---|
| State management and DI | [flutter_riverpod](https://pub.dev/packages/flutter_riverpod) |
| Navigation | [go_router](https://pub.dev/packages/go_router) |
| Networking | [dio](https://pub.dev/packages/dio) |
| Models and JSON | [freezed](https://pub.dev/packages/freezed), [json_serializable](https://pub.dev/packages/json_serializable) |
| Localization | [intl](https://pub.dev/packages/intl), gen-l10n |
| Flavors | [flutter_flavorizr](https://pub.dev/packages/flutter_flavorizr) |
| Linting | [very_good_analysis](https://pub.dev/packages/very_good_analysis) |
| Testing | flutter_test, [mocktail](https://pub.dev/packages/mocktail) |

## Getting started

The Flutter version is pinned in `.fvmrc`, so install [FVM](https://fvm.app) first.

```bash
git clone https://github.com/carllix/flutter-starter-kit.git
cd flutter-starter-kit
fvm install
fvm flutter pub get
fvm flutter run --flavor dev --dart-define-from-file=config/dev.json
```

In VS Code, choose `dev`, `staging`, or `production` in **Run and Debug**.

Each flavor reads its settings from the matching file in `config/`. Replace the example `BASE_URL` values with your own. These values can be extracted from the built app, so never put secrets there.

## Make it yours

Run this from the project root in Bash or Zsh, using your own values:

```bash
export NAME=my_app            # Dart package name, in snake_case
export IOS_NAME=myApp         # no underscores
export ORG=com.example.team   # reversed domain
export TITLE="My App"         # name shown on the device

git grep -lIz -E 'com\.carllix|flutter_starter_kit|flutterStarterKit|Starter Kit' \
  -- ':!README.md' | xargs -0 perl -pi -e '
  s/com\.carllix/$ENV{ORG}/g;
  s/flutter_starter_kit/$ENV{NAME}/g;
  s/flutterStarterKit/$ENV{IOS_NAME}/g;
  s/Starter Kit/$ENV{TITLE}/g;'

KOTLIN=android/app/src/main/kotlin
mkdir -p "$KOTLIN/${ORG//.//}/$NAME"
git mv "$KOTLIN/com/carllix/flutter_starter_kit/MainActivity.kt" \
  "$KOTLIN/${ORG//.//}/$NAME/"

fvm flutter pub get
fvm dart run build_runner build
fvm dart fix --apply
fvm dart format lib test
fvm flutter test
```

Then change these by hand:

- **App color**: `_seedColor` in `lib/core/theme/app_theme.dart`
- **App icons**: `android/app/src/<flavor>/res` and `ios/Runner/Assets.xcassets`
- **Android release signing**: release builds still use the debug key, set in `android/app/build.gradle.kts`
- **Backend error format**: `_message()` in `lib/core/network/dio_exception_mapper.dart` expects `{"message": "..."}`

## Project structure

```
config/              Settings for each flavor
lib/
  main.dart
  app/               Bootstrap, root widget, and router
  core/              Config, errors, networking, routes, and theme
  shared/            Widgets and extensions used by several features
  l10n/              Translations
  features/          One folder per feature
test/                Mirrors lib/
```

## Architecture

Each feature has up to three layers. Presentation and data both depend on domain, and domain depends on neither.

```mermaid
flowchart LR
  subgraph presentation
    Screen --> ViewModel
  end
  subgraph domain
    UseCase["Use case (optional)"] --> Repository["Repository contract"]
  end
  subgraph data
    Implementation["Repository implementation"] --> API
  end
  ViewModel --> UseCase
  ViewModel --> Repository
  Implementation -. implements .-> Repository
```

| Layer | Contains |
|---|---|
| `presentation/` | Screens, view models, and widgets |
| `domain/` | Models, repository contracts, and use cases, in plain Dart |
| `data/` | API clients, DTOs, and repository implementations |

Add a use case only when an action contains a business rule, combines several repositories, or is shared by several view models. Otherwise, call the repository from the view model.

`test/architecture_test.dart` enforces these import rules:

| Folder | Cannot import |
|---|---|
| `core/` | `app/`, `shared/`, `features/` |
| `shared/` | `app/`, `features/` |
| `features/` | `app/`, or another feature except its `domain/` and `<feature>_providers.dart` |
| `domain/` | Flutter, Dio, Riverpod, or the other layers of a feature |

See [Adding a feature](docs/adding-a-feature.md) for a full example, from the API call to the screen.

## Common commands

```bash
# Regenerate Riverpod, Freezed, and JSON code
fvm dart run build_runner build

# Regenerate translations after editing lib/l10n/*.arb
fvm flutter gen-l10n

# Run the same checks as CI
fvm dart format --output=none --set-exit-if-changed lib test
fvm flutter analyze
fvm flutter test

# Build a production app bundle
fvm flutter build appbundle --flavor production \
  --dart-define-from-file=config/production.json
```

Commit generated files together with the code that produced them. CI fails when they are out of date.

## License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.
