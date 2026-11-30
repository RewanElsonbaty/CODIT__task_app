import 'package:intl/intl.dart';

/// Extension لتحويل القروش إلى جنيهات مصرية
extension PiastresExtension on int {
  /// تحويل القروش إلى جنيهات مصرية مع التنسيق
  String toEGP() {
    final pounds = this / 100.0; // 1 جنيه = 100 قرش
    final formatter = NumberFormat.currency(
      locale: 'ar_EG',
      symbol: 'ج.م',
      decimalDigits: 2,
    );
    return formatter.format(pounds);
  }

  /// تحويل القروش إلى جنيهات (رقم)
  double toPounds() {
    return this / 100.0;
  }
}

/// Extension لتحويل الجنيهات إلى قروش
extension PoundsExtension on double {
  /// تحويل الجنيهات إلى قروش
  int toPiastres() {
    return (this * 100).round();
  }

  /// تنسيق كجنيهات مصرية
  String toEGP() {
    final formatter = NumberFormat.currency(
      locale: 'ar_EG',
      symbol: 'ج.م',
      decimalDigits: 2,
    );
    return formatter.format(this);
  }
}
