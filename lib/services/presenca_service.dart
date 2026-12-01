import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:chamada_ufam/core/network/api_config.dart';
import 'package:chamada_ufam/core/network/api_response.dart';

class PresencaService {
  Future<void> registrarPresenca(String sessaoId, String? pin, String? token) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/presencas');

    try {
      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              if (token != null) 'Authorization': 'Bearer $token',
            },
            body: jsonEncode({'sessaoId': sessaoId, 'codigoAcesso': pin}),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200 || response.statusCode == 201) return;

      if (response.statusCode == 401) {
        throw Exception('SESSAO_EXPIRADA');
      }

      
      throw Exception(mensagemDeErro(response, 'Falha ao registar presença.'));
    } on TimeoutException {
      throw Exception('O servidor demorou muito a responder. Tente novamente.');
    } on http.ClientException {
      throw Exception('Não foi possível conectar ao servidor.');
    }
  }
}