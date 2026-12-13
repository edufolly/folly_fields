import 'package:material_ui/material_ui.dart';

/// The label text of a field: [labelPrefix] and [label] joined by " - ".
///
/// It is null when there is a [labelWidget] or no text, because
/// [InputDecoration] does not accept a label and a label text together.
String? follyLabelText({
  String? labelPrefix,
  String? label,
  Widget? labelWidget,
}) {
  if (labelWidget != null) return null;

  final String text = <String?>[labelPrefix, label].nonNulls.join(' - ');

  return text.isEmpty ? null : text;
}

/// The [InputDecoration] every folly field uses.
///
/// A [decoration] given by the user is used as it is. Otherwise the
/// decoration is built from the other parameters. Either way, the defaults of
/// the theme are applied.
InputDecoration follyInputDecoration(
  BuildContext context, {
  InputDecoration? decoration,
  String? labelPrefix,
  String? label,
  Widget? labelWidget,
  Widget? prefix,
  Widget? prefixIcon,
  Widget? suffix,
  Widget? suffixIcon,
  String? counterText,
  bool enabled = true,
  String? hintText,
  EdgeInsetsGeometry? contentPadding,
  bool? filled,
  Color? fillColor,
  Color? focusColor,
}) =>
    (decoration ??
            InputDecoration(
              border: const OutlineInputBorder(),
              prefix: prefix,
              prefixIcon: prefixIcon,
              suffix: suffix,
              suffixIcon: suffixIcon,
              label: labelWidget,
              labelText: follyLabelText(
                labelPrefix: labelPrefix,
                label: label,
                labelWidget: labelWidget,
              ),
              counterText: counterText,
              enabled: enabled,
              hintText: hintText,
              contentPadding: contentPadding,
              filled: filled,
              fillColor: fillColor,
              focusColor: focusColor,
            ))
        .applyDefaults(Theme.of(context).inputDecorationTheme);
