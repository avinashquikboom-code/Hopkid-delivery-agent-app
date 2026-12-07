import '../constants/app_constants.dart';

/// Rupee amount with Indian digit grouping, e.g. ₹1,48,650.
String money(num value) {
  final negative = value < 0;
  final digits = value.abs().round().toString();
  String grouped;
  if (digits.length <= 3) {
    grouped = digits;
  } else {
    final head = digits.substring(0, digits.length - 3);
    final tail = digits.substring(digits.length - 3);
    final parts = <String>[];
    for (var end = head.length; end > 0; end -= 2) {
      parts.insert(0, head.substring(end - 2 < 0 ? 0 : end - 2, end));
    }
    grouped = '${parts.join(',')},$tail';
  }
  return '${negative ? '-' : ''}${AppConstants.currencySymbol}$grouped';
}
