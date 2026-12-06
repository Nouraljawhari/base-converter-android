const digits = '0123456789ABCDEF';
const bases = {2: 'BIN', 8: 'OCT', 10: 'DEC', 16: 'HEX'};

BigInt toDecimal(String s, int from) {
  BigInt result = BigInt.zero;
  for (int i = 0; i < s.length; i++) {
    int digit = digits.indexOf(s[i]);
    result = result * BigInt.from(from) + BigInt.from(digit);
  }
  return result;
}

String fromDecimal(BigInt n, int to) {
  if (n == BigInt.zero) return '0';
  String result = '';
  BigInt base = BigInt.from(to);
  while (n > BigInt.zero) {
    int remainder = (n % base).toInt();
    result = digits[remainder] + result;
    n = n ~/ base;
  }
  return result;
}

String convert(String s, int from, int to) {
  if (s.isEmpty) return '0';
  return fromDecimal(toDecimal(s, from), to);
}
