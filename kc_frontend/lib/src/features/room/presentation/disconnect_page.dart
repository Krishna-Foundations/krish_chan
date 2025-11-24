import 'package:flutter/material.dart';

class DisconnectPage extends StatelessWidget {
  const DisconnectPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Disconnected")),
      body: const Center(child: Text("Disconnected Page")),
    );
  }
}
