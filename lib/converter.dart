const digits = '0123456789ABCDEF';
const bases = {2: 'BIN', 8: 'OCT', 10: 'DEC', 16: 'HEX'};

String convert(String s, int from, int to) => s.isEmpty
    ? '0'
    : BigInt.parse(s, radix: from).toRadixString(to).toUpperCase();