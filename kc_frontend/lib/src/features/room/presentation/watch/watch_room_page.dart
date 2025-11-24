import 'dart:io';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../../../../core/services/signaling_service.dart';

class WatchRoomPage extends StatefulWidget {
  final String roomCode;
  final bool isHost;
  final String fileName;
  final String filePath;
  final int durationMs;
  final String? peerId;

  const WatchRoomPage({
    super.key,
    required this.roomCode,
    required this.isHost,
    required this.fileName,
    required this.filePath,
    required this.durationMs,
    this.peerId,
  });

  @override
  State<WatchRoomPage> createState() => _WatchRoomPageState();
}

class _WatchRoomPageState extends State<WatchRoomPage> {
  final signaling = SignalingService.instance;

  late Function(Map<String, dynamic>) socketListener;
  VideoPlayerController? videoCtrl;

  bool videoReady = false;
  bool syncing = false;

  // CONTROL SYSTEM
  String controllerId = "";
  bool hasControl = false;
  String peerId = "";

  @override
  void initState() {
    super.initState();

    if (!widget.isHost) {
      peerId = widget.peerId ?? "";
    }

    _loadVideo();
    _setupSocket();
    _startSyncTimer();

    if (widget.isHost) hasControl = true;
  }

  Future<void> _loadVideo() async {
    videoCtrl = VideoPlayerController.file(File(widget.filePath));
    await videoCtrl!.initialize();
    videoCtrl!.setVolume(1.0);
    setState(() => videoReady = true);
  }

  // SOCKET LISTENER
  void _setupSocket() {
    socketListener = (data) async {
      if (!mounted) return;
      if (data["roomCode"] != widget.roomCode) return;

      switch (data["type"]) {
        case "control_request":
          if (widget.isHost) {
            _showControlRequestDialog(data["peerId"], data["peerName"]);
          }
          break;

        case "control_granted":
          setState(() => hasControl = true);
          break;

        case "controller_update":
          setState(() => controllerId = data["peerId"]);
          break;

        case "control_revoked":
          setState(() {
            hasControl = false;
            controllerId = "";
          });
          break;
      }

      if (widget.isHost) return;

      switch (data["type"]) {
        case "sync_play":
          _applyPlay();
          break;

        case "sync_pause":
          _applyPause();
          break;

        case "sync_seek":
          _applySeek(data["value"]);
          break;

        case "sync_status":
          _applySoftSync(data);
          break;
      }
    };

    signaling.addListener(socketListener);
  }

