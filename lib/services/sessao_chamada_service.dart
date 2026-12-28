import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:chamada_ufam/core/network/api_config.dart';
import 'package:chamada_ufam/core/network/api_exception.dart';
import 'package:chamada_ufam/models/sessao_chamada_model.dart';
import 'package:chamada_ufam/models/presenca_model.dart';

class SessaoChamadaService {
  Map<String, String> _cab(String? token) => {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  List<T> _lerPagina<T>(http.Response r, T Function(dynamic) converter) {
    final dados = decodificar(r);
    return (dados['content'] as List).map(converter).toList();
  }

  Future<List<SessaoChamada>> listarSessoesAtivas(String? token) async {
    final r = await enviar(() => http.get(
          Uri.parse('${ApiConfig.baseUrl}/sessoes/ativas'),
          headers: _cab(token),
        ));
    validarResposta(r, 'Erro ao carregar as chamadas (código ${r.statusCode}).');
    return _lerPagina(r, (e) => SessaoChamada.fromJson(e));
  }

  Future<List<SessaoChamada>> listarMinhasSessoes(String? token) async {
    final r = await enviar(() => http.get(
          Uri.parse('${ApiConfig.baseUrl}/sessoes/minhas'),
          headers: _cab(token),
        ));
    validarResposta(r, 'Erro ao carregar suas chamadas (código ${r.statusCode}).');
    return _lerPagina(r, (e) => SessaoChamada.fromJson(e));
  }

  Future<SessaoChamada> abrirSessao(String nomeDisciplina, String? token) async {
    final r = await enviar(() => http.post(
          Uri.parse('${ApiConfig.baseUrl}/sessoes'),
          headers: _cab(token),
          body: jsonEncode({'nomeDisciplina': nomeDisciplina}),
        ));
    validarResposta(r, 'Não foi possível abrir a chamada.');
    return SessaoChamada.fromJson(decodificar(r));
  }

  Future<void> encerrarSessao(String sessaoId, String? token) async {
    final r = await enviar(() => http.put(
          Uri.parse('${ApiConfig.baseUrl}/sessoes/$sessaoId/encerrar'),
          headers: _cab(token),
        ));
    validarResposta(r, 'Não foi possível encerrar a chamada.');
  }

  Future<List<Presenca>> listarPresencas(String sessaoId, String? token) async {
    final r = await enviar(() => http.get(
          Uri.parse('${ApiConfig.baseUrl}/sessoes/$sessaoId/presencas?size=200'),
          headers: _cab(token),
        ));
    validarResposta(r, 'Não foi possível carregar os presentes.');
    return _lerPagina(r, (e) => Presenca.fromJson(e));
  }

  Future<List<SessaoChamada>> listarHistorico(String? token) async {
  final r = await enviar(() => http.get(
        Uri.parse('${ApiConfig.baseUrl}/sessoes/historico?size=100'),
        headers: _cab(token),
      ));
  validarResposta(r, 'Não foi possível carregar o histórico.');
  return _lerPagina(r, (e) => SessaoChamada.fromJson(e));
}
}