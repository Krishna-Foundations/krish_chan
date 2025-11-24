import 'package:flutter/material.dart';

class PeerInfoPage extends StatelessWidget {
  const PeerInfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Peer Info")),
      body: const Center(child: Text("Peer Info Page")),
    );
  }
}
