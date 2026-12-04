import 'package:intl/intl.dart';

class AppUtils {
  static final _currency = NumberFormat.currency(locale: 'es_CO', symbol: '\$', decimalDigits: 0);
  static final _number = NumberFormat('#,##0.##', 'es_CO');
  static final _dateDisplay = DateFormat('dd/MM/yyyy', 'es');

  static String formatCurrency(double amount) => _currency.format(amount);
  static String formatNumber(double n) => _number.format(n);
  static String formatDate(String isoDate) {
    try {
      return _dateDisplay.format(DateTime.parse(isoDate));
    } catch (_) {
      return isoDate;
    }
  }

  static String nowIso() => DateTime.now().toIso8601String();

  static String diasDesde(String isoDate) {
    try {
      final d = DateTime.parse(isoDate);
      final diff = DateTime.now().difference(d).inDays;
      if (diff == 0) return 'Hoy';
      if (diff == 1) return 'Ayer';
      return 'Hace $diff días';
    } catch (_) {
      return '';
    }
  }
}
