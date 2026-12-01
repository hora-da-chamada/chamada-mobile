import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:chamada_ufam/core/network/api_config.dart';
import 'package:chamada_ufam/core/network/api_response.dart';
import 'package:chamada_ufam/models/sessao_chamada_model.dart';

class SessaoChamadaService {
  Future<List<SessaoChamada>> listarSessoesAtivas(String? token) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/sessoes/ativas');

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        try {
          final data = jsonDaResposta(response) as Map<String, dynamic>;
          final lista = data['content'] as List<dynamic>;
          return lista
              .map((item) => SessaoChamada.fromJson(item as Map<String, dynamic>))
              .toList();
        } catch (_) {
          throw Exception('Erro ao processar os dados recebidos do servidor.');
        }
      }

      if (response.statusCode == 401) {
        throw Exception('SESSAO_EXPIRADA');
      }

      throw Exception(mensagemDeErro(
          response, 'Erro ao carregar sessões (Código: ${response.statusCode}).'));
    } on TimeoutException {
      throw Exception('O servidor demorou muito a responder. Verifique a sua ligação à internet.');
    } on http.ClientException {
      throw Exception('Não foi possível conectar ao servidor.');
    }
  }
}