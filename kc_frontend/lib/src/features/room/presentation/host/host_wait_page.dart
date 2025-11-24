import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../../../../core/services/signaling_service.dart';

class HostWaitPage extends StatefulWidget {
  const HostWaitPage({super.key});

  @override
  State<HostWaitPage> createState() => _HostWaitPageState();
}

class _HostWaitPageState extends State<HostWaitPage> {
  final signaling = SignalingService.instance;

  late Function(Map<String, dynamic>) messageListener;

  String roomCode = "";
  List peers = [];
  Map<String, bool> peerMatchStatus = {};

  String? hostFileName;
  int? hostFileSize;
  String? hostFileHash;
  int? hostDuration;
  String? hostTempFilePath;

  bool initialized = false;
  bool allMatched = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (initialized) return;
    initialized = true;

    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    roomCode = args?["roomCode"] ?? "";

    _connectHostToRoom();     // 🔥 IMPORTANT (MISSING BEFORE)
    _listenSocket();
    Future.microtask(() => pickHostVideo());
  }

  // --------------------------------------------------------
  // HOST MUST REGISTER TO ROOM AGAIN
  // --------------------------------------------------------
  void _connectHostToRoom() {
    signaling.send({
      "type": "host_created",
      "roomCode": roomCode,
    });

    print("🏠 Host re-registered to room: $roomCode");
  }

  // --------------------------------------------------------
  // LISTEN TO GLOBAL SOCKET
  // --------------------------------------------------------
  void _listenSocket() {
    print("🟢 HostWaitPage listening…");

    messageListener = (data) {
      print("📡 HOST RECEIVED: $data");

      if (data["type"] == "peer_list_update") {
        setState(() => peers = data["peers"]);
      }

      if (data["type"] == "peer_file_match_status") {
        peerMatchStatus[data["peerId"]] = data["matched"];
        setState(() {});
      }

      if (data["type"] == "all_matched") {
        allMatched = true;
        setState(() {});
      }
    };

    signaling.addListener(messageListener);
  }

  // --------------------------------------------------------
  // HASH
  // --------------------------------------------------------
  String computeHashBytes(List<int> bytes) {
    return sha256.convert(bytes).toString();
  }

  // --------------------------------------------------------
  // VIDEO DURATION
  // --------------------------------------------------------
  Future<int> getDuration(String path) async {
    final controller = VideoPlayerController.file(File(path));
    await controller.initialize();
    final d = controller.value.duration.inMilliseconds;
    controller.dispose();
    return d;
  }

  // --------------------------------------------------------
  // PICK HOST VIDEO
  // --------------------------------------------------------
  Future<void> pickHostVideo() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.video,
      withData: true,
    );

    if (result == null) return;

    final fileBytes = result.files.single.bytes;
    final fileName = result.files.single.name;
    if (fileBytes == null) return;

    hostFileName = fileName;
    hostFileSize = fileBytes.length;
    hostFileHash = computeHashBytes(fileBytes);

    final tempFile = File("${Directory.systemTemp.path}/$fileName");
    await tempFile.writeAsBytes(fileBytes);

    hostTempFilePath = tempFile.path;

    hostDuration = await getDuration(tempFile.path);

    setState(() {});

    signaling.send({
      "type": "host_file_info",
      "roomCode": roomCode,
      "fileName": hostFileName,
      "fileSize": hostFileSize,
      "fileHash": hostFileHash,
      "duration": hostDuration,
    });
  }

  @override
  void dispose() {
    signaling.removeListener(messageListener);
    super.dispose();
  }

  // --------------------------------------------------------
  // UI
  // --------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Waiting Room")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Room Code", style: TextStyle(fontSize: 20)),
            Container(
              padding: const EdgeInsets.all(16),
              child: Text(roomCode, style: const TextStyle(fontSize: 26)),
            ),

            if (hostFileName != null)
              Text("Selected: $hostFileName"),

            const SizedBox(height: 20),
            const Text("Peers Joined", style: TextStyle(fontSize: 20)),

            Expanded(
              child: ListView.builder(
                itemCount: peers.length,
                itemBuilder: (_, i) {
                  final p = peers[i];
                  final id = p["peerId"];
                  final matched = peerMatchStatus[id];

                  return ListTile(
                    title: Text(p["name"]),
                    trailing: matched == true
                        ? const Icon(Icons.check_circle, color: Colors.green)
                        : matched == false
                            ? const Icon(Icons.error, color: Colors.red)
                            : const Icon(Icons.hourglass_empty),
                  );
                },
              ),
            ),

            if (allMatched)
              ElevatedButton(
                onPressed: () {
                  signaling.send({
                    "type": "start_watch",
                    "roomCode": roomCode,
                  });

                  Navigator.pushNamed(
                    context,
                    "/host-watch",
                    arguments: {
                      "roomCode": roomCode,
                      "isHost": true,
                      "fileName": hostFileName,
                      "filePath": hostTempFilePath,
                      "durationMs": hostDuration,
                    },
                  );
                },
                child: const Text("Start Watching"),
              ),
          ],
        ),
      ),
    );
  }
}
