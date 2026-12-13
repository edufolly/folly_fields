import 'package:flutter_test/flutter_test.dart';
import 'package:folly_fields/fields/cpf_field.dart';
import 'package:folly_fields/util/folly_format.dart';
import 'package:folly_fields/util/folly_messages.dart';
import 'package:folly_fields/util/folly_validators.dart';
import 'package:folly_fields/widgets/error_message.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../fields/field_test_app.dart';

/// Placeholders of a sprintf template, `%%` excluded.
final RegExp _placeholder = RegExp(
  r'%(?:(\d+)\$)?[\+\-\#0 ]*(?:\d+|\*)?(?:\.(?:\d+|\*))?([a-z])',
);

/// How many arguments a template needs.
int _argumentCount(String template) {
  int count = 0;
  int sequential = 0;
  for (final RegExpMatch match in _placeholder.allMatches(
    template.replaceAll('%%', ''),
  )) {
    final int? position = int.tryParse(match.group(1) ?? '');
    sequential++;
    final int needed = position ?? sequential;
    if (needed > count) count = needed;
  }
  return count;
}

void main() {
  tearDown(() {
    FollyMessages.current = FollyMessages.ptBR;
    Intl.defaultLocale = null;
  });

  group('follyFormat', () {
    test('returns a template without arguments untouched', () {
      expect(
        follyFormat('Desconto de 10% aplicado'),
        'Desconto de 10% aplicado',
      );
    });

    test('fills positional arguments in any order', () {
      expect(
        follyFormat(r'%1$s deve ter entre %2$d e %3$d caracteres.', <Object?>[
          'Senha',
          8,
          64,
        ]),
        'Senha deve ter entre 8 e 64 caracteres.',
      );
      expect(
        follyFormat(r'Between %2$d and %3$d characters for %1$s.', <Object?>[
          'Password',
          8,
          64,
        ]),
        'Between 8 and 64 characters for Password.',
      );
    });

    test('turns null arguments into empty text', () {
      expect(follyFormat('Valor: %s.', <Object?>[null]), 'Valor: .');
    });

    test('asserts when the template does not match the arguments', () {
      expect(
        () => follyFormat('Desconto de 10% aplicado', <Object?>['x']),
        throwsAssertionError,
      );
    });
  });

  group('FollyMessages', () {
    final Map<String, String> ptBR = FollyMessages.ptBR.toMap();
    final Map<String, String> en = FollyMessages.en.toMap();

    test('both languages have every message', () {
      expect(en.keys, ptBR.keys);
      for (final MapEntry<String, String> entry in <MapEntry<String, String>>[
        ...ptBR.entries,
        ...en.entries,
      ]) {
        expect(entry.value.trim(), isNotEmpty, reason: entry.key);
      }
    });

    for (final String key in FollyMessages.ptBR.toMap().keys) {
      test('$key formats in both languages with the same arguments', () {
        final int count = _argumentCount(ptBR[key]!);

        expect(_argumentCount(en[key]!), count, reason: en[key]);

        final List<Object?> args = List<Object?>.generate(
          count,
          (int index) => 'arg$index',
        );

        for (final String template in <String>[ptBR[key]!, en[key]!]) {
          final String text = follyFormat(template, args);
          for (final Object? arg in args) {
            expect(text, contains(arg.toString()), reason: template);
          }
        }
      });
    }

    test('copyWith changes only the given messages', () {
      final FollyMessages custom = FollyMessages.ptBR.copyWith(
        cpfRequired: 'CPF?',
      );

      expect(custom.cpfRequired, 'CPF?');
      expect(custom.cnpjRequired, FollyMessages.ptBR.cnpjRequired);
      expect(custom == FollyMessages.ptBR, isFalse);
      expect(FollyMessages.ptBR.copyWith() == FollyMessages.ptBR, isTrue);
    });

    test('static validators read FollyMessages.current', () {
      expect(FollyValidators.intGTZero(0), FollyMessages.ptBR.valueGtZero);

      FollyMessages.current = FollyMessages.en;

      expect(FollyValidators.intGTZero(0), FollyMessages.en.valueGtZero);
      expect(FollyValidators.intGTZero(0, msg: 'Custom'), 'Custom');
      expect(FollyValidators.notEmpty(''), FollyMessages.en.stringNotEmpty);
    });
  });

  group('FollyMessages.delegate', () {
    Future<String?> validateCpf(
      WidgetTester tester, {
      required Locale locale,
      String? validatorMessage,
    }) async {
      final GlobalKey<FormState> formKey = GlobalKey<FormState>();

      await tester.pumpWidget(
        FieldTestApp(
          locale: locale,
          child: Form(
            key: formKey,
            child: Column(
              children: <Widget>[
                CpfField(label: 'CPF', validatorMessage: validatorMessage),
                const ErrorMessage(),
              ],
            ),
          ),
        ),
      );

      formKey.currentState!.validate();
      await tester.pump();

      final InputDecorator decorator = tester.widget<InputDecorator>(
        find.byType(InputDecorator),
      );

      return decorator.decoration.errorText;
    }

    testWidgets('uses Portuguese messages by default', (
      WidgetTester tester,
    ) async {
      final String? error = await validateCpf(
        tester,
        locale: const Locale('pt', 'BR'),
      );

      expect(error, 'Informe o CPF.');
      expect(find.text('Ocorreu um erro.'), findsOneWidget);
    });

    testWidgets('switches every message to English', (
      WidgetTester tester,
    ) async {
      final String? error = await validateCpf(
        tester,
        locale: const Locale('en'),
      );

      expect(Intl.defaultLocale, 'en');
      expect(error, 'Enter the CPF.');
      expect(find.text('An error occurred.'), findsOneWidget);
      expect(FollyMessages.current, FollyMessages.en);
    });

    testWidgets('keeps a message given to the field', (
      WidgetTester tester,
    ) async {
      final String? error = await validateCpf(
        tester,
        locale: const Locale('en'),
        validatorMessage: 'CPF inválido.',
      );

      expect(error, 'CPF inválido.');
    });
  });
}
