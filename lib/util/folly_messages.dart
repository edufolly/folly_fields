import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// Signature of a function that picks one message of [FollyMessages].
typedef FollyMessageGetter = String Function(FollyMessages messages);

/// All messages shown by folly_fields.
///
/// Each message is a template in the format of the sprintf package. A message
/// that takes arguments uses positional arguments, such as `%1$s`, so a
/// translation can change their order. A literal `%` is written `%%` in a
/// message that takes arguments. Use `follyFormat` to fill a template.
///
/// Add [FollyMessages.delegate] to the localization delegates of the app to
/// pick the messages by locale. Code that has no [BuildContext], such as the
/// validators, reads [FollyMessages.current], which the delegate updates
/// whenever it loads a locale.
@immutable
class FollyMessages {
  // Fields
  /// Default message of a required field left empty.
  final String fieldRequired;

  /// Invalid or empty CEP.
  final String cepRequired;

  /// Invalid or empty CEST.
  final String cestRequired;

  /// Invalid or empty CNAE.
  final String cnaeRequired;

  /// Invalid or empty CNPJ.
  final String cnpjRequired;

  /// Invalid or empty CPF.
  final String cpfRequired;

  /// Invalid or empty CPF or CNPJ.
  final String cpfCnpjRequired;

  /// Invalid card security code. %1$s: the code name (CVV, CVC...).
  final String creditCardCodeRequired;

  /// Invalid or empty card expiration date.
  final String creditCardExpirationRequired;

  /// Invalid or empty card number.
  final String creditCardNumberRequired;

  /// Invalid or empty e-mail.
  final String emailRequired;

  /// Invalid IPv4 address.
  final String ipv4Invalid;

  /// Invalid or empty license plate.
  final String licencePlateRequired;

  /// Invalid or empty MAC address.
  final String macAddressRequired;

  /// Invalid or empty mobile phone.
  final String mobilePhoneRequired;

  /// Invalid or empty NCM.
  final String ncmRequired;

  /// Invalid or empty phone.
  final String phoneRequired;

  /// Label of the add button of ListField.
  final String listAdd;

  /// Question asked before deleting an item of ListField.
  final String listDeleteConfirm;

  // Color picker
  /// Heading of the color picker dialog.
  final String colorPickerHeading;

  /// Tab with the Material primary colors.
  final String colorPickerPrimary;

  /// Tab with the Material accent colors.
  final String colorPickerAccent;

  /// Tab with the color wheel.
  final String colorPickerWheel;

  /// Heading of the color shades.
  final String colorPickerShade;

  /// Heading of the opacity slider.
  final String colorPickerOpacity;

  /// Button of the color picker dialog that clears the field.
  final String colorPickerClear;

  // Widgets
  /// Default message of CircularWaiting and WaitingMessage.
  final String waiting;

  /// Default message of ErrorMessage and FollyDialogs.
  final String errorDefault;

  /// Default title of FollyDialogs.
  final String dialogTitle;

  /// Affirmative button of FollyDialogs.yesNoDialog.
  final String dialogYes;

  /// Negative button of FollyDialogs.yesNoDialog.
  final String dialogNo;

  // FollyValidators
  final String valueGteZero;

  final String valueGtZero;

  final String valueLtZero;

  final String valueLteZero;

  final String valueNullOrGteZero;

  final String valueNullOrGtZero;

  final String valueNullOrLtZero;

  final String valueNullOrLteZero;

  final String stringNotEmpty;

  final String stringNotBlank;

  final String stringNullNotEmpty;

  final String stringNullNotBlank;

  final String notNull;

  // Dates and times
  final String dateRequired;

  final String dateInvalid;

  final String yearInvalid;

  final String monthInvalid;

  final String dayInvalid;

  final String timeRequired;

  final String timeInvalid;

  final String hourInvalid;

  final String minuteInvalid;

  final String dateTimeInvalid;

  final String dateTimePartsInvalid;

  // Validators
  final String colorInvalid;

