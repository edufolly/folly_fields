import 'package:material_ui/material_ui.dart';

class IconDataFieldController extends ValueNotifier<IconData?> {
  Map<String, IconData> _icons;

  IconDataFieldController({
    IconData? value,
    this._icons = const <String, IconData>{},
  }) : super(value);

  IconDataFieldController.fromValue(IconDataFieldController controller)
    : _icons = controller.icons,
      super(controller.value);

  Map<String, IconData> get icons => _icons;

  set icons(Map<String, IconData> icons) {
    _icons = icons;
    super.notifyListeners();
  }

  String get name {
    if (value == null) return '';

    return _icons.keys.firstWhere(
      (String key) => _icons[key] == value,
      orElse: () => '',
    );
  }
}
