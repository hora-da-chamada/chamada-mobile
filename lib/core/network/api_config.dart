import 'dart:io';
import 'package:flutter/foundation.dart';

class ApiConfig {
  // Altere para 'true' quando for gerar o APK/App Bundle final
  static const bool isProduction = false;

  static String get baseUrl {
    if (isProduction) {
      // OBRIGATÓRIO: substituir pelo domínio real, com HTTPS
      return 'https://api.chamada.ufam.edu.br';
    }

    // Desenvolvimento
    if (kIsWeb) {
      return 'http://localhost:8080';
    } else if (Platform.isAndroid) {
      return 'http://10.0.2.2:8080'; // o emulador enxerga o PC por esse endereço
    } else {
      return 'http://localhost:8080';
    }
  }
}