  final String decimalInvalid;

  final String integerInvalid;

  final String durationInvalid;

  const FollyMessages({
    required this.fieldRequired,
    required this.cepRequired,
    required this.cestRequired,
    required this.cnaeRequired,
    required this.cnpjRequired,
    required this.cpfRequired,
    required this.cpfCnpjRequired,
    required this.creditCardCodeRequired,
    required this.creditCardExpirationRequired,
    required this.creditCardNumberRequired,
    required this.emailRequired,
    required this.ipv4Invalid,
    required this.licencePlateRequired,
    required this.macAddressRequired,
    required this.mobilePhoneRequired,
    required this.ncmRequired,
    required this.phoneRequired,
    required this.listAdd,
    required this.listDeleteConfirm,
    required this.colorPickerHeading,
    required this.colorPickerPrimary,
    required this.colorPickerAccent,
    required this.colorPickerWheel,
    required this.colorPickerShade,
    required this.colorPickerOpacity,
    required this.colorPickerClear,
    required this.waiting,
    required this.errorDefault,
    required this.dialogTitle,
    required this.dialogYes,
    required this.dialogNo,
    required this.valueGteZero,
    required this.valueGtZero,
    required this.valueLtZero,
    required this.valueLteZero,
    required this.valueNullOrGteZero,
    required this.valueNullOrGtZero,
    required this.valueNullOrLtZero,
    required this.valueNullOrLteZero,
    required this.stringNotEmpty,
    required this.stringNotBlank,
    required this.stringNullNotEmpty,
    required this.stringNullNotBlank,
    required this.notNull,
    required this.dateRequired,
    required this.dateInvalid,
    required this.yearInvalid,
    required this.monthInvalid,
    required this.dayInvalid,
    required this.timeRequired,
    required this.timeInvalid,
    required this.hourInvalid,
    required this.minuteInvalid,
    required this.dateTimeInvalid,
    required this.dateTimePartsInvalid,
    required this.colorInvalid,
    required this.decimalInvalid,
    required this.integerInvalid,
    required this.durationInvalid,
  });

  /// Brazilian Portuguese messages, the default.
  static const FollyMessages ptBR = FollyMessages(
    fieldRequired: 'Campo obrigatório.',
    cepRequired: 'Informe o CEP.',
    cestRequired: 'Informe o CEST.',
    cnaeRequired: 'Informe o CNAE.',
    cnpjRequired: 'Informe o CNPJ.',
    cpfRequired: 'Informe o CPF.',
    cpfCnpjRequired: 'Informe o CPF ou CNPJ.',
    creditCardCodeRequired: r'Informe o %1$s.',
    creditCardExpirationRequired: 'Informe a validade.',
    creditCardNumberRequired: 'Informe o número do cartão de crédito.',
    emailRequired: 'Informe o e-mail.',
    ipv4Invalid: 'IPv4 inválido.',
    licencePlateRequired: 'Informe a placa do veículo.',
    macAddressRequired: 'Informe o MAC Address.',
    mobilePhoneRequired: 'Informe o celular.',
    ncmRequired: 'Informe o NCM.',
    phoneRequired: 'Informe o telefone.',
    listAdd: 'Adicionar',
    listDeleteConfirm: 'Deseja excluir o item?',
    colorPickerHeading: 'Cor',
    colorPickerPrimary: 'Primárias',
    colorPickerAccent: 'Destaque',
    colorPickerWheel: 'Livre',
    colorPickerShade: 'Tonalidade',
    colorPickerOpacity: 'Opacidade',
    colorPickerClear: 'Limpar',
    waiting: 'Aguarde...',
    errorDefault: 'Ocorreu um erro.',
    dialogTitle: 'Atenção',
    dialogYes: 'Sim',
    dialogNo: 'Não',
    valueGteZero: 'O valor deve ser igual ou maior que zero.',
    valueGtZero: 'O valor deve ser maior que zero.',
    valueLtZero: 'O valor deve ser menor que zero.',
    valueLteZero: 'O valor deve ser igual ou menor que zero.',
    valueNullOrGteZero: 'O valor deve ser nulo, igual ou maior que zero.',
    valueNullOrGtZero: 'O valor deve ser nulo ou maior que zero.',
    valueNullOrLtZero: 'O valor deve ser nulo ou menor que zero.',
    valueNullOrLteZero: 'O valor deve ser nulo, igual ou menor que zero.',
    stringNotEmpty: 'O campo não pode ser vazio.',
    stringNotBlank: 'O campo deve ser preenchido.',
    stringNullNotEmpty: 'Informe um valor ou deixe vazio.',
    stringNullNotBlank: 'Informe um valor ou deixe em branco.',
    notNull: 'O campo não pode ser nulo.',
    dateRequired: 'Informe uma data.',
    dateInvalid: 'Data inválida.',
    yearInvalid: 'Ano inválido.',
    monthInvalid: 'Mês inválido.',
    dayInvalid: 'Dia inválido.',
    timeRequired: 'Informe uma hora.',
    timeInvalid: 'Hora inválida.',
    hourInvalid: 'Horas inválidas.',
    minuteInvalid: 'Minutos inválidos.',
    dateTimeInvalid: 'Data e hora inválidas.',
    dateTimePartsInvalid: 'Informe a data e a hora.',
    colorInvalid: 'Cor inválida.',
    decimalInvalid: 'Valor decimal inválido.',
    integerInvalid: 'Número inteiro inválido.',
    durationInvalid: 'Duração inválida.',
  );

