/// Like `int.tryParse`, but null when the number does not fit in 64 bits or an
/// [int] cannot hold it exactly.
///
/// On the web `int.tryParse` rounds a number too large for a double to keep
/// every digit, instead of returning null.
int? tryParseInt(String text) {
  final BigInt? number = BigInt.tryParse(text);

  return number == null ? null : tryToInt(number);
}

/// [number] as an [int], or null on the same conditions as [tryParseInt].
int? tryToInt(BigInt number) =>
    number.bitLength <= 63 && number.isValidInt ? number.toInt() : null;
