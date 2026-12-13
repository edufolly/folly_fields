import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:folly_fields/util/safe_builder.dart';
import 'package:folly_fields/widgets/error_message.dart';
import 'package:folly_fields/widgets/waiting_message.dart';
import 'package:material_ui/material_ui.dart';

import '../fields/field_test_app.dart';

Widget _data(BuildContext context, String data, ConnectionState state) =>
    Text('data: $data');

/// Pumps [build] with a future that fails only after the app is on screen,
/// so the builder is already listening when the error arrives.
Future<void> _pumpWithError(
  WidgetTester tester,
  Widget Function(Future<String> future) build,
) async {
  final Completer<String> completer = Completer<String>();
  await tester.pumpWidget(FieldTestApp(child: build(completer.future)));
  completer.completeError('boom');
  await tester.pump();
}

void main() {
  group('SafeFutureBuilder', () {
    testWidgets('shows the waiting message, then the data', (
      WidgetTester tester,
    ) async {
      final Completer<String> completer = Completer<String>();

      await tester.pumpWidget(
        FieldTestApp(
          child: SafeFutureBuilder<String>(
            future: completer.future,
            builder: _data,
          ),
        ),
      );

      expect(find.byType(WaitingMessage), findsOneWidget);
      expect(find.text('Aguarde...'), findsOneWidget);

      completer.complete('ok');
      await tester.pump();

      expect(find.text('data: ok'), findsOneWidget);
      expect(find.byType(WaitingMessage), findsNothing);
    });

    testWidgets('shows a custom waiting message', (WidgetTester tester) async {
      await tester.pumpWidget(
        FieldTestApp(
          child: SafeFutureBuilder<String>(
            future: Completer<String>().future,
            waitingMessage: 'Carregando',
            builder: _data,
          ),
        ),
      );

      expect(find.text('Carregando'), findsOneWidget);
    });

    testWidgets('uses initialData while waiting', (WidgetTester tester) async {
      await tester.pumpWidget(
        FieldTestApp(
          child: SafeFutureBuilder<String>(
            future: Completer<String>().future,
            initialData: 'first',
            builder: _data,
          ),
        ),
      );

      expect(find.text('data: first'), findsOneWidget);
    });

    testWidgets('shows the error message on error', (
      WidgetTester tester,
    ) async {
      await _pumpWithError(
        tester,
        (Future<String> future) =>
            SafeFutureBuilder<String>(future: future, builder: _data),
      );

      expect(find.byType(ErrorMessage), findsOneWidget);
      expect(find.text('boom'), findsOneWidget);
    });

    testWidgets('onWait and onError replace the default widgets', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        FieldTestApp(
          child: SafeFutureBuilder<String>(
            future: Completer<String>().future,
            onWait: (ConnectionState state, Widget child) =>
                const Text('custom wait'),
            builder: _data,
          ),
        ),
      );

      expect(find.text('custom wait'), findsOneWidget);

      await _pumpWithError(
        tester,
        (Future<String> future) => SafeFutureBuilder<String>(
          future: future,
          onError: (
            Object? error,
            StackTrace? stackTrace,
            Widget child,
            ConnectionState state,
          ) => Text('custom $error'),
          builder: _data,
        ),
      );

      expect(find.text('custom boom'), findsOneWidget);
    });

    testWidgets('finishes for a Future<void>', (WidgetTester tester) async {
      await tester.pumpWidget(
        FieldTestApp(
          child: SafeFutureBuilder<void>(
            future: Future<void>.value(),
            builder: (BuildContext context, _, ConnectionState state) =>
                const Text('done'),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('done'), findsOneWidget);
    });
  });

  group('B10: done without data', () {
    testWidgets('Future<String?> completing with null calls the builder', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        FieldTestApp(
          child: SafeFutureBuilder<String?>(
            future: Future<String?>.value(),
            builder: (BuildContext context, String? data, _) =>
                Text('data: ${data ?? 'null'}'),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('data: null'), findsOneWidget);
    });

    testWidgets('a nullable stream closed without events calls the builder', (
      WidgetTester tester,
    ) async {
      final StreamController<String?> controller = StreamController<String?>();

      await tester.pumpWidget(
        FieldTestApp(
          child: SafeStreamBuilder<String?>(
            stream: controller.stream,
            builder: (BuildContext context, String? data, _) =>
                Text('data: ${data ?? 'null'}'),
          ),
        ),
      );

      await controller.close();
      await tester.pump();
      await tester.pump();

      expect(find.text('data: null'), findsOneWidget);
    });

    testWidgets('a non-nullable stream closed without events keeps waiting', (
      WidgetTester tester,
    ) async {
      final StreamController<String> controller = StreamController<String>();

      await tester.pumpWidget(
        FieldTestApp(
          child: SafeStreamBuilder<String>(
            stream: controller.stream,
            builder: _data,
          ),
        ),
      );

      await controller.close();
      await tester.pump();
      await tester.pump();

      expect(find.byType(WaitingMessage), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('SilentFutureBuilder', () {
    testWidgets('shows nothing while waiting or on error', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        FieldTestApp(
          child: SilentFutureBuilder<String>(
            future: Completer<String>().future,
            builder: _data,
          ),
        ),
      );

      expect(find.byType(WaitingMessage), findsNothing);

      await _pumpWithError(
        tester,
        (Future<String> future) =>
            SilentFutureBuilder<String>(future: future, builder: _data),
      );

      expect(find.byType(ErrorMessage), findsNothing);
      expect(find.text('boom'), findsNothing);
    });
  });

  group('SafeStreamBuilder', () {
    testWidgets('waits, shows every event and then an error', (
      WidgetTester tester,
    ) async {
      final StreamController<String> controller = StreamController<String>();
      addTearDown(controller.close);

      await tester.pumpWidget(
        FieldTestApp(
          child: SafeStreamBuilder<String>(
            stream: controller.stream,
            builder: _data,
          ),
        ),
      );

      expect(find.byType(WaitingMessage), findsOneWidget);

      controller.add('a');
      await tester.pump();
      expect(find.text('data: a'), findsOneWidget);

      controller.add('b');
      await tester.pump();
      expect(find.text('data: b'), findsOneWidget);

      controller.addError('boom');
      await tester.pump();
      await tester.pump();
      expect(find.text('boom'), findsOneWidget);
    });
  });

  group('SilentStreamBuilder', () {
    testWidgets('shows nothing while waiting', (WidgetTester tester) async {
      final StreamController<String> controller = StreamController<String>();
      addTearDown(controller.close);

      await tester.pumpWidget(
        FieldTestApp(
          child: SilentStreamBuilder<String>(
            stream: controller.stream,
            builder: _data,
          ),
        ),
      );

      expect(find.byType(WaitingMessage), findsNothing);

      controller.add('a');
      await tester.pump();
      expect(find.text('data: a'), findsOneWidget);
    });
  });
}
