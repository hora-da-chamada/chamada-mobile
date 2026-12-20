import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

class SessaoExpiradaException implements Exception {
  @override
  String toString() => 'Sessão expirada. Faça login novamente.';
}

class ApiException implements Exception {
  final String mensagem;
  ApiException(this.mensagem);
  @override
  String toString() => mensagem;
}


dynamic decodificar(http.Response r) => jsonDecode(utf8.decode(r.bodyBytes));

String mensagemDoErro(http.Response r, String padrao) {
  try {
    final dados = decodificar(r);
    if (dados is Map && dados['erro'] is String) return dados['erro'];
  } catch (_) {}
  return padrao;
}

void validarResposta(http.Response r, String padrao) {
  if (r.statusCode >= 200 && r.statusCode < 300) return;
  if (r.statusCode == 401) throw SessaoExpiradaException();
  throw ApiException(mensagemDoErro(r, padrao));
}

Future<http.Response> enviar(Future<http.Response> Function() chamada) async {
  try {
    return await chamada().timeout(const Duration(seconds: 10));
  } on TimeoutException {
    throw ApiException('O servidor demorou para responder. Tente novamente.');
  } on http.ClientException {
    throw ApiException('Não foi possível conectar ao servidor. Verifique a internet.');
  }
}