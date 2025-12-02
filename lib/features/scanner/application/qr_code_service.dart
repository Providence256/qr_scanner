import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

class QRCodeService {
  // Clé secrète pour signer les QR codes
  static const String _secretKey = 'MY_SECRET_APP_KEY_2024';
  static const String _prefix = 'MYAPP';

  // Générer un QR code valide
  static String generateValidQRCode({String? customData}) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = Random().nextInt(999999).toString().padLeft(6, '0');
    final data = customData ?? 'USER_$random';

    // Format: MYAPP|data|timestamp|signature
    final payload = '$_prefix|$data|$timestamp';
    final signature = _generateSignature(payload);

    return '$payload|$signature';
  }

  // Valider un QR code
  static bool validateQRCode(String qrCode) {
    try {
      final parts = qrCode.split('|');

      // Vérifier le format
      if (parts.length != 4) return false;

      // Vérifier le préfixe
      if (parts[0] != _prefix) return false;

      // Vérifier la signature
      final payload = '${parts[0]}|${parts[1]}|${parts[2]}';
      final expectedSignature = _generateSignature(payload);

      if (parts[3] != expectedSignature) return false;

      // Vérifier que le QR code n'est pas trop ancien (optionnel, 24h ici)
      final timestamp = int.tryParse(parts[2]);
      if (timestamp == null) return false;

      final now = DateTime.now().millisecondsSinceEpoch;
      final age = now - timestamp;
      final maxAge = 24 * 60 * 60 * 1000; // 24 heures

      if (age > maxAge || age < 0) return false;

      return true;
    } catch (e) {
      return false;
    }
  }

  // Générer une signature HMAC
  static String _generateSignature(String payload) {
    final key = utf8.encode(_secretKey);
    final bytes = utf8.encode(payload);
    final hmac = Hmac(sha256, key);
    final digest = hmac.convert(bytes);
    return digest.toString().substring(0, 16);
  }

  // Extraire les données du QR code
  static Map<String, String> extractData(String qrCode) {
    try {
      final parts = qrCode.split('|');
      if (parts.length >= 3) {
        return {
          'prefix': parts[0],
          'data': parts[1],
          'timestamp': parts[2],
          'signature': parts.length > 3 ? parts[3] : '',
        };
      }
    } catch (e) {
      // Ignore
    }
    return {};
  }
}
