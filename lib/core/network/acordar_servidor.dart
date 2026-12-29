import 'package:http/http.dart' as http;
import 'package:chamada_ufam/core/network/api_config.dart';

Future<void> acordarServidor() async {
  try {
    await http
        .get(Uri.parse('${ApiConfig.baseUrl}/auth/me'))
        .timeout(const Duration(seconds: 90));
  } catch (_) {}
}