  // CONTROL REQUEST POPUP
  void _showControlRequestDialog(String peerId, String peerName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("$peerName wants control"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Deny"),
          ),
          TextButton(
            onPressed: () {
              signaling.send({
                "type": "grant_control",
                "roomCode": widget.roomCode,
                "peerId": peerId,
              });
              Navigator.pop(context);
            },
            child: const Text("Allow"),
          ),
        ],
      ),
    );
  }

  // BROADCAST CONTROL
  void _broadcast(String type, dynamic value) {
    if (!(widget.isHost || hasControl)) return;

    signaling.send({
      "type": type,
      "roomCode": widget.roomCode,
      "value": value,
    });
  }

  // ====================================================
  // SYNC ACTIONS (SMOOTH VERSION)
  // ====================================================

  void _applyPlay() {
    if (!videoReady) return;
    videoCtrl!.play();
    videoCtrl!.setPlaybackSpeed(1.0);
  }

  void _applyPause() {
    if (!videoReady) return;
    videoCtrl!.pause();
  }

  void _applySeek(int targetMs) {
    if (!videoReady) return;

    final current = videoCtrl!.value.position.inMilliseconds;
    final diff = (targetMs - current).abs();

    // Small seek → smooth adjust
    if (diff < 400) {
      videoCtrl!.setPlaybackSpeed(targetMs > current ? 1.03 : 0.97);
      return;
    }

    // Big seek → jump
    syncing = true;
    videoCtrl!.seekTo(Duration(milliseconds: targetMs)).then((_) {
      videoCtrl!.setPlaybackSpeed(1.0);
      syncing = false;
    });
  }

  Future<void> _applySoftSync(Map data) async {
    if (!videoReady || syncing) return;

    final hostMs = data["position"];
    final hostPlaying = data["isPlaying"];
    final peerMs = videoCtrl!.value.position.inMilliseconds;
    final diff = hostMs - peerMs;

    if (hostPlaying && !videoCtrl!.value.isPlaying) videoCtrl!.play();
    if (!hostPlaying && videoCtrl!.value.isPlaying) videoCtrl!.pause();

    // ignore very small drift
    if (diff.abs() < 150) {
      videoCtrl!.setPlaybackSpeed(1.0);
      return;
    }

    // soft adjust
    if (diff.abs() < 500) {
      videoCtrl!.setPlaybackSpeed(diff > 0 ? 1.02 : 0.98);
      return;
    }

    // jump
    syncing = true;
    await videoCtrl!.seekTo(Duration(milliseconds: hostMs));
    videoCtrl!.setPlaybackSpeed(1.0);
    syncing = false;
  }

  // SYNC TIMER
  void _startSyncTimer() {
    Future.doWhile(() async {
      if (!mounted) return false;

      if ((widget.isHost || hasControl) && videoReady && !syncing) {
        signaling.send({
          "type": "sync_status",
          "roomCode": widget.roomCode,
          "isPlaying": videoCtrl!.value.isPlaying,
          "position": videoCtrl!.value.position.inMilliseconds,
        });
      }

      await Future.delayed(const Duration(seconds: 2));
      return mounted;
    });
  }

  // UI
  @override
  Widget build(BuildContext context) {
    if (!videoReady) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final isPlaying = videoCtrl!.value.isPlaying;
    final pos = videoCtrl!.value.position.inMilliseconds.toDouble();

    return Scaffold(
      appBar: AppBar(
        title: Text("Room: ${widget.roomCode}"),
        actions: [
          if (!widget.isHost && !hasControl)
            IconButton(
              icon: const Icon(Icons.touch_app),
              onPressed: () {
                signaling.send({
                  "type": "request_control",
                  "roomCode": widget.roomCode,
                  "peerId": peerId,
                  "peerName": widget.fileName,
                });
              },
            ),

          if (widget.isHost && controllerId.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.block),
              onPressed: () {
                signaling.send({
                  "type": "revoke_control",
                  "roomCode": widget.roomCode,
                });
              },
            ),
        ],
      ),

      body: _buildVideoLayout(isPlaying, pos),
    );
  }

  Widget _buildVideoLayout(bool isPlaying, double pos) {
    return Column(
      children: [
        Expanded(
          child: Container(
            width: double.infinity,
            color: Colors.black,
            child: Center(
              child: AspectRatio(
                aspectRatio: videoCtrl!.value.aspectRatio,
                child: VideoPlayer(videoCtrl!),
              ),
            ),
          ),
        ),

        _controls(isPlaying, pos),
      ],
    );
  }

  // VIDEO CONTROLS
  Widget _controls(bool isPlaying, double pos) {
    return Column(
      children: [
        IconButton(
          iconSize: 50,
          icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
          onPressed: (widget.isHost || hasControl)
              ? () {
                  if (videoCtrl!.value.isPlaying) {
                    videoCtrl!.pause();
                    _broadcast("sync_pause", null);
                  } else {
                    videoCtrl!.play();
                    _broadcast("sync_play", null);
                  }
                }
              : null,
        ),

        Slider(
          min: 0,
          max: widget.durationMs.toDouble(),
          value: pos,
          onChanged: (widget.isHost || hasControl)
              ? (v) {
                  videoCtrl!.seekTo(Duration(milliseconds: v.toInt()));
                  _broadcast("sync_seek", v.toInt());
                }
              : null,
        ),
      ],
    );
  }

  @override
  void dispose() {
    signaling.removeListener(socketListener);
    videoCtrl?.dispose();
    super.dispose();
  }
}
