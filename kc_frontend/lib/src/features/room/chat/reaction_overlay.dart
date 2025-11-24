import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/services/signaling_service.dart';

class ReactionOverlayController {
  static void show(
    BuildContext context,
    String roomCode,
    String sender,
    bool isHost,
  ) {
    showDialog(
      context: context,
      barrierColor: Colors.transparent,
      builder: (_) => ReactionOverlay(
        roomCode: roomCode,
        sender: sender,
        isHost: isHost,
      ),
    );
  }
}

class ReactionOverlay extends StatefulWidget {
  final String roomCode;
  final String sender;
  final bool isHost;

  const ReactionOverlay({
    super.key,
    required this.roomCode,
    required this.sender,
    required this.isHost,
  });

  @override
  State<ReactionOverlay> createState() => _ReactionOverlayState();
}

class _ReactionOverlayState extends State<ReactionOverlay>
    with SingleTickerProviderStateMixin {
  final signaling = SignalingService.instance;
  final List<_ReactionBubble> bubbles = [];
  late Function(Map<String, dynamic>) socketListener;
  final List<String> reactions = ["❤️", "😂", "😮", "🔥", "👍"];
  final Random random = Random();

  @override
  void initState() {
    super.initState();

    socketListener = (data) {
      if (data["type"] == "reaction" &&
          data["roomCode"] == widget.roomCode) {
        _addBubble(data["emoji"]);
      }
    };

    signaling.addListener(socketListener);
  }

  void sendReaction(String emoji) {
    signaling.send({
      "type": "reaction",
      "roomCode": widget.roomCode,
      "sender": widget.sender,
      "emoji": emoji,
      "time": DateTime.now().millisecondsSinceEpoch,
    });

    _addBubble(emoji);
  }

  void _addBubble(String emoji) {
    final bubble = _ReactionBubble(
      emoji: emoji,
      x: random.nextDouble() * 0.7 + 0.15,
      size: random.nextDouble() * 24 + 26,
      lifetime: random.nextInt(800) + 900,
    );

    setState(() => bubbles.add(bubble));

    Future.delayed(Duration(milliseconds: bubble.lifetime), () {
      if (mounted) setState(() => bubbles.remove(bubble));
    });
  }

  @override
  void dispose() {
    signaling.removeListener(socketListener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ...bubbles.map((b) {
          return AnimatedPositioned(
            duration: Duration(milliseconds: b.lifetime),
            curve: Curves.easeOut,
            bottom: random.nextInt(50).toDouble(),
            left: MediaQuery.of(context).size.width * b.x,
            child: AnimatedOpacity(
              duration: Duration(milliseconds: b.lifetime),
              curve: Curves.easeOut,
              opacity: 0,
              child: Text(
                b.emoji,
                style: TextStyle(
                  fontSize: b.size,
                  shadows: [
                    Shadow(
                      blurRadius: 8,
                      color: Colors.black.withOpacity(0.4),
                    )
                  ],
                ),
              ),
            ),
          );
        }),

        Positioned(
          bottom: 10,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.4),
                borderRadius: BorderRadius.circular(40),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: reactions.map((emoji) {
                  return GestureDetector(
                    onTap: () => sendReaction(emoji),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        emoji,
                        style: const TextStyle(fontSize: 30),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ReactionBubble {
  final String emoji;
  final double x;
  final double size;
  final int lifetime;

  _ReactionBubble({
    required this.emoji,
    required this.x,
    required this.size,
    required this.lifetime,
  });
}