  /// English messages.
  static const FollyMessages en = FollyMessages(
    fieldRequired: 'This field is required.',
    cepRequired: 'Enter the ZIP code.',
    cestRequired: 'Enter the CEST.',
    cnaeRequired: 'Enter the CNAE.',
    cnpjRequired: 'Enter the CNPJ.',
    cpfRequired: 'Enter the CPF.',
    cpfCnpjRequired: 'Enter the CPF or CNPJ.',
    creditCardCodeRequired: r'Enter the %1$s.',
    creditCardExpirationRequired: 'Enter the expiration date.',
    creditCardNumberRequired: 'Enter the credit card number.',
    emailRequired: 'Enter the email.',
    ipv4Invalid: 'Invalid IPv4.',
    licencePlateRequired: 'Enter the license plate.',
    macAddressRequired: 'Enter the MAC address.',
    mobilePhoneRequired: 'Enter the mobile phone.',
    ncmRequired: 'Enter the NCM.',
    phoneRequired: 'Enter the phone number.',
    listAdd: 'Add',
    listDeleteConfirm: 'Delete this item?',
    colorPickerHeading: 'Color',
    colorPickerPrimary: 'Primary',
    colorPickerAccent: 'Accent',
    colorPickerWheel: 'Wheel',
    colorPickerShade: 'Shade',
    colorPickerOpacity: 'Opacity',
    colorPickerClear: 'Clear',
    waiting: 'Please wait...',
    errorDefault: 'An error occurred.',
    dialogTitle: 'Attention',
    dialogYes: 'Yes',
    dialogNo: 'No',
    valueGteZero: 'The value must be zero or greater.',
    valueGtZero: 'The value must be greater than zero.',
    valueLtZero: 'The value must be less than zero.',
    valueLteZero: 'The value must be zero or less.',
    valueNullOrGteZero: 'The value must be empty, zero or greater.',
    valueNullOrGtZero: 'The value must be empty or greater than zero.',
    valueNullOrLtZero: 'The value must be empty or less than zero.',
    valueNullOrLteZero: 'The value must be empty, zero or less.',
    stringNotEmpty: 'This field cannot be empty.',
    stringNotBlank: 'This field is required.',
    stringNullNotEmpty: 'Enter a value or leave it empty.',
    stringNullNotBlank: 'Enter a value or leave it blank.',
    notNull: 'This field cannot be empty.',
    dateRequired: 'Enter a date.',
    dateInvalid: 'Invalid date.',
    yearInvalid: 'Invalid year.',
    monthInvalid: 'Invalid month.',
    dayInvalid: 'Invalid day.',
    timeRequired: 'Enter a time.',
    timeInvalid: 'Invalid time.',
    hourInvalid: 'Invalid hours.',
    minuteInvalid: 'Invalid minutes.',
    dateTimeInvalid: 'Invalid date and time.',
    dateTimePartsInvalid: 'Enter the date and the time.',
    colorInvalid: 'Invalid color.',
    decimalInvalid: 'Invalid decimal value.',
    integerInvalid: 'Invalid integer.',
    durationInvalid: 'Invalid duration.',
  );

