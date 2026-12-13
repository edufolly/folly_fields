import 'package:sprintf/sprintf.dart';

/// Fills a message template of the sprintf package with [args].
///
/// Without [args] the template comes back as it is, so a message that takes
/// no arguments may hold a literal `%`. A `null` argument becomes an empty
/// text. If the template does not match the arguments, the template comes
/// back as it is and an assertion fails in debug mode.
///
/// Format numbers and dates with intl before passing them, and use `%s`:
/// sprintf ignores the locale.
String follyFormat(String template, [List<Object?> args = const <Object?>[]]) {
  if (args.isEmpty) return template;

  try {
    return sprintf(
      template,
      args.map((Object? arg) => arg ?? '').toList(growable: false),
    );
  } on Object catch (e) {
    assert(false, 'Template "$template" does not match $args: $e');
    return template;
  }
}
