import 'dart:math';

import 'package:flutter/services.dart';

/// Applies a mask, such as `###.###.###-##`, to the text of a field.
///
/// The formatter keeps the unmasked text of the last value it produced. When
/// the field text changes without passing through it (an initial value, a
/// controller update, a new formatter after a rebuild), it rebuilds that
/// state from the old value before applying the edit.
class MaskTextInputFormatter implements TextInputFormatter {
  static final RegExp _digit = RegExp('[0-9]');
  static final RegExp _nonDigit = RegExp('[^0-9]');

  String _mask = '';
  List<String> _maskChars = <String>[];
  Map<String, RegExp> _maskFilter = <String, RegExp>{};

  int _maskLength = 0;
  final _TextMatcher _resultTextArray = _TextMatcher();
  String _resultTextMasked = '';

  TextEditingValue? _lastResValue;
  TextEditingValue? _lastNewValue;

  MaskTextInputFormatter({
    String mask = '',
    Map<String, RegExp>? filter,
    String initialText = '',
  }) {
    updateMask(
      mask: mask,
      filter: filter ?? <String, RegExp>{'#': _digit, 'A': _nonDigit},
    );

    formatEditUpdate(
      TextEditingValue.empty,
      TextEditingValue(text: initialText),
    );
  }

  TextEditingValue updateMask({String mask = '', Map<String, RegExp>? filter}) {
    _mask = mask;

    if (filter != null) _updateFilter(filter);

    _calcMaskLength();

    String unmaskedText = getUnmaskedText();

    _resultTextMasked = '';
    _resultTextArray.clear();
    _lastResValue = null;
    _lastNewValue = null;

    return formatEditUpdate(
      TextEditingValue.empty,
      TextEditingValue(
        text: unmaskedText,
        selection: TextSelection.collapsed(offset: unmaskedText.length),
      ),
    );
  }

  String getMask() => _mask;

  String getMaskedText() => _resultTextMasked;

  String getUnmaskedText() => _resultTextArray.toString();

  bool isFill() => _resultTextArray.length == _maskLength;

  String maskText(String text) => MaskTextInputFormatter(
    mask: _mask,
    filter: _maskFilter,
    initialText: text,
  ).getMaskedText();

  String unmaskText(String text) => MaskTextInputFormatter(
    mask: _mask,
    filter: _maskFilter,
    initialText: text,
  ).getUnmaskedText();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (_lastResValue == oldValue && newValue == _lastNewValue) {
      return oldValue;
    }

    _lastNewValue = newValue;

    // When the old text does not follow the mask (e.g. raw digits), the edit
    // cannot be mapped to it: mask the new text as a whole.
    if (!_sync(oldValue.text)) return _maskWhole(newValue);

