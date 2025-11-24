import 'package:flutter/material.dart';
import 'app.dart';
import '../src/core/services/signaling_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SignalingService.instance.connect();
  runApp(const MyApp());
}
