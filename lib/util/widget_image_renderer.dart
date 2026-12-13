import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Renders [builder] and captures it as an image every time
/// [WidgetImageController.process] is called.
class WidgetImageRenderer<T> extends StatelessWidget {
  final WidgetImageController<T> controller;
  final Widget Function(BuildContext context, T? value, Widget? child) builder;
  final void Function(ByteData data, T? value) callback;

  /// Called when a capture fails, including when [callback] throws. Without
  /// it, the error is reported with [FlutterError.reportError]. Either way
  /// the controller accepts the next [WidgetImageController.process].
  final void Function(Object error, StackTrace stackTrace)? onError;

  final Widget? child;
  final double? pixelRatio;
  final ui.ImageByteFormat imageByteFormat;

  const WidgetImageRenderer({
    required this.controller,
    required this.builder,
    required this.callback,
    this.onError,
    this.child,
    this.pixelRatio,
    this.imageByteFormat = ui.ImageByteFormat.png,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      key: controller._globalKey,
      child: ListenableBuilder(
        listenable: controller,
        child: child,
        builder: (BuildContext context, Widget? child) {
          if (controller._process && !controller._scheduled) {
            controller._scheduled = true;
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => _captureWidget(),
            );
          }

          return builder(context, controller.value, child);
        },
      ),
    );
  }

  Future<void> _captureWidget() async {
    ui.Image? image;

    try {
      final BuildContext? context = controller._globalKey.currentContext;

      if (context == null) {
        throw const WidgetImageRenderingException('null-build-context');
      }

      final RenderObject? boundary = context.findRenderObject();

      if (boundary is! RenderRepaintBoundary) {
        throw const WidgetImageRenderingException(
          'null-render-repaint-boundary',
        );
      }

      image = await boundary.toImage(
        pixelRatio: pixelRatio ?? MediaQuery.devicePixelRatioOf(context),
      );

      final ByteData? byteData = await image.toByteData(
        format: imageByteFormat,
      );

      if (byteData == null) {
        throw const WidgetImageRenderingException('null-byte-data');
      }

      callback(byteData, controller.value);
    } on Object catch (e, s) {
      if (onError != null) {
        onError!(e, s);
      } else {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: e,
            stack: s,
            library: 'folly_fields',
            context: ErrorDescription('while capturing a WidgetImageRenderer'),
          ),
        );
      }
    } finally {
      image?.dispose();
      controller
        .._scheduled = false
        .._process = false;
    }
  }
}

class WidgetImageRenderingException implements Exception {
  final String tag;

  const WidgetImageRenderingException(this.tag);

  @override
  String toString() => tag;
}

/// Asks a [WidgetImageRenderer] to render [value] and capture the image.
///
/// It notifies on every [process] call, even with the same value, so each
/// call produces a capture.
class WidgetImageController<T> extends ChangeNotifier {
  final GlobalKey _globalKey = GlobalKey();
  bool _process = false;
  bool _scheduled = false;
  T? _value;

  WidgetImageController({this._value});

  /// The value of the last [process] call, or the initial value.
  T? get value => _value;

  bool process(T value) {
    if (!_process) {
      _process = true;
      _value = value;
      notifyListeners();

      return true;
    }

    return false;
  }
}
