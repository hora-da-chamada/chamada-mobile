import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:chamada_ufam/models/usuario_model.dart';

class SessionService {
  static const String _userKey = 'logged_user';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<void> saveUser(Usuario usuario) async {
    await _storage.write(key: _userKey, value: jsonEncode(usuario.toJson()));
  }

  Future<Usuario?> getUser() async {
    final userString = await _storage.read(key: _userKey);
    if (userString == null) return null;
    return Usuario.fromJson(jsonDecode(userString) as Map<String, dynamic>);
  }

  Future<void> clearSession() async {
    await _storage.delete(key: _userKey);
  }
}