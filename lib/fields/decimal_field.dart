import 'package:folly_fields/controllers/decimal_editing_controller.dart';
import 'package:folly_fields/fields/base_stateful_field.dart';
import 'package:folly_fields/util/decimal.dart';
import 'package:material_ui/material_ui.dart';

class DecimalField
    extends BaseStatefulField<Decimal, DecimalEditingController> {
  final int defaultPrecision;
  final String decimalSeparator;
  final String thousandSeparator;

  const DecimalField({
    // required Decimal initialValue,
    this.defaultPrecision = 2,
    this.decimalSeparator = ',',
    this.thousandSeparator = '.',
    super.labelPrefix,
    super.label,
    super.labelWidget,
    super.controller,
    super.validator,
    super.textAlign = TextAlign.end,
    super.onSaved,
    super.initialValue,
    super.enabled = true,
    super.autoValidateMode = AutovalidateMode.disabled,
    super.onChanged,
    super.focusNode,
    super.textInputAction,
    super.onFieldSubmitted,
    super.scrollPadding = const EdgeInsets.all(20),
    super.enableInteractiveSelection = true,
    super.readOnly = false,
    super.style,
    super.decoration,
    super.padding = const EdgeInsets.all(8),
    super.hintText,
    super.contentPadding,
    super.counterText,
    super.prefix,
    super.prefixIcon,
    super.suffix,
    super.suffixIcon,
    super.onTap,
    super.required = true,
    super.clearOnCancel = false,
    super.clearable,
    super.lostFocus,
    super.sizeExtraSmall,
    super.sizeSmall,
    super.sizeMedium,
    super.sizeLarge,
    super.sizeExtraLarge,
    super.minHeight,
    super.key,
  });

  @override
  DecimalEditingController createController(Decimal? value) =>
      DecimalEditingController(
        Decimal(
          precision: value?.precision ?? defaultPrecision,
          doubleValue: value?.doubleValue ?? 0,
        ),
        decimalSeparator: decimalSeparator,
        thousandSeparator: thousandSeparator,
      );
}
