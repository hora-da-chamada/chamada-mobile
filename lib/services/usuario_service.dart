import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:chamada_ufam/core/network/api_config.dart';
import 'package:chamada_ufam/core/network/api_exception.dart';
import 'package:chamada_ufam/models/usuario_model.dart';

class UsuarioService {
  Map<String, String> _cab([String? token]) => {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Future<Usuario> login(String email, String senha) async {
    final r = await enviar(() => http.post(
          Uri.parse('${ApiConfig.baseUrl}/auth/login'),
          headers: _cab(),
          body: jsonEncode({'email': email, 'senha': senha}),
        ));
    if (r.statusCode != 200) {
      throw ApiException(mensagemDoErro(r, 'Falha ao autenticar (código ${r.statusCode}).'));
    }
    try {
      final data = decodificar(r) as Map<String, dynamic>;
      final usuario = Map<String, dynamic>.from(data['usuario'] as Map);
      return Usuario.fromJson(usuario).comToken(data['token'].toString());
    } catch (_) {
      throw ApiException('Resposta inválida do servidor ao fazer login.');
    }
  }

  Future<void> cadastrar({
    required String nome,
    required String email,
    required String matricula,
    required String senha,
    String? tokenProfessor,
  }) async {
    final rota = tokenProfessor == null ? '/usuarios' : '/usuarios/professores';
final r = await enviar(() => http.post(
      Uri.parse('${ApiConfig.baseUrl}$rota'),
      headers: _cab(tokenProfessor),
          body: jsonEncode({
            'nome': nome,
            'email': email,
            'matricula': matricula,
            'senha': senha,
          }),
        ));
    if (r.statusCode != 200 && r.statusCode != 201) {
      throw ApiException(
          mensagemDoErro(r, 'Não foi possível criar a conta (código ${r.statusCode}).'));
    }
  }

  Future<Usuario> buscarUsuarioAtual(String token) async {
    final r = await enviar(() => http.get(
          Uri.parse('${ApiConfig.baseUrl}/auth/me'),
          headers: _cab(token),
        ));
    validarResposta(r, 'Erro ao validar a sessão (código ${r.statusCode}).');
    final data = Map<String, dynamic>.from(decodificar(r) as Map);
    return Usuario.fromJson(data).comToken(token);
  }
}