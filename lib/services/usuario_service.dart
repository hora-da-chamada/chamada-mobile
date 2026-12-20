
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:chamada_ufam/core/network/api_config.dart';
import 'package:chamada_ufam/models/usuario_model.dart';

class UsuarioService {
  Future<Usuario> login(String email, String senha) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/auth/login');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'senha': senha,
        }),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        try {
          final Map<String, dynamic> data =
              jsonDecode(response.body);

          final String token = data['token'].toString();

          final Map<String, dynamic> usuarioJson =
              Map<String, dynamic>.from(data['usuario']);

          return Usuario.fromJson(usuarioJson).comToken(token);
        } catch (e) {
          throw Exception(
            'Resposta inválida do servidor ao fazer login.',
          );
        }
      } else {
        String mensagemErro =
            'Falha ao autenticar (Código: ${response.statusCode}).';

        try {
          final errorData = jsonDecode(response.body);
          mensagemErro =
              errorData['message']?.toString() ?? mensagemErro;
        } catch (_) {}

        throw Exception(mensagemErro);
      }
    } on TimeoutException {
      throw Exception(
        'O servidor demorou muito a responder. Verifique a sua ligação.',
      );
    } catch (e) {
      rethrow;
    }
  }
}
