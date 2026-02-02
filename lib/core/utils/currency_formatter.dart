import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

// Formatter untuk input nominal dengan pemisah ribuan (titik).
class ThousandsSeparatorFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;

    final number = int.tryParse(newValue.text.replaceAll('.', ''));
    if (number == null) return oldValue;

    final formatter = NumberFormat('#,###', 'id_ID');
    final newText = formatter.format(number);

    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}

// Format angka ke format mata uang Indonesia.
String formatCurrency(num amount) {
  return NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  ).format(amount);
}

// Format angka ke format mata uang singkat.
String formatShortCurrency(int amount) {
  if (amount >= 1000000) {
    return 'Rp ${(amount / 1000000).toStringAsFixed(1)}jt';
  } else if (amount >= 1000) {
    return 'Rp ${(amount / 1000).toStringAsFixed(0)}rb';
  }
  return 'Rp $amount';
}

// Parse string dengan format ribuan ke integer.
int? parseCurrencyString(String text) {
  return int.tryParse(text.replaceAll('.', ''));
}
