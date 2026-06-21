import 'package:flutter/foundation.dart';

class ApiConfig {
  static const String _webBaseUrl = 'http://localhost:3000';
  static const String _androidBaseUrl = 'http://10.0.2.2:3000';

  static String get baseUrl {
    if (kIsWeb) return _webBaseUrl;
    return _androidBaseUrl;
  }
}
