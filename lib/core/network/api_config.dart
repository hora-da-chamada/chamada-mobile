import 'package:flutter/foundation.dart';

class ApiConfig {
  static const String _configuredUrl =
      String.fromEnvironment('API_BASE_URL');

  static const String _renderUrl = 'https://chamada-api-dh5w.onrender.com';

  static String get baseUrl {
    if (_configuredUrl.isNotEmpty) {
      return _configuredUrl;
    }

    if (kIsWeb) {
      return _renderUrl;
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return _renderUrl;
    }

    return _renderUrl;
  }
}