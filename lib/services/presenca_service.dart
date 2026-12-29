import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:chamada_ufam/core/network/api_config.dart';
import 'package:chamada_ufam/core/network/api_exception.dart';

class PresencaService {
  Future<void> registrarPresenca(String sessaoId, String? pin, String? token) async {
    final r = await enviar(() => http.post(
          Uri.parse('${ApiConfig.baseUrl}/presencas'),
          headers: {
            'Content-Type': 'application/json',
            if (token != null) 'Authorization': 'Bearer $token',
          },
          body: jsonEncode({'sessaoId': sessaoId, 'codigoAcesso': pin}),
        ));
    validarResposta(r, 'Falha ao registrar presença.');
  }
}