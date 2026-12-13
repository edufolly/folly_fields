# FollyFields

[![Version](https://img.shields.io/pub/v/folly_fields?color=orange)](https://pub.dev/packages/folly_fields)
[![Build](https://img.shields.io/github/actions/workflow/status/edufolly/folly_fields/main.yml?branch=main)](https://github.com/edufolly/folly_fields/releases/latest)
[![Coverage Report](https://img.shields.io/badge/coverage-report-C08EA1)](https://edufolly.github.io/folly_fields/coverage/html/)
[![Licence](https://img.shields.io/github/license/edufolly/folly_fields?color=blue)](https://github.com/edufolly/folly_fields/blob/main/LICENSE)
[![Discord](https://img.shields.io/badge/Discord-7289da?logo=discord&logoColor=FFFFFF)](https://discord.gg/q67sGqkpvH)
[![Build With Love](https://img.shields.io/badge/%20built%20with-%20%E2%9D%A4-ff69b4.svg)](https://github.com/edufolly/folly_fields/stargazers)

Form fields, validators, formatters and responsive layout helpers for Flutter,
with first-class support for Brazilian data such as CPF, CNPJ, CEP, CNAE, NCM,
license plates and phone numbers. Maybe a humble boilerplate.

**[Live demo](https://edufolly.github.io/folly_fields/)** ·
**[Example code](https://github.com/edufolly/folly_fields/tree/main/example/lib)** ·
**[API reference](https://pub.dev/documentation/folly_fields/latest/)** ·
**[Changelog](https://github.com/edufolly/folly_fields/blob/main/CHANGELOG.md)**

## Contents

- [Features](#features)
- [Installation](#installation)
- [Getting started](#getting-started)
- [Usage](#usage)
- [What's inside](#whats-inside)
- [Community and support](#community-and-support)
- [Contributing](#contributing)
- [License](#license)

## Features

- **Ready-made fields** for text, numbers, dates, times, colors, icons, lists,
  dropdowns, chips and more, all built on Flutter's `Form`.
- **Brazilian documents** out of the box: masks, validation and formatting for
  CPF, CNPJ, CEP, CEST, CNAE, NCM, license plates, landline and mobile phones.
- **Validators you can use on their own**, outside of any widget.
- **Responsive 12-column grid** that lays fields out by breakpoint.
- **Translatable messages** in Brazilian Portuguese (default) and English,
  easy to override.
- Built on [`material_ui`](https://pub.dev/packages/material_ui), the Material
  library for Flutter 3.50+.

## Installation

Requires **Flutter 3.50+** and **Dart 3.14+**.

Add `folly_fields` and `material_ui` to your `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter

  # https://pub.dev/packages/material_ui
  material_ui: x.y.z

  # https://pub.dev/packages/folly_fields
  folly_fields: x.y.z
```

Check the [latest release on pub.dev](https://pub.dev/packages/folly_fields).

<details>
<summary>Using a development build from GitHub</summary>

```yaml
dependencies:
  folly_fields:
    git:
      url: https://github.com/edufolly/folly_fields.git
      ref: vX.Y.Z # a release tag or a branch name
```

Pin `ref` to a [release tag](https://github.com/edufolly/folly_fields/releases)
to avoid breaking changes.

</details>

## Getting started

Since Flutter 3.47, Material lives in the
[`material_ui`](https://pub.dev/packages/material_ui) package. Import it
instead of `package:flutter/material.dart`, and register the FollyFields
messages in your `MaterialApp`:

```dart
import 'package:folly_fields/folly_fields.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Folly Fields Example',
      theme: ThemeData(colorSchemeSeed: Colors.deepOrange),
      home: const MyHomePage(),
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        // Picks the FollyFields messages by locale (pt and en).
        FollyMessages.delegate,
        // From material_ui; already includes Widgets and Cupertino.
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: const <Locale>[Locale('pt', 'BR'), Locale('en')],
    );
  }
}
```

## Usage

### Fields in a form

Every field works inside a `Form`, with `validator` and `onSaved` as usual.
`package:folly_fields/folly_fields.dart` exports the whole public API. You can
also import a single file, such as `package:folly_fields/fields/cpf_field.dart`.

```dart
import 'package:folly_fields/folly_fields.dart';

Form(
  key: _formKey,
  child: Column(
    children: <Widget>[
      StringField(
        label: 'Name',
        initialValue: model.name,
        onSaved: (String? value) => model.name = value,
      ),
      CpfField(
        label: 'CPF',
        initialValue: model.cpf,
        onSaved: (String? value) => model.cpf = value,
      ),
      DateField(
        label: 'Birth date',
        required: false,
        initialValue: model.birthDate,
        onSaved: (DateTime? value) => model.birthDate = value,
      ),
    ],
  ),
);
```

### Responsive layout

`ResponsiveGrid` places its children on a 12-column grid. Each field takes
`sizeExtraSmall`, `sizeSmall`, `sizeMedium`, `sizeLarge` and `sizeExtraLarge`
(columns out of 12). Smaller sizes fall back upward and larger ones fall back
downward, both ending at `sizeMedium`, which defaults to 12 (full width).

```dart
import 'package:folly_fields/folly_fields.dart';

ResponsiveGrid(
  children: <Responsive>[
    StringField(label: 'Name', sizeMedium: 12),
    CpfField(label: 'CPF', sizeSmall: 12, sizeMedium: 6),
    PhoneField(label: 'Phone', sizeSmall: 12, sizeMedium: 6),
  ],
);
```

### Validators on their own

The validators behind the fields can be used anywhere:

```dart
import 'package:folly_fields/folly_fields.dart';

final CpfValidator cpf = CpfValidator();

cpf.isValid('765.252.378-82'); // true
cpf.isValid('111.111.111-11'); // false
cpf.format('76525237882');     // '765.252.378-82'
```

`FollyValidators` has ready-made `validator` callbacks, such as
`FollyValidators.stringNotEmpty` and `FollyValidators.decimalGTZero`.

### Messages and translations

Every user-facing message is a field of `FollyMessages`, available in
Brazilian Portuguese (`FollyMessages.ptBR`, the default) and English
(`FollyMessages.en`). Use `copyWith` to change some of them, or add a language,
and pass your own delegate:

```dart
localizationsDelegates: <LocalizationsDelegate<dynamic>>[
  FollyMessagesDelegate(
    messages: <String, FollyMessages>{
      'pt': FollyMessages.ptBR,
      'en': FollyMessages.en.copyWith(cpfRequired: 'Please enter a valid CPF.'),
    },
  ),
  ...GlobalMaterialLocalizations.delegates,
],
```

A single field can also override its message with `validatorMessage`.

## What's inside

| Area | Highlights |
| --- | --- |
| **Text fields** | `StringField`, `UppercaseField`, `MultilineField`, `EmailField`, `PasswordField`, `PasswordVisibleField`, `IntegerField`, `DecimalField` |
| **Brazilian data** | `CpfField`, `CnpjField`, `CpfCnpjField`, `CepField`, `CestField`, `CnaeField`, `NcmField`, `LicencePlateField`, `PhoneField`, `MobilePhoneField` |
| **Payments** | `CreditCardNumberField`, `CreditCardExpirationField`, `CreditCardCodeField` |
| **Pickers** | `DateField`, `TimeField`, `DateTimeField`, `ColorField`, `IconDataField` |
| **Choices** | `BoolField`, `DropdownField`, `ChoiceChipField`, `ListField` |
| **Network** | `Ipv4Field`, `MacAddressField` |
| **Validators** | Standalone validators in `lib/validators/`, plus `FollyValidators` |
| **Responsive** | `ResponsiveGrid`, `ResponsiveBuilder`, `ResponsiveFieldGroup`, `ResponsiveDecorator` and responsive `Future`, `Stream` and `ValueListenable` builders |
| **Widgets** | `CircularWaiting`, `FollyDialogs`, `WaitingMessage`, `ErrorMessage` |
| **Utilities** | `Decimal`, `MaskTextInputFormatter`, `FollyUtils` and extensions for `String`, `DateTime`, `num`, `List`, `Map` and enums |

See them all running in the [live demo](https://edufolly.github.io/folly_fields/).

## Community and support

Questions, ideas or feedback? Join the
[official Discord server](https://discord.gg/q67sGqkpvH) or
[open an issue](https://github.com/edufolly/folly_fields/issues).

If this package saves you time, consider buying me a coffee:

[![BuyMeACoffee](https://www.buymeacoffee.com/assets/img/guidelines/download-assets-sm-2.svg)](https://www.buymeacoffee.com/edufolly)

## Contributing

Pull requests are welcome. Work happens on the `dev` branch. Before opening a
PR, make sure these pass:

```bash
flutter pub get
dart analyze --fatal-infos
flutter test
```

## License

Released under the [MIT License](https://github.com/edufolly/folly_fields/blob/main/LICENSE).
