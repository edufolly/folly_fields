import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:folly_fields/util/widget_image_renderer.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('renders each processed value and captures an image', (
    WidgetTester tester,
  ) async {
    final WidgetImageController<String> controller =
        WidgetImageController<String>(value: 'initial');
    addTearDown(controller.dispose);

    final List<String?> captured = <String?>[];

    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: WidgetImageRenderer<String>(
            controller: controller,
            pixelRatio: 1,
            builder: (BuildContext context, String? value, Widget? child) =>
                SizedBox(width: 20, height: 20, child: Text(value ?? '-')),
            callback: (ByteData data, String? value) {
              expect(data.lengthInBytes, greaterThan(0));
              captured.add(value);
            },
          ),
        ),
      ),
    );

    expect(controller.value, 'initial');
    expect(find.text('initial'), findsOneWidget);

    for (final String value in <String>['a', 'a']) {
      expect(controller.process(value), isTrue);
      await tester.runAsync(() async {
        await tester.pump();
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pump();

      expect(find.text(value), findsOneWidget);
    }

    // The same value twice still produces two captures.
    expect(captured, <String?>['a', 'a']);
  });

  Future<void> capture(WidgetTester tester) async {
    await tester.runAsync(() async {
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();
  }

  testWidgets('B14: a failing callback goes to onError and does not block', (
    WidgetTester tester,
  ) async {
    final WidgetImageController<String> controller =
        WidgetImageController<String>();
    addTearDown(controller.dispose);

    final List<Object> errors = <Object>[];
    final List<String?> captured = <String?>[];

    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: WidgetImageRenderer<String>(
            controller: controller,
            pixelRatio: 1,
            builder: (BuildContext context, String? value, Widget? child) =>
                SizedBox(width: 20, height: 20, child: Text(value ?? '-')),
            callback: (ByteData data, String? value) {
              if (value == 'fail') throw StateError('callback failed');
              captured.add(value);
            },
            onError: (Object error, StackTrace stackTrace) => errors.add(error),
          ),
        ),
      ),
    );

    expect(controller.process('fail'), isTrue);
    await capture(tester);

    expect(errors.single, isA<StateError>());
    expect(captured, isEmpty);

    expect(controller.process('ok'), isTrue, reason: 'not stuck');
    await capture(tester);

    expect(captured, <String?>['ok']);
  });

  testWidgets('B14: without onError the error is reported to Flutter', (
    WidgetTester tester,
  ) async {
    final WidgetImageController<String> controller =
        WidgetImageController<String>();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: WidgetImageRenderer<String>(
            controller: controller,
            pixelRatio: 1,
            builder: (BuildContext context, String? value, Widget? child) =>
                const SizedBox(width: 20, height: 20),
            callback: (ByteData data, String? value) =>
                throw StateError('callback failed'),
          ),
        ),
      ),
    );

    controller.process('x');
    await capture(tester);

    expect(tester.takeException(), isA<StateError>());
    expect(controller.process('y'), isTrue, reason: 'not stuck');
  });
}