  /// Messages used where there is no [BuildContext].
  ///
  /// [FollyMessages.delegate] sets it to the messages of the locale it loads.
  /// Apps that do not use the delegate can set it directly.
  static FollyMessages current = ptBR;

  /// Picks [ptBR] or [en] by the language of the locale.
  static const LocalizationsDelegate<FollyMessages> delegate =
      FollyMessagesDelegate();

  /// The messages of the nearest [Localizations], or [current].
  static FollyMessages of(BuildContext context) =>
      Localizations.of<FollyMessages>(context, FollyMessages) ?? current;

  FollyMessages copyWith({
    String? fieldRequired,
    String? cepRequired,
    String? cestRequired,
    String? cnaeRequired,
    String? cnpjRequired,
    String? cpfRequired,
    String? cpfCnpjRequired,
    String? creditCardCodeRequired,
    String? creditCardExpirationRequired,
    String? creditCardNumberRequired,
    String? emailRequired,
    String? ipv4Invalid,
    String? licencePlateRequired,
    String? macAddressRequired,
    String? mobilePhoneRequired,
    String? ncmRequired,
    String? phoneRequired,
    String? listAdd,
    String? listDeleteConfirm,
    String? colorPickerHeading,
    String? colorPickerPrimary,
    String? colorPickerAccent,
    String? colorPickerWheel,
    String? colorPickerShade,
    String? colorPickerOpacity,
    String? colorPickerClear,
    String? waiting,
    String? errorDefault,
    String? dialogTitle,
    String? dialogYes,
    String? dialogNo,
    String? valueGteZero,
    String? valueGtZero,
    String? valueLtZero,
    String? valueLteZero,
    String? valueNullOrGteZero,
    String? valueNullOrGtZero,
    String? valueNullOrLtZero,
    String? valueNullOrLteZero,
    String? stringNotEmpty,
    String? stringNotBlank,
    String? stringNullNotEmpty,
    String? stringNullNotBlank,
    String? notNull,
    String? dateRequired,
    String? dateInvalid,
    String? yearInvalid,
    String? monthInvalid,
    String? dayInvalid,
    String? timeRequired,
    String? timeInvalid,
    String? hourInvalid,
    String? minuteInvalid,
    String? dateTimeInvalid,
    String? dateTimePartsInvalid,
    String? colorInvalid,
    String? decimalInvalid,
    String? integerInvalid,
    String? durationInvalid,
  }) => FollyMessages(
    fieldRequired: fieldRequired ?? this.fieldRequired,
    cepRequired: cepRequired ?? this.cepRequired,
    cestRequired: cestRequired ?? this.cestRequired,
    cnaeRequired: cnaeRequired ?? this.cnaeRequired,
    cnpjRequired: cnpjRequired ?? this.cnpjRequired,
    cpfRequired: cpfRequired ?? this.cpfRequired,
    cpfCnpjRequired: cpfCnpjRequired ?? this.cpfCnpjRequired,
    creditCardCodeRequired:
        creditCardCodeRequired ?? this.creditCardCodeRequired,
    creditCardExpirationRequired:
        creditCardExpirationRequired ?? this.creditCardExpirationRequired,
    creditCardNumberRequired:
        creditCardNumberRequired ?? this.creditCardNumberRequired,
    emailRequired: emailRequired ?? this.emailRequired,
    ipv4Invalid: ipv4Invalid ?? this.ipv4Invalid,
    licencePlateRequired: licencePlateRequired ?? this.licencePlateRequired,
    macAddressRequired: macAddressRequired ?? this.macAddressRequired,
    mobilePhoneRequired: mobilePhoneRequired ?? this.mobilePhoneRequired,
    ncmRequired: ncmRequired ?? this.ncmRequired,
    phoneRequired: phoneRequired ?? this.phoneRequired,
    listAdd: listAdd ?? this.listAdd,
    listDeleteConfirm: listDeleteConfirm ?? this.listDeleteConfirm,
    colorPickerHeading: colorPickerHeading ?? this.colorPickerHeading,
    colorPickerPrimary: colorPickerPrimary ?? this.colorPickerPrimary,
    colorPickerAccent: colorPickerAccent ?? this.colorPickerAccent,
    colorPickerWheel: colorPickerWheel ?? this.colorPickerWheel,
    colorPickerShade: colorPickerShade ?? this.colorPickerShade,
    colorPickerOpacity: colorPickerOpacity ?? this.colorPickerOpacity,
    colorPickerClear: colorPickerClear ?? this.colorPickerClear,
    waiting: waiting ?? this.waiting,
    errorDefault: errorDefault ?? this.errorDefault,
    dialogTitle: dialogTitle ?? this.dialogTitle,
    dialogYes: dialogYes ?? this.dialogYes,
    dialogNo: dialogNo ?? this.dialogNo,
    valueGteZero: valueGteZero ?? this.valueGteZero,
    valueGtZero: valueGtZero ?? this.valueGtZero,
    valueLtZero: valueLtZero ?? this.valueLtZero,
    valueLteZero: valueLteZero ?? this.valueLteZero,
    valueNullOrGteZero: valueNullOrGteZero ?? this.valueNullOrGteZero,
    valueNullOrGtZero: valueNullOrGtZero ?? this.valueNullOrGtZero,
    valueNullOrLtZero: valueNullOrLtZero ?? this.valueNullOrLtZero,
    valueNullOrLteZero: valueNullOrLteZero ?? this.valueNullOrLteZero,
    stringNotEmpty: stringNotEmpty ?? this.stringNotEmpty,
    stringNotBlank: stringNotBlank ?? this.stringNotBlank,
    stringNullNotEmpty: stringNullNotEmpty ?? this.stringNullNotEmpty,
    stringNullNotBlank: stringNullNotBlank ?? this.stringNullNotBlank,
    notNull: notNull ?? this.notNull,
    dateRequired: dateRequired ?? this.dateRequired,
    dateInvalid: dateInvalid ?? this.dateInvalid,
    yearInvalid: yearInvalid ?? this.yearInvalid,
    monthInvalid: monthInvalid ?? this.monthInvalid,
    dayInvalid: dayInvalid ?? this.dayInvalid,
    timeRequired: timeRequired ?? this.timeRequired,
    timeInvalid: timeInvalid ?? this.timeInvalid,
    hourInvalid: hourInvalid ?? this.hourInvalid,
    minuteInvalid: minuteInvalid ?? this.minuteInvalid,
    dateTimeInvalid: dateTimeInvalid ?? this.dateTimeInvalid,
    dateTimePartsInvalid: dateTimePartsInvalid ?? this.dateTimePartsInvalid,
    colorInvalid: colorInvalid ?? this.colorInvalid,
    decimalInvalid: decimalInvalid ?? this.decimalInvalid,
    integerInvalid: integerInvalid ?? this.integerInvalid,
    durationInvalid: durationInvalid ?? this.durationInvalid,
  );

