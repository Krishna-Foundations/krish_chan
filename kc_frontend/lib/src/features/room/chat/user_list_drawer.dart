
import 'package:flutter/material.dart';
import '../../../core/services/signaling_service.dart';

class UserListDrawer extends StatefulWidget {
  final String roomCode;

  const UserListDrawer({super.key, required this.roomCode});

  @override
  State<UserListDrawer> createState() => _UserListDrawerState();
}

class _UserListDrawerState extends State<UserListDrawer> {
  final signaling = SignalingService.instance;

  List<Map<String, dynamic>> users = [];
  late Function(Map<String, dynamic>) socketListener;

  @override
  void initState() {
    super.initState();

    socketListener = (data) {
      if (data["roomCode"] != widget.roomCode) return;

      // Update list when server sends peer update
      if (data["type"] == "peer_list_update") {
        setState(() {
          users = List<Map<String, dynamic>>.from(data["peers"]);
        });
      }

      // Show JOIN popup
      if (data["type"] == "user_joined") {
        _showToast("${data['name']} joined");
      }

      // Show LEAVE popup
      if (data["type"] == "user_left") {
        _showToast("${data['name']} left");
      }
    };

    signaling.addListener(socketListener);
  }

  void _showToast(String text) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    signaling.removeListener(socketListener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: const Color(0xFF121212),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              color: Colors.blueGrey[900],
              child: const Text(
                "Connected Users",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            // USER LIST
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(10),
                itemCount: users.length,
                itemBuilder: (_, i) {
                  final user = users[i];
                  final isHost = user["role"] == "host";

                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.grey[850],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.blueGrey,
                          child: Text(
                            user["name"][0].toUpperCase(),
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: Text(
                            user["name"],
                            style: const TextStyle(
                                fontSize: 17, color: Colors.white),
                          ),
                        ),

                        if (isHost)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.orange[700],
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              "HOST",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold),
                            ),
                          )
                        else
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.blue[700],
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              "PEER",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