    return _lastResValue = _format(oldValue, newValue);
  }

  /// Masks the whole text of [newValue], keeping the cursor after the same
  /// unmasked char.
  TextEditingValue _maskWhole(TextEditingValue newValue) {
    TextSelection selection = newValue.selection;
    int offset = _rebuild(
      newValue.text,
      selection.isValid ? selection.extentOffset : newValue.text.length,
    );

    _lastNewValue = newValue;

    return _lastResValue = TextEditingValue(
      text: _resultTextMasked,
      selection: TextSelection.collapsed(
        offset: offset,
        affinity: selection.affinity,
      ),
    );
  }

  /// Changes the mask without touching the state.
  void _useMask(String mask) {
    if (mask == _mask) return;
    _mask = mask;
    _calcMaskLength();
  }

  /// Makes the state match [text], the text before an edit.
  ///
  /// Returns false when [text] is not a masked text (the state then holds
  /// its masked version).
  bool _sync(String text) {
    if (_mask.isEmpty || text == _resultTextMasked) return true;

    _rebuild(text);

    return text == _resultTextMasked;
  }

  /// Rebuilds the state from [text], masked or not, and returns the masked
  /// offset for [offset], an offset in [text].
  ///
  /// Walks [text] and the mask together: a char equal to the current mask
  /// separator is consumed as that separator; any other char fills the next
  /// mask slot when the slot filter accepts it, or is dropped.
  int _rebuild(String text, [int offset = 0]) {
    _resultTextArray.clear();
    _lastResValue = null;

    String mask = _mask;
    int maskPos = 0;
    int slotsBeforeOffset = 0;

    for (int pos = 0; pos < text.length && maskPos < mask.length; pos++) {
      String char = text[pos];

      while (maskPos < mask.length &&
          !_maskChars.contains(mask[maskPos]) &&
          mask[maskPos] != char) {
        maskPos++;
      }

      if (maskPos >= mask.length) break;

      if (!_maskChars.contains(mask[maskPos])) {
        // The char is the separator itself.
        maskPos++;
        continue;
      }

      if (_maskFilter[mask[maskPos]]!.hasMatch(char)) {
        _resultTextArray.insert(_resultTextArray.length, char);
        maskPos++;
        if (pos < offset) slotsBeforeOffset++;
      }
    }

    StringBuffer masked = StringBuffer();
    int filled = 0;
    int maskedOffset = 0;

    for (int pos = 0; pos < mask.length; pos++) {
      if (filled >= _resultTextArray.length) break;

      if (_maskChars.contains(mask[pos])) {
        masked.write(_resultTextArray[filled]);
        filled++;
        if (filled == slotsBeforeOffset) maskedOffset = masked.length;
      } else {
        masked.write(mask[pos]);
      }
    }

    _resultTextMasked = masked.toString();

    return maskedOffset;
  }

  TextEditingValue _format(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String mask = _mask;

    if (mask.isEmpty) {
      _resultTextMasked = newValue.text;
      _resultTextArray.set(newValue.text);

      return newValue;
    }

    String beforeText = oldValue.text;
    String afterText = newValue.text;

    TextSelection beforeSelection = oldValue.selection;
    int beforeSelectionStart = beforeSelection.isValid
        ? beforeSelection.start
        : 0;
    int beforeSelectionLength = beforeSelection.isValid
        ? beforeSelection.end - beforeSelection.start
        : 0;

    int lengthDifference =
        afterText.length - (beforeText.length - beforeSelectionLength);
    int lengthRemoved = lengthDifference < 0 ? lengthDifference.abs() : 0;
    int lengthAdded = lengthDifference > 0 ? lengthDifference : 0;

    int afterChangeStart = max(0, beforeSelectionStart - lengthRemoved);
    int afterChangeEnd = max(0, afterChangeStart + lengthAdded);

    int beforeReplaceStart = max(0, beforeSelectionStart - lengthRemoved);
    int beforeReplaceLength = beforeSelectionLength + lengthRemoved;

    int beforeResultTextLength = _resultTextArray.length;

    int currentResultTextLength = _resultTextArray.length;
    int currentResultSelectionStart = 0;
    int currentResultSelectionLength = 0;

    for (
      int pos = 0;
      pos < min(beforeReplaceStart + beforeReplaceLength, mask.length);
      pos++
    ) {
      if (_maskChars.contains(mask[pos]) && currentResultTextLength > 0) {
        currentResultTextLength -= 1;
        if (pos < beforeReplaceStart) {
          currentResultSelectionStart += 1;
        }
        if (pos >= beforeReplaceStart) {
          currentResultSelectionLength += 1;
        }
      }
    }

    String replacementText = afterText.substring(
      afterChangeStart,
      afterChangeEnd,
    );
    int targetCursorPosition = currentResultSelectionStart;
    if (replacementText.isEmpty) {
      _resultTextArray.removeRange(
        currentResultSelectionStart,
        currentResultSelectionStart + currentResultSelectionLength,
      );
    } else {
      if (currentResultSelectionLength > 0) {
        _resultTextArray.removeRange(
          currentResultSelectionStart,
          currentResultSelectionStart + currentResultSelectionLength,
        );
      }
      _resultTextArray.insert(currentResultSelectionStart, replacementText);
      targetCursorPosition += replacementText.length;
    }

    if (beforeResultTextLength == 0 && _resultTextArray.length > 1) {
      for (int pos = 0; pos < mask.length; pos++) {
        if (_maskChars.contains(mask[pos]) || _resultTextArray.isEmpty) {
          break;
        } else if (mask[pos] == _resultTextArray[0]) {
          _resultTextArray.removeAt(0);
        }
      }
    }

    int curTextPos = 0;
    int maskPos = 0;
    _resultTextMasked = '';
    int cursorPos = -1;
    int nonMaskedCount = 0;

    while (maskPos < mask.length) {
      String curMaskChar = mask[maskPos];
      bool isMaskChar = _maskChars.contains(curMaskChar);

      bool curTextInRange = curTextPos < _resultTextArray.length;

      String? curTextChar;
      if (isMaskChar && curTextInRange) {
        while (curTextChar == null && curTextInRange) {
          String potentialTextChar = _resultTextArray[curTextPos];
          if (_maskFilter[curMaskChar]!.hasMatch(potentialTextChar)) {
            curTextChar = potentialTextChar;
          } else {
            _resultTextArray.removeAt(curTextPos);
            curTextInRange = curTextPos < _resultTextArray.length;
            if (curTextPos <= targetCursorPosition) {
              targetCursorPosition -= 1;
            }
          }
        }
      }

      if (isMaskChar && curTextInRange && curTextChar != null) {
        _resultTextMasked += curTextChar;
        if (curTextPos == targetCursorPosition && cursorPos == -1) {
          cursorPos = maskPos - nonMaskedCount;
        }
        nonMaskedCount = 0;
        curTextPos += 1;
      } else {
        if (curTextPos == targetCursorPosition &&
            cursorPos == -1 &&
            !curTextInRange) {
          cursorPos = maskPos;
        }

        if (!curTextInRange) {
          break;
        } else {
          _resultTextMasked += mask[maskPos];
        }

        nonMaskedCount++;
      }

      maskPos += 1;
    }

    if (nonMaskedCount > 0) {
      _resultTextMasked = _resultTextMasked.substring(
        0,
        _resultTextMasked.length - nonMaskedCount,
      );
      cursorPos -= nonMaskedCount;
    }

    if (_resultTextArray.length > _maskLength) {
      _resultTextArray.removeRange(_maskLength, _resultTextArray.length);
    }

    int finalCursorPosition = cursorPos < 0
        ? _resultTextMasked.length
        : cursorPos;

    return TextEditingValue(
      text: _resultTextMasked,
      selection: TextSelection(
        baseOffset: finalCursorPosition,
        extentOffset: finalCursorPosition,
        affinity: newValue.selection.affinity,
        isDirectional: newValue.selection.isDirectional,
      ),
    );
  }

  void _calcMaskLength() {
    _maskLength = 0;
    String mask = _mask;
    for (int pos = 0; pos < mask.length; pos++) {
      if (_maskChars.contains(mask[pos])) {
        _maskLength++;
      }
    }
  }

  void _updateFilter(Map<String, RegExp> filter) {
    _maskFilter = filter;
    _maskChars = _maskFilter.keys.toList(growable: false);
  }
}

