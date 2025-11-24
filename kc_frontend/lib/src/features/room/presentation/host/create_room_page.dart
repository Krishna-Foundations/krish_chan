
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/services/signaling_service.dart';

class CreateRoomPage extends StatefulWidget {
  const CreateRoomPage({super.key});

  @override
  State<CreateRoomPage> createState() => _CreateRoomPageState();
}

class _CreateRoomPageState extends State<CreateRoomPage> {
  final signaling = SignalingService.instance;

  late Function(Map<String, dynamic>) messageListener;

  String roomCode = "";
  bool isConnecting = true;
  bool popupShown = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _createRoom();
  }

  // ---------------- CONNECT & CREATE ROOM ----------------
  Future<void> _createRoom() async {
    try {
      await signaling.connect();

      roomCode = _generateRoomCode();

      signaling.send({
        "type": "host_created",
        "roomCode": roomCode,
      });

      // LISTENER
      messageListener = (data) {
        if (data["type"] == "room_ready") {
          setState(() {
            isConnecting = false;
            roomCode = data["roomCode"];
          });

          _showPopupOnce();
        }
      };

      signaling.addListener(messageListener);

    } catch (e) {
      setState(() {
        isConnecting = false;
        errorMessage = "Failed to connect: $e";
      });
    }
  }

  // ---------------- RANDOM ROOM CODE ----------------
  String _generateRoomCode() {
    const chars = "abcdefghijklmnopqrstuvwxyz0123456789";
    final rand = Random();
    return List.generate(6, (_) => chars[rand.nextInt(chars.length)]).join();
  }

  // ---------------- POPUP ONLY ONCE ----------------
  void _showPopupOnce() {
    if (popupShown || !mounted) return;
    popupShown = true;

    Future.delayed(const Duration(milliseconds: 150), () {
      _showRoomPopup(context);
    });
  }

  // ---------------- POPUP UI ----------------
  void _showRoomPopup(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset("assets/images/share.png", height: 120),
              const SizedBox(height: 15),

              const Text(
                "Room Created!",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),
              const Text(
                "Share this code with friends to join:",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),

              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        roomCode,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    IconButton(
                      icon: const Icon(Icons.copy),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: roomCode));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Copied!")),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(
                      context,
                      "/host-wait",
                      arguments: {"roomCode": roomCode},
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "Go to Waiting Room",
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- CLEANUP ----------------
  @override
  void dispose() {
    signaling.removeListener(messageListener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isConnecting) ...[
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                const Text(
                  "Creating your room...",
                  style: TextStyle(fontSize: 16),
                ),
              ],

              if (errorMessage != null) ...[
                const Icon(Icons.error, color: Colors.red, size: 40),
                const SizedBox(height: 16),

                Text(
                  errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14, color: Colors.red),
                ),

                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      errorMessage = null;
                      isConnecting = true;
                    });
                    _createRoom();
                  },
                  child: const Text("Retry"),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
