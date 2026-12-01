import 'dart:convert';
import 'package:http/http.dart' as http;

dynamic jsonDaResposta(http.Response response) =>
    jsonDecode(utf8.decode(response.bodyBytes));

String mensagemDeErro(http.Response response, String padrao) {
  try {
    final data = jsonDaResposta(response);
    if (data is Map && data['erro'] is String) return data['erro'] as String;
  } catch (_) {}
  return padrao;
}