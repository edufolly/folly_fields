import 'package:flutter_test/flutter_test.dart';
import 'package:folly_fields/fields/integer_field.dart';
import 'package:folly_fields/util/folly_messages.dart';
import 'package:material_ui/material_ui.dart';

import 'field_test_app.dart';

void main() {
  for (final String text in <String>[
    '-',
    '99999999999999999999999',
    // Numbers a double holds exactly, so the web alone would accept them.
    '9223372036854775808',
    '10000000000000000000000',
  ]) {
    testWidgets('IntegerField rejects "$text" even when not required', (
      WidgetTester tester,
    ) async {
      final GlobalKey<FormState> formKey = GlobalKey<FormState>();
      int? received = -1;

      await tester.pumpWidget(
        FieldTestApp(
          child: Form(
            key: formKey,
            child: IntegerField(
              label: 'Número',
              required: false,
              validator: (int? value) {
                received = value;
                return null;
              },
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), text);

      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();

      expect(find.text(FollyMessages.ptBR.integerInvalid), findsOneWidget);
      expect(received, -1, reason: 'the user validator is not called');
    });
  }
}
