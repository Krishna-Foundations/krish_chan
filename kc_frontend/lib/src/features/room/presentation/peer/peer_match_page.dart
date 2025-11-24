import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/services/signaling_service.dart';

class PeerVideoMatchPage extends StatefulWidget {
  final String roomCode;
  final String name;
  final String peerId;

  const PeerVideoMatchPage({
    super.key,
    required this.roomCode,
    required this.name,
    required this.peerId,
  });

  @override
  State<PeerVideoMatchPage> createState() => _PeerVideoMatchPageState();
}

class _PeerVideoMatchPageState extends State<PeerVideoMatchPage> {
  final signaling = SignalingService.instance;

  late Function(Map<String, dynamic>) socketListener;

  String? hostFileName;
  int? hostFileSize;
  String? hostFileHash;
  int? hostDuration;

  String? peerFileName;
  int? peerFileSize;
  String? peerFileHash;
  int? peerDuration;
  String? peerFilePath;

  bool? isMatched;

  @override
  void initState() {
    super.initState();
    _setupConnection();
  }

  Future<void> _setupConnection() async {
    await signaling.connect();

    signaling.send({
      "type": "peer_joined",
      "roomCode": widget.roomCode,
      "peerId": widget.peerId,
      "name": widget.name,
    });

    socketListener = (data) {
      if (!mounted) return;

      print("📡 PEER RECEIVED: $data");

      if (data["type"] == "host_file_info") {
        hostFileName = data["fileName"];
        hostFileSize = data["fileSize"];
        hostFileHash = data["fileHash"];
        hostDuration = data["duration"];
        setState(() {});
        validateMatch();
      }

      if (data["type"] == "start_watch") {
        if (peerFilePath == null) return;

        Navigator.pushNamed(
          context,
          "/peer-watch",
          arguments: {
            "roomCode": widget.roomCode,
            "isHost": false,
            "peerId": widget.peerId, 
            "peerName": widget.name,
            "fileName": peerFileName,
            "filePath": peerFilePath,
            "durationMs": peerDuration,
          },
        );
      }
    };

    signaling.addListener(socketListener);
  }

  String computeHashBytes(List<int> bytes) {
    return sha256.convert(bytes).toString();
  }

  Future<int> getDuration(String path) async {
    final controller = VideoPlayerController.file(File(path));
    await controller.initialize();
    final ms = controller.value.duration.inMilliseconds;
    controller.dispose();
    return ms;
  }

  Future<void> pickPeerVideo() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.video,
      withData: true,
    );

    if (result == null) return;

    final fileBytes = result.files.single.bytes!;
    final fileName = result.files.single.name;

    peerFileName = fileName;
    peerFileSize = fileBytes.length;
    peerFileHash = computeHashBytes(fileBytes);

    final tempFile = File("${Directory.systemTemp.path}/$fileName");
    await tempFile.writeAsBytes(fileBytes);
    peerFilePath = tempFile.path;

    peerDuration = await getDuration(tempFile.path);

    setState(() {});

    signaling.send({
      "type": "peer_file_selected",
      "roomCode": widget.roomCode,
      "peerId": widget.peerId,
      "fileName": peerFileName,
      "fileSize": peerFileSize,
      "fileHash": peerFileHash,
      "duration": peerDuration,
    });

    validateMatch();
  }

  void validateMatch() {
    if (hostFileHash == null || peerFileHash == null) return;

    setState(() {
      isMatched =
          hostFileHash == peerFileHash &&
          hostDuration == peerDuration &&
          hostFileSize == peerFileSize;
    });
  }

  @override
  void dispose() {
    signaling.removeListener(socketListener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Match Video")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Room Code: ${widget.roomCode}",
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 20),

            const Text(
              "Host Video",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.blueGrey,
              child: Text(
                hostFileName ?? "Waiting for host...",
                style: const TextStyle(color: Colors.white),
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: pickPeerVideo,
              child: const Text("Select Your Video"),
            ),

            if (peerFileName != null) Text("Selected: $peerFileName"),

            const SizedBox(height: 20),

            const Text(
              "Match Status",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.black87,
              child: Text(
                isMatched == true
                    ? "✔ PERFECT MATCH"
                    : isMatched == false
                    ? "❌ FILE MISMATCH"
                    : "Waiting...",
                style: TextStyle(
                  color: isMatched == true
                      ? Colors.green
                      : isMatched == false
                      ? Colors.red
                      : Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
