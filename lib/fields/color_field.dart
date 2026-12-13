import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:folly_fields/controllers/color_editing_controller.dart';
import 'package:folly_fields/fields/base_stateful_field.dart';
import 'package:folly_fields/util/folly_messages.dart';
import 'package:material_ui/material_ui.dart';

class ColorField extends BaseStatefulField<Color, ColorEditingController> {
  ColorField({
    super.maxLength = 8,
    super.suffixIconData = Icons.palette,
    super.labelPrefix,
    super.label,
    super.labelWidget,
    super.controller,
    super.validator,
    super.textAlign = TextAlign.start,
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
  }) : super(
         updatePrefixIcon: (BuildContext context, Color? color, _) =>
             Icon(Icons.square, color: color),
       );

  @override
  ColorEditingController createController(Color? value) =>
      ColorEditingController(color: value);

  @override
  Future<Color?> selectData({
    required BuildContext context,
    required ColorEditingController controller,
  }) async {
    controller.pickerColor.value = controller.data;

    // Null means cancel; a choice without color means clear.
    final _ColorChoice? choice = await showDialog<_ColorChoice>(
      context: context,
      builder: (BuildContext context) {
        final FollyMessages messages = FollyMessages.of(context);

        return AlertDialog(
          content: SingleChildScrollView(
            child: ColorPicker(
              color: controller.pickerColor.value ?? Colors.transparent,
              onColorChanged: (Color value) =>
                  controller.pickerColor.value = value,
              pickersEnabled: const <ColorPickerType, bool>{
                ColorPickerType.both: false,
                ColorPickerType.primary: true,
                ColorPickerType.accent: true,
                ColorPickerType.bw: false,
                ColorPickerType.custom: false,
                ColorPickerType.customSecondary: false,
                ColorPickerType.wheel: true,
              },
              pickerTypeLabels: <ColorPickerType, String>{
                ColorPickerType.primary: messages.colorPickerPrimary,
                ColorPickerType.accent: messages.colorPickerAccent,
                ColorPickerType.wheel: messages.colorPickerWheel,
              },
              enableOpacity: true,
              showColorCode: true,
              colorCodeHasColor: true,
              mainAxisSize: MainAxisSize.min,
              padding: EdgeInsets.zero,
              width: 36,
              height: 36,
              borderRadius: 8,
              wheelDiameter: 220,
              heading: Text(
                messages.colorPickerHeading,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              subheading: Text(
                messages.colorPickerShade,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              wheelSubheading: Text(
                messages.colorPickerShade,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              opacitySubheading: Text(
                messages.colorPickerOpacity,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
          ),
          actions: <Widget>[
            if (isClearable)
              TextButton(
                onPressed: () =>
                    Navigator.of(context).pop(const _ColorChoice(null)),
                child: Text(messages.colorPickerClear),
              ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
            ),
            ElevatedButton(
              onPressed: () =>
                  Navigator.of(context)
                      .pop(_ColorChoice(controller.pickerColor.value)),
              child: Text(MaterialLocalizations.of(context).okButtonLabel),
            ),
          ],
        );
      },
    );

    if (choice == null) return null;

    if (choice.color == null) {
      controller.data = null;
    }

    return choice.color;
  }
}

@immutable
class _ColorChoice {
  final Color? color;

  const _ColorChoice(this.color);
}
