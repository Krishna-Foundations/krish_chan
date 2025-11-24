
import 'package:flutter/material.dart';
import '../../../../core/services/signaling_service.dart';

class PeerEnterPage extends StatefulWidget {
  const PeerEnterPage({super.key});

  @override
  State<PeerEnterPage> createState() => _PeerEnterPageState();
}

class _PeerEnterPageState extends State<PeerEnterPage> {
  final signaling = SignalingService.instance;

  late Function(Map<String, dynamic>) messageListener;

  final TextEditingController codeController = TextEditingController();
  final TextEditingController nameController = TextEditingController();

  bool isLoading = false;
  String? errorMsg;

  Future<void> validateRoom() async {
    final roomCode = codeController.text.trim().toLowerCase();
    final userName = nameController.text.trim().isEmpty
        ? "Guest${DateTime.now().millisecondsSinceEpoch % 1000}"
        : nameController.text.trim();

    if (roomCode.length != 6) {
      setState(() => errorMsg = "Room code must be 6 characters");
      return;
    }

    setState(() {
      isLoading = true;
      errorMsg = null;
    });

    await signaling.connect(); // Connect once globally

    final peerID = "peer_${DateTime.now().millisecondsSinceEpoch}";

    // ---------------- LISTENER ----------------
    messageListener = (data) {
      print("📡 PEER ENTER RECEIVED → $data");

      if (data["type"] == "room_valid") {
        signaling.removeListener(messageListener);

        // NAVIGATE TO MATCH PAGE
        Navigator.pushNamed(
          context,
          "/peer-match",
          arguments: {
            "roomCode": roomCode,
            "name": userName,
            "peerId": peerID,
          },
        );
      }

      if (data["type"] == "room_invalid") {
        signaling.removeListener(messageListener);

        setState(() {
          isLoading = false;
          errorMsg = "Invalid Room ID";
        });
      }
    };

    signaling.addListener(messageListener);

    // ---------------- SEND REQUEST ----------------
    signaling.send({
      "type": "check_room",
      "roomCode": roomCode,
    });
  }

  @override
  void dispose() {
    if (signaling.isConnected) {
      signaling.removeListener(messageListener);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: const Text("Join Room", style: TextStyle(color: Colors.black)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Enter Room Code",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),

            TextField(
              controller: codeController,
              maxLength: 6,
              decoration: InputDecoration(
                hintText: "abc123",
                errorText: errorMsg,
              ),
              onChanged: (_) => setState(() => errorMsg = null),
            ),

            const SizedBox(height: 20),

            const Text("Your Name",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

            TextField(
              controller: nameController,
              decoration: const InputDecoration(hintText: "Optional"),
            ),

            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : validateRoom,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                  backgroundColor: Colors.green,
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Join Room",
                        style: TextStyle(color: Colors.white),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
