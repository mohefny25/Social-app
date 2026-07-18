String decimalToHex(int decimal) {
  if (decimal == 0) return '0';

  String hex = '';
  int current = decimal;

  while (current > 0) {
    int remainder = current % 16;

    // تحويل الباقي إلى رمز ستة عشري
    String hexDigit;
    if (remainder < 10) {
      hexDigit = remainder.toString();
    } else {
      hexDigit = String.fromCharCode(65 + (remainder - 10)); // A-F
    }

    hex = hexDigit + hex; // إضافة من اليسار
    current = current ~/ 16;
  }

  return '0x$hex';
}