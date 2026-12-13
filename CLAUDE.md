# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

`folly_fields` is a Flutter package (published on pub.dev) of form fields, validators, formatters and responsive layout helpers, aimed at Brazilian apps (CPF, CNPJ, CEP, CNAE, NCM, license plates, phones, credit cards). User-facing strings are Brazilian Portuguese. `example/` is a demo app that depends on the package by path and is deployed to GitHub Pages.

Requires Flutter >= 3.50 and Dart >= 3.14.

## Commands

```bash
flutter pub get                       # root; also resolves example/
dart analyze --fatal-infos            # what CI runs; also covers example/ and dev/
flutter test                          # whole suite (~22k cases, mostly generated combinations)
flutter test test/validators/cpf_validator_test.dart        # one file
flutter test --plain-name "opens the date picker"           # by test name
flutter test --coverage               # coverage.sh does this + genhtml, but assumes fvm and a Chrome path
flutter pub publish --dry-run         # CI runs this on every non-main branch
```

Example app (from `example/`):

```bash
flutter run -d web-server --web-hostname 127.0.0.1 --web-port 8780   # dev server with hot reload
flutter build web --base-href /folly_fields/                          # what the Pages deploy builds
```

Generators in `dev/` (run from the repo root):
- `dart run dev/ao_gen.dart` downloads the official lint list and writes `ao.yaml` to compare against `analysis_options.yaml` (reports incompatible active rules).
- `dart run dev/fa_gen.dart` regenerates `example/lib/utils/icon_helper.dart` from `font_awesome_flutter`.

## Release and CI

- Work happens on `dev`; never push to `main` without the user asking. `test.yaml` runs on every push and pull request: format, analyze, tests on the VM and on Chrome, publish dry run and the web build. Pull requests to `main` also build the example for Android, Linux, Windows, iOS and macOS. The required checks on `main` are the jobs named `Test CI`, `Chrome Tests` and `Web Build`: keep those names. Release tags `v*` are protected by a ruleset (no move or delete, admins bypass).
- A push to `main` whose `pubspec.yaml` version is not on pub.dev yet runs `main.yml`: tests and builds, creates the `v<version>` tag, then dispatches `publish.yml` on that tag, which publishes to pub.dev through OIDC (no stored token; the `pub.dev` environment only accepts `v*` tags), and finally creates the GitHub release and deploys the example to GitHub Pages. Without a new version every job is skipped. Failed jobs can be re-run: the tag and the publication are skipped when they already exist.
- A release means bumping `version` in both `pubspec.yaml` and `example/pubspec.yaml` and adding a `## [x.y.z] - YYYY-MM-DD` entry at the top of `CHANGELOG.md`.

## Material comes from `material_ui`, not the SDK

Since Flutter 3.47, `package:flutter/material.dart` is deprecated; Material lives in the separate `material_ui` package, which is a copy of the classes, not a re-export. Always import `package:material_ui/material_ui.dart` (it re-exports `widgets.dart`). Apps use `localizationsDelegates: GlobalMaterialLocalizations.delegates` from `material_ui`, which already includes Widgets and Cupertino.

A dependency that still imports `flutter/material.dart` will not see the app's `Theme`, `Material` or `MaterialLocalizations` (it fails with "No Material widget found"). Prefer dependencies that depend on `material_ui` (this is why `ColorField` uses `flex_color_picker`).

## Lints

`analysis_options.yaml` enables almost every lint rule plus `strict-casts`, `strict-inference` and `strict-raw-types`. CI fails on infos. The ones that shape everyday code:
- explicit types everywhere (`always_specify_types`, typed closure parameters, `<String>[]` literals), `void Function(...)` rather than bare `Function`
- `always_use_package_imports`, single quotes, trailing commas
- `avoid_final_parameters`; in Dart 3.14 `final` on a parameter is a compile error anyway
- `prefer_initializing_formals` now expects private named parameters (`this._items`), which callers still pass as `items:`

`flutter pub get` sometimes appends a second `analyzer: exclude:` block to the analysis options; merge it into the existing `analyzer:` key.

## Architecture

**Validators** (`lib/validators/`): one type, `AbstractValidator<T>`, with `format` (value → text), `strip` (text without mask), `parse` (text → value, null when empty or invalid), `valid` (the error message from `FollyMessages`, or null) and `isValid` (derived), plus `keyboard` and `inputFormatters`. Text validators (CPF, CEP...) extend `AbstractStringValidator` and only implement `isValid` and `invalidMessage`. Masks use `MaskTextInputFormatter` (`lib/util/`), which re-syncs from `oldValue` on every edit, so a new instance or text set from code is safe; `ChangeMask` picks between two masks by how many chars fit.

**Controllers** (`lib/controllers/`): `ValidatorEditingController<T>` is a `TextEditingController` that holds a validator; its `data` getter/setter converts between the text and the typed value. Typed fields have their own subclass (date, time, decimal, color...).

