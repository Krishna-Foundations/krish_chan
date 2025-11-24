import 'package:flutter/foundation.dart';

class ApiConfig {
  static const String _localApi = "http://172.21.246.75:3000/api";
  static const String _localWs = "ws://172.21.246.75:3000";

  static const String _prodApi = "https://krish-chan-backend.onrender.com/api";
  static const String _prodWs = "wss://krish-chan-backend.onrender.com";

  static String get apiBase => kDebugMode ? _localApi : _prodApi;
  static String get wsBase => kDebugMode ? _localWs : _prodWs;
}