class _TextMatcher {
  final List<String> _symbolArray = <String>[];

  int get length => _symbolArray.fold(0, (int p, String m) => p + m.length);

  void removeRange(int start, int end) => _symbolArray.removeRange(start, end);

  void insert(int start, String substring) {
    for (int pos = 0; pos < substring.length; pos++) {
      _symbolArray.insert(start + pos, substring[pos]);
    }
  }

  bool get isEmpty => _symbolArray.isEmpty;

  void removeAt(int index) => _symbolArray.removeAt(index);

  String operator [](int index) => _symbolArray[index];

  void clear() => _symbolArray.clear();

  @override
  String toString() => _symbolArray.join();

  void set(String text) {
    _symbolArray.clear();
    for (int pos = 0; pos < text.length; pos++) {
      _symbolArray.add(text[pos]);
    }
  }
}

class UppercaseMask extends MaskTextInputFormatter {
  UppercaseMask({super.mask, super.filter, super.initialText})
    : assert(mask.isNotEmpty, 'mask must be not empty.');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => super.formatEditUpdate(
    oldValue,
    newValue.copyWith(text: newValue.text.toUpperCase()),
  );
}

class ChangeMask extends MaskTextInputFormatter {
  final String firstMask;
  final String secondMask;

  ChangeMask({
    required this.firstMask,
    required this.secondMask,
    super.filter,
    super.initialText,
  }) : assert(firstMask.isNotEmpty, 'firstMask must be not empty.'),
       assert(secondMask.isNotEmpty, 'secondMask must be not empty.'),
       assert(
         firstMask.length < secondMask.length,
         'firstMask length must be lower than secondMask length.',
       ),
       super(mask: firstMask);

  /// True while [updateMask] re-masks the text, so [formatEditUpdate] does
  /// not pick a mask again in the middle of the switch.
  bool _switching = false;

  @override
  TextEditingValue updateMask({String mask = '', Map<String, RegExp>? filter}) {
    _switching = true;

    try {
      return super.updateMask(mask: mask, filter: filter);
    } finally {
      _switching = false;
    }
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (_switching) return super.formatEditUpdate(oldValue, newValue);

    if (oldValue.text != getMaskedText() && !_syncAnyMask(oldValue.text)) {
      // The old text follows neither mask (e.g. raw digits): pick the mask
      // by the number of chars of the new text and mask it as a whole.
      _useMask(secondMask);
      _rebuild(newValue.text);
      _useMask(
        getUnmaskedText().length > _slots(firstMask) ? secondMask : firstMask,
      );

      return _maskWhole(newValue);
    }

    TextEditingValue value = oldValue;

    // Pick the mask by how many chars of the new text fit a slot, so a whole
    // value pasted at once uses the right mask, not only one typed char by
    // char across the boundary.
    final String wanted = _accepted(newValue.text) > _slots(firstMask)
        ? secondMask
        : firstMask;

    if (wanted != _mask) value = updateMask(mask: wanted);

    return super.formatEditUpdate(value, newValue);
  }

  /// Rebuilds the state from [text], a text changed outside the formatter,
  /// with the mask it follows. Returns false when it follows neither mask.
  bool _syncAnyMask(String text) {
    for (final String mask in <String>[
      _mask,
      if (_mask == firstMask) secondMask else firstMask,
    ]) {
      _useMask(mask);
      if (_sync(text)) return true;
    }

    return false;
  }

  /// The number of chars that [mask] holds.
  int _slots(String mask) => mask.split('').where(_maskChars.contains).length;

  /// How many chars of [text] fit a slot of [firstMask] or [secondMask].
  int _accepted(String text) {
    final List<RegExp> filters =
        <String>{...firstMask.split(''), ...secondMask.split('')}
            .where(_maskChars.contains)
            .map((String char) => _maskFilter[char]!)
            .toList();

    return text
        .split('')
        .where(
          (String char) =>
              filters.any((RegExp filter) => filter.hasMatch(char)),
        )
        .length;
  }
}
