import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:folly_fields/responsive/responsive.dart';
import 'package:folly_fields/responsive/responsive_builder.dart';
import 'package:folly_fields/responsive/responsive_decorator.dart';
import 'package:folly_fields/responsive/responsive_field_group.dart';
import 'package:folly_fields/responsive/responsive_future_builder.dart';
import 'package:folly_fields/responsive/responsive_grid.dart';
import 'package:folly_fields/responsive/responsive_stream_builder.dart';
import 'package:folly_fields/responsive/responsive_value_listenable_builder.dart';
import 'package:material_ui/material_ui.dart';

import '../fields/field_test_app.dart';

void setWidth(WidgetTester tester, double width) {
  tester.view
    ..physicalSize = Size(width, 1200)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  group('Responsive sizes', () {
    test('each size falls back to the next one, and medium to 12', () {
      const ResponsiveDecorator none = ResponsiveDecorator(child: SizedBox());

      for (final ResponsiveSize size in ResponsiveSize.values) {
        expect(none.responsiveSize(size), 12, reason: size.name);
      }

      const ResponsiveDecorator medium = ResponsiveDecorator(
        sizeMedium: 6,
        child: SizedBox(),
      );

      expect(medium.responsiveSize(ResponsiveSize.extraSmall), 6);
      expect(medium.responsiveSize(ResponsiveSize.small), 6);
      expect(medium.responsiveSize(ResponsiveSize.large), 6);
      expect(medium.responsiveSize(ResponsiveSize.extraLarge), 6);

      const ResponsiveDecorator all = ResponsiveDecorator(
        sizeExtraSmall: 1,
        sizeSmall: 2,
        sizeMedium: 3,
        sizeLarge: 4,
        sizeExtraLarge: 5,
        child: SizedBox(),
      );

      expect(ResponsiveSize.values.map(all.responsiveSize), <int>[
        1,
        2,
        3,
        4,
        5,
      ]);
    });

    test('minHeight defaults to -1', () {
      expect(const ResponsiveDecorator(child: SizedBox()).safeMinHeight, -1);
      expect(
        const ResponsiveDecorator(
          minHeight: 40,
          child: SizedBox(),
        ).safeMinHeight,
        40,
      );
    });

    test('ResponsiveSize compares by value', () {
      expect(ResponsiveSize.large > ResponsiveSize.small, isTrue);
      expect(ResponsiveSize.small >= ResponsiveSize.small, isTrue);
      expect(ResponsiveSize.extraSmall < ResponsiveSize.medium, isTrue);
      expect(ResponsiveSize.medium <= ResponsiveSize.small, isFalse);
      expect(ResponsiveSize.medium.equals(ResponsiveSize.medium), isTrue);
    });
  });

  group('ResponsiveBuilder', () {
    const List<double> breakpoints = <double>[100, 200, 300, 400];

    for (final MapEntry<double, ResponsiveSize> entry
        in <double, ResponsiveSize>{
          50: ResponsiveSize.extraSmall,
          100: ResponsiveSize.small,
          250: ResponsiveSize.medium,
          399: ResponsiveSize.large,
          400: ResponsiveSize.extraLarge,
          900: ResponsiveSize.extraLarge,
        }.entries) {
      testWidgets('width ${entry.key} is ${entry.value.name}', (
        WidgetTester tester,
      ) async {
        setWidth(tester, entry.key);

        ResponsiveSize? found;

        await tester.pumpWidget(
          FieldTestApp(
            child: ResponsiveBuilder(
              responsiveSizes: breakpoints,
              builder: (BuildContext context, ResponsiveSize size) {
                found = size;
                return const SizedBox();
              },
            ),
          ),
        );

        expect(found, entry.value);
      });
    }

    testWidgets('does not rebuild when only the keyboard inset changes', (
      WidgetTester tester,
    ) async {
      setWidth(tester, 800);

      int builds = 0;

      await tester.pumpWidget(
        FieldTestApp(
          child: ResponsiveBuilder(
            responsiveSizes: breakpoints,
            builder: (BuildContext context, ResponsiveSize size) {
              builds++;
              return const SizedBox();
            },
          ),
        ),
      );

      final int before = builds;

      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.resetViewInsets);
      await tester.pump();

      expect(builds, before);
    });
  });

  group('Responsive widgets in a grid', () {
    testWidgets('builders take their columns side by side', (
      WidgetTester tester,
    ) async {
      setWidth(tester, 800);

      final StreamController<String> stream = StreamController<String>();
      addTearDown(stream.close);
      final ValueNotifier<String> notifier = ValueNotifier<String>('value');
      addTearDown(notifier.dispose);

      await tester.pumpWidget(
        FieldTestApp(
          child: ResponsiveGrid(
            children: <Responsive>[
              ResponsiveFutureBuilder<String>(
                future: Future<String>.value('future'),
                sizeMedium: 4,
                builder: (
                  BuildContext context,
                  AsyncSnapshot<String> snapshot,
                ) => Text(snapshot.data ?? '-'),
              ),
              ResponsiveStreamBuilder<String>(
                stream: stream.stream,
                sizeMedium: 4,
                builder: (
                  BuildContext context,
                  AsyncSnapshot<String> snapshot,
                ) => Text(snapshot.data ?? 'no stream'),
              ),
              ResponsiveValueListenableBuilder<String>(
                valueListenable: notifier,
                sizeMedium: 4,
                builder: (BuildContext context, String value, Widget? child) =>
                    Text(value),
              ),
            ],
          ),
        ),
      );
      await tester.pump();

      stream.add('stream');
      await tester.pump();
      await tester.pump();

      final Offset future = tester.getTopLeft(find.text('future'));
      final Offset fromStream = tester.getTopLeft(find.text('stream'));
      final Offset value = tester.getTopLeft(find.text('value'));

      expect(future.dy, fromStream.dy);
      expect(fromStream.dy, value.dy);
      expect(future.dx < fromStream.dx && fromStream.dx < value.dx, isTrue);

      notifier.value = 'changed';
      await tester.pump();
      expect(find.text('changed'), findsOneWidget);
    });

    testWidgets('a child that does not fit goes to the next row', (
      WidgetTester tester,
    ) async {
      setWidth(tester, 800);

      await tester.pumpWidget(
        const FieldTestApp(
          child: ResponsiveGrid(
            children: <Responsive>[
              ResponsiveDecorator(sizeMedium: 8, child: Text('first')),
              ResponsiveDecorator(sizeMedium: 8, child: Text('second')),
            ],
          ),
        ),
      );

      expect(
        tester.getTopLeft(find.text('second')).dy,
        greaterThan(tester.getTopLeft(find.text('first')).dy),
      );
    });

    testWidgets('ResponsiveFieldGroup shows its label around the grid', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const FieldTestApp(
          child: ResponsiveFieldGroup(
            labelText: 'Endereço',
            children: <Responsive>[ResponsiveDecorator(child: Text('inside'))],
          ),
        ),
      );

      expect(find.text('Endereço'), findsOneWidget);
      expect(find.text('inside'), findsOneWidget);
      expect(find.byType(InputDecorator), findsOneWidget);
    });
  });
}
