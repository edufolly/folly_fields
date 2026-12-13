import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folly_fields/fields/color_field.dart';
import 'package:material_ui/material_ui.dart';

import 'field_test_app.dart';

void main() {
  testWidgets('ColorField opens the picker and keeps the chosen color', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      FieldTestApp(
        child: ColorField(label: 'Color', initialValue: Colors.red),
      ),
    );

    expect(find.text('Color'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.palette));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.byType(ColorPicker), findsOneWidget);
    expect(find.text('Primárias'), findsOneWidget);
    expect(find.text('Livre'), findsOneWidget);

    await tester.tap(find.text('Livre'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(ColorWheelPicker), findsOneWidget);

    await tester.tap(find.text('Primárias'));
    await tester.pumpAndSettle();

    // Blue is one of the Material primary colors.
    await tester.tap(
      find.byWidgetPredicate(
        (Widget widget) =>
            widget is ColorIndicator &&
            widget.color.toARGB32() == Colors.blue.toARGB32(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('FF2196F3'), findsOneWidget);
  });
}
