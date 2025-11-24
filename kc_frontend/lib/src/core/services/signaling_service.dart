import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../../config/api_config.dart';


class SignalingService {
  SignalingService._();
  static final SignalingService instance = SignalingService._();

  WebSocketChannel? _channel;
  final _listeners = <Function(Map<String, dynamic>)>[];

  static const String baseUrl = ApiConfig.wsBase;

  bool get isConnected => _channel != null;

  Future<void> connect() async {
    if (_channel != null) return;

    try {
      _channel = WebSocketChannel.connect(Uri.parse(baseUrl));

      _channel!.stream.listen((raw) {
        try {
          final data = jsonDecode(raw);
          for (var fn in _listeners) fn(data);
        } catch (_) {}
      }, onDone: () => _channel = null);
    } catch (e) {
      _channel = null;
    }
  }

  void addListener(Function(Map<String, dynamic>) fn) {
    _listeners.add(fn);
  }

  void removeListener(Function(Map<String, dynamic>) fn) {
    _listeners.remove(fn);
  }

  void send(Map<String, dynamic> data) {
    if (_channel == null) return;
    _channel!.sink.add(jsonEncode(data));
  }

  void close() {
    _channel?.sink.close();
    _channel = null;
    _listeners.clear();
  }
}