  /// Every message by its name.
  Map<String, String> toMap() => <String, String>{
    'fieldRequired': fieldRequired,
    'cepRequired': cepRequired,
    'cestRequired': cestRequired,
    'cnaeRequired': cnaeRequired,
    'cnpjRequired': cnpjRequired,
    'cpfRequired': cpfRequired,
    'cpfCnpjRequired': cpfCnpjRequired,
    'creditCardCodeRequired': creditCardCodeRequired,
    'creditCardExpirationRequired': creditCardExpirationRequired,
    'creditCardNumberRequired': creditCardNumberRequired,
    'emailRequired': emailRequired,
    'ipv4Invalid': ipv4Invalid,
    'licencePlateRequired': licencePlateRequired,
    'macAddressRequired': macAddressRequired,
    'mobilePhoneRequired': mobilePhoneRequired,
    'ncmRequired': ncmRequired,
    'phoneRequired': phoneRequired,
    'listAdd': listAdd,
    'listDeleteConfirm': listDeleteConfirm,
    'colorPickerHeading': colorPickerHeading,
    'colorPickerPrimary': colorPickerPrimary,
    'colorPickerAccent': colorPickerAccent,
    'colorPickerWheel': colorPickerWheel,
    'colorPickerShade': colorPickerShade,
    'colorPickerOpacity': colorPickerOpacity,
    'colorPickerClear': colorPickerClear,
    'waiting': waiting,
    'errorDefault': errorDefault,
    'dialogTitle': dialogTitle,
    'dialogYes': dialogYes,
    'dialogNo': dialogNo,
    'valueGteZero': valueGteZero,
    'valueGtZero': valueGtZero,
    'valueLtZero': valueLtZero,
    'valueLteZero': valueLteZero,
    'valueNullOrGteZero': valueNullOrGteZero,
    'valueNullOrGtZero': valueNullOrGtZero,
    'valueNullOrLtZero': valueNullOrLtZero,
    'valueNullOrLteZero': valueNullOrLteZero,
    'stringNotEmpty': stringNotEmpty,
    'stringNotBlank': stringNotBlank,
    'stringNullNotEmpty': stringNullNotEmpty,
    'stringNullNotBlank': stringNullNotBlank,
    'notNull': notNull,
    'dateRequired': dateRequired,
    'dateInvalid': dateInvalid,
    'yearInvalid': yearInvalid,
    'monthInvalid': monthInvalid,
    'dayInvalid': dayInvalid,
    'timeRequired': timeRequired,
    'timeInvalid': timeInvalid,
    'hourInvalid': hourInvalid,
    'minuteInvalid': minuteInvalid,
    'dateTimeInvalid': dateTimeInvalid,
    'dateTimePartsInvalid': dateTimePartsInvalid,
    'colorInvalid': colorInvalid,
    'decimalInvalid': decimalInvalid,
    'integerInvalid': integerInvalid,
    'durationInvalid': durationInvalid,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FollyMessages && mapEquals(toMap(), other.toMap());

  @override
  int get hashCode => Object.hashAll(toMap().values);
}

/// Loads [FollyMessages] by the language code of the locale.
///
/// A language without messages keeps [FollyMessages.current]. Every load
/// also sets [FollyMessages.current], so code without a [BuildContext] shows
/// the same language as the widgets, and [Intl.defaultLocale], so dates are
/// parsed and formatted in the language of the app.
class FollyMessagesDelegate extends LocalizationsDelegate<FollyMessages> {
  final Map<String, FollyMessages> messages;

  const FollyMessagesDelegate({
    this.messages = const <String, FollyMessages>{
      'pt': FollyMessages.ptBR,
      'en': FollyMessages.en,
    },
  });

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<FollyMessages> load(Locale locale) {
    final FollyMessages loaded =
        messages[locale.languageCode] ?? FollyMessages.current;

    FollyMessages.current = loaded;
    Intl.defaultLocale = Intl.canonicalizedLocale(locale.toString());

    return SynchronousFuture<FollyMessages>(loaded);
  }

  @override
  bool shouldReload(FollyMessagesDelegate old) =>
      !mapEquals(messages, old.messages);
}
