import 'package:flutter_test/flutter_test.dart';
import 'package:folly_fields/fields/string_field.dart';
import 'package:folly_fields/responsive/responsive.dart';
import 'package:folly_fields/responsive/responsive_grid.dart';
import 'package:folly_fields/util/folly_messages.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpGrid(WidgetTester tester, double width) async {
    tester.view.physicalSize = Size(width, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: <LocalizationsDelegate<dynamic>>[
          FollyMessages.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: <Locale>[Locale('pt', 'BR'), Locale('en')],
        locale: Locale('pt', 'BR'),
        home: Scaffold(
          body: SingleChildScrollView(
            child: ResponsiveGrid(
              children: <Responsive>[
                StringField(label: 'Visible', sizeMedium: 6),
                StringField(
                  label: 'Hidden',
                  sizeMedium: 6,
                  sizeLarge: 0,
                  sizeExtraLarge: 0,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('Size 0 hides the child at the current breakpoint', (
    WidgetTester tester,
  ) async {
    // 1000 px is the large breakpoint (960 <= width < 1770).
    await pumpGrid(tester, 1000);

    expect(tester.takeException(), isNull);
    expect(find.text('Visible'), findsOneWidget);
    expect(find.text('Hidden'), findsNothing);
  });

  testWidgets('Size 0 does not hide the child at other breakpoints', (
    WidgetTester tester,
  ) async {
    // 800 px is the medium breakpoint (720 <= width < 960).
    await pumpGrid(tester, 800);

    expect(tester.takeException(), isNull);
    expect(find.text('Visible'), findsOneWidget);
    expect(find.text('Hidden'), findsOneWidget);
  });
}