**Fields** (`lib/fields/`) share these rules (the "Comportamento padrão" decisions):
- `required` exists in every field and defaults to `true`; "required" means "has a value" (a `BoolField` always does). It is checked before the user's `validator`.
- A user `validator` **replaces** the field's built-in rule (CPF digits, e-mail format...), but never the conversion of typed fields: date/time/color/decimal text must parse first, and the validator receives a valid value or null. To add a rule on top of the built-in one, call the validator inside, e.g. `CpfValidator().valid(value)`.
- `onChanged` and `onSaved` receive the typed value (text fields: the text without mask), and empty becomes null. Disabled fields neither validate nor save.
- Every field builds its `InputDecoration` with `follyInputDecoration` (`lib/fields/folly_input_decoration.dart`).
- Picker fields keep the value on cancel (`clearOnCancel` defaults to false) and show a clear "×" when `clearable` (defaults to `!required`).
- Stateful fields handle a swapped controller/focusNode in `didUpdateWidget` through `swapNotifier` (`lib/responsive/responsive_form_field.dart`).

They come in three families:
1. `ValidatorField` (extends `StringField`): text fields driven by an `AbstractValidator<String>`. `CpfField`, `CepField`, `PhoneField` etc. are thin subclasses that only pass a validator, a default `validatorMessage` and a `maxLength`.
2. `BaseStatefulField<T, C extends ValidatorEditingController<T?>>`: typed text fields with a suffix button. Subclasses implement `createController` and `selectData` (which opens a picker: `DateField`, `TimeField`, `DateTimeField`, `ColorField`...).
3. `ResponsiveFormField<T>` (a `FormField`): non-text fields such as `BoolField`, `DropdownField`, `ChoiceChipField`, `IconDataField` and `ListField`.

Every field constructor forwards a long list of `super.` parameters; when adding one to a base class, add it to each subclass too. `lib/folly_fields.dart` is the barrel with the whole public API (`fields/all_fields.dart` exports the fields); a new public file must be exported there, and `test/folly_fields_test.dart` checks the barrel has no name clashes. Code inside the package imports files directly. Internal helpers live in `lib/src/` and are not exported: `scope_extension.dart` (`let`, `also`, `takeIf`, `isNull`...) and `field_helpers.dart` (`requiredValidator`, `swapNotifier`, `clampDate`). Null/empty checks are extension getters (`isNullOrEmpty`, `isNotNullOrEmpty`, `isNullOrBlank`) on `String?`, `Iterable?` and `Map?`, not top-level functions.

**Responsive layout** (`lib/responsive/`): fields and helpers mix in `Responsive`, which exposes `sizeExtraSmall` ... `sizeExtraLarge` (columns out of 12, each falling back to the next size) and `minHeight`. `ResponsiveGrid` / `ResponsiveBuilder` lay children out by the current breakpoint. New widgets meant for a grid extend `ResponsiveStateless` / `ResponsiveStateful` or `ResponsiveFormField` and forward the size parameters.

**Messages** (`lib/util/folly_messages.dart`, `lib/util/folly_format.dart`): every user-facing string is a field of `FollyMessages`, with `ptBR` (default) and `en` instances. Messages are sprintf templates with positional arguments (`%1$s`) and are filled by `follyFormat`, which returns the template untouched when there are no arguments. Widgets read `FollyMessages.of(context)`; code without a context (validators, `FollyValidators`, `FollyUtils`, field validator closures) reads `FollyMessages.current`, which `FollyMessages.delegate` updates whenever it loads a locale. Message parameters on constructors and static helpers (`validatorMessage`, `msg`, `title`...) are nullable overrides; The default message of a text validator comes from its `invalidMessage`. `FollyMessages.delegate` also sets `Intl.defaultLocale`, so dates follow the app's language. To add a message, add the field, both translations, `copyWith` and `toMap` entries; `test/util/folly_messages_test.dart` checks that every template formats in both languages with the same arguments.

## Example app conventions

Each demo in `example/lib/main.dart` is wrapped in a `CodeLink` with a tag, and the demo code sits between `// [Tag]` and `// [/Tag]` comments. `CodeLink` shows that snippet by fetching `example/lib/main.dart` from the `main` branch on GitHub, so keep the markers intact. Local edits appear in the "show code" dialog only after they reach `main`.

## Tests

`test/` mirrors `lib/` and is mostly validators, utilities and extensions. Many tests generate input combinations with `test/cartesian_product_helper.dart`, which is why the case count is so high. Widget tests live in `test/fields/` and pump fields inside `FieldTestApp` (`test/fields/field_test_app.dart`), a `material_ui` `MaterialApp` with the `FollyMessages` delegate and pt-BR (or a given) locale. `test/fields/behavior_test.dart` runs each shared field rule against all 32 fields: a new field must be added there.
