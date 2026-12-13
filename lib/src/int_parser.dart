/// Like `int.tryParse`, but null when the number does not fit in 64 bits or an
/// [int] cannot hold it exactly.
///
/// On the web `int.tryParse` rounds a number too large for a double to keep
/// every digit, instead of returning null.
int? tryParseInt(String text) {
  final BigInt? number = BigInt.tryParse(text);

  return number != null && number.bitLength <= 63 && number.isValidInt
      ? number.toInt()
      : null;
}
