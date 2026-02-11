import '../config/constants.dart';

class PhoneValidator {
  /// Normalise un numéro ivoirien vers le format 2250XXXXXXXXX
  static String normalize(String phone) {
    String cleaned = phone.replaceAll(RegExp(r'[\s\-\(\)\+]'), '');

    // Si commence par 00225, enlever le 00
    if (cleaned.startsWith('00225')) {
      cleaned = cleaned.substring(2);
    }
    // Si ne commence pas par 225, ajouter
    if (!cleaned.startsWith('225')) {
      cleaned = '225$cleaned';
    }
    // S'assurer du 0 après 225
    if (cleaned.startsWith('225') && !cleaned.startsWith('2250')) {
      cleaned = '2250${cleaned.substring(3)}';
    }

    return cleaned;
  }

  /// Convertit un téléphone en email fictif pour Supabase Auth
  static String toEmail(String phone) {
    final normalized = normalize(phone);
    return '$normalized@${AppConstants.emailDomain}';
  }

  /// Valide un numéro ivoirien (10 chiffres après 225)
  static bool isValid(String phone) {
    final normalized = normalize(phone);
    return RegExp(r'^2250[1-9]\d{8}$').hasMatch(normalized);
  }

  /// Format d'affichage : +225 07 00 00 00 00
  static String format(String phone) {
    final normalized = normalize(phone);
    if (normalized.length != 13) return phone;
    final local = normalized.substring(3); // 0XXXXXXXXX
    return '+225 ${local.substring(0, 2)} ${local.substring(2, 4)} ${local.substring(4, 6)} ${local.substring(6, 8)} ${local.substring(8)}';
  }
}
