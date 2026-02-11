import 'package:intl/intl.dart';

class Formatters {
  static final _priceFormat = NumberFormat('#,###', 'fr_FR');

  /// Format prix en FCFA : 25 000 FCFA
  static String price(int amount) {
    return '${_priceFormat.format(amount)} FCFA';
  }

  /// Format prix court : 25k
  static String priceShort(int amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M';
    }
    if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(0)}k';
    }
    return amount.toString();
  }

  /// Format date : 12 jan. 2025
  static String date(DateTime date) {
    return DateFormat('d MMM yyyy', 'fr_FR').format(date);
  }

  /// Format countdown : 2h 30min
  static String countdown(Duration duration) {
    if (duration.isNegative) return 'Expiré';
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    if (hours > 24) {
      return '${duration.inDays}j ${hours.remainder(24)}h';
    }
    if (hours > 0) {
      return '${hours}h ${minutes}min';
    }
    return '${minutes}min';
  }

  /// Format discount : -30%
  static String discount(int percent) {
    return '-$percent%';
  }
}
