import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/services/signaling_service.dart';

class SettingsPanel extends StatefulWidget {
  const SettingsPanel({super.key});

  @override
  State<SettingsPanel> createState() => _SettingsPanelState();
}

class _SettingsPanelState extends State<SettingsPanel> {
  bool darkMode = false;
  int pingMs = 0;
  int maxPeers = 5;

  final signaling = SignalingService.instance;

  // ----------------------- PING TEST -----------------------
  Future<void> runPingTest() async {
    final sw = Stopwatch()..start();

    // send dummy ping
    signaling.send({"type": "ping_test"});

    // Wait 300ms (fake response)
    await Future.delayed(const Duration(milliseconds: 300));

    sw.stop();
    setState(() => pingMs = sw.elapsedMilliseconds);
  }

  // ----------------------- THEME TOGGLE -----------------------
  void toggleTheme() {
    setState(() => darkMode = !darkMode);
  }

  // ----------------------- UI -----------------------
  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: const Color(0xFF101010),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              color: Colors.blueGrey[900],
              child: const Text(
                "Settings",
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold),
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(15),
                children: [
                  // --------------------- THEME ---------------------
                  SwitchListTile(
                    value: darkMode,
                    activeColor: Colors.blue,
                    title: const Text("Dark Mode",
                        style: TextStyle(color: Colors.white)),
                    onChanged: (_) => toggleTheme(),
                  ),

                  const SizedBox(height: 20),

                  // --------------------- PING TEST ---------------------
                  ListTile(
                    title: const Text("Ping Test",
                        style: TextStyle(color: Colors.white)),
                    subtitle: Text("Current: ${pingMs}ms",
                        style: const TextStyle(color: Colors.grey)),
                    trailing: ElevatedButton(
                      onPressed: runPingTest,
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue),
                      child: const Text("Test"),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // --------------------- MAX PEERS ---------------------
                  ListTile(
                    title: const Text("Max Peer Limit",
                        style: TextStyle(color: Colors.white)),
                    subtitle: Text("Current: $maxPeers peers",
                        style: const TextStyle(color: Colors.grey)),
                    trailing: DropdownButton<int>(
                      value: maxPeers,
                      dropdownColor: Colors.grey[900],
                      style: const TextStyle(color: Colors.white),
                      items: [2, 3, 4, 5, 6, 8]
                          .map((e) => DropdownMenuItem(
                                value: e,
                                child: Text("$e"),
                              ))
                          .toList(),
                      onChanged: (v) {
                        setState(() => maxPeers = v!);
                      },
                    ),
                  ),

                  const Divider(color: Colors.white24, height: 30),

                  // --------------------- ACCOUNT ---------------------
                  ListTile(
                    title: const Text("Account",
                        style: TextStyle(color: Colors.white)),
                    subtitle: const Text("Login & profile (coming soon)",
                        style: TextStyle(color: Colors.grey)),
                    leading:
                        const Icon(Icons.person, color: Colors.white70),
                  ),

                  const SizedBox(height: 20),

                  ListTile(
                    title: const Text("Version",
                        style: TextStyle(color: Colors.white)),
                    subtitle: const Text("v1.0.0",
                        style: TextStyle(color: Colors.grey)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
