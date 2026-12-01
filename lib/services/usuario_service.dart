import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:chamada_ufam/core/network/api_config.dart';
import 'package:chamada_ufam/core/network/api_response.dart';
import 'package:chamada_ufam/models/usuario_model.dart';

class UsuarioService {
  Future<Usuario> login(String email, String senha) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/auth/login');

    try {
      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'senha': senha}),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        try {
          final data = jsonDaResposta(response) as Map<String, dynamic>;
          final usuario = Map<String, dynamic>.from(data['usuario'] as Map);
          usuario['token'] = data['token'];
          return Usuario.fromJson(usuario);
        } catch (_) {
          throw Exception('Resposta inválida do servidor ao fazer login.');
        }
      }

      throw Exception(mensagemDeErro(
          response, 'Falha ao autenticar (Código: ${response.statusCode}).'));
    } on TimeoutException {
      throw Exception('O servidor demorou muito a responder. Verifique a sua ligação.');
    } on http.ClientException {
      throw Exception('Não foi possível conectar ao servidor.');
    }
  }
}