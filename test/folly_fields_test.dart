// The barrel must export the public API without name clashes, also when
// imported together with flutter_test and material_ui.

import 'package:flutter_test/flutter_test.dart';
import 'package:folly_fields/folly_fields.dart';
import 'package:material_ui/material_ui.dart';

import 'fields/field_test_app.dart';

void main() {
  test('exports fields, validators, controllers and helpers', () {
    expect(CpfValidator().isValid('529.982.247-25'), isTrue);
    expect(follyFormat(r'%1$s!', <Object?>['ok']), 'ok!');
    expect(Decimal(precision: 2, intValue: 5).toString(), '0.05');
    expect(<int>[].isNullOrEmpty, isTrue);
    expect(<int, int>{1: 1}.isNotNullOrEmpty, isTrue);
    expect(' '.isNullOrBlank, isTrue);
    expect(FollyMessages.ptBR.cpfRequired, 'Informe o CPF.');
    expect(CreditCardType.detectType('4111111111111111'), CreditCardType.visa);
  });

  testWidgets('builds a field from the barrel', (WidgetTester tester) async {
    await tester.pumpWidget(
      FieldTestApp(
        child: ResponsiveGrid(
          children: <Responsive>[
            CpfField(label: 'CPF'),
            ValidatorField(abstractValidator: CepValidator(), label: 'CEP'),
          ],
        ),
      ),
    );

    expect(find.text('CPF'), findsOneWidget);
    expect(find.text('CEP'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(isNull, isA<Matcher>(), reason: 'no clash with flutter_test');
  });
}
