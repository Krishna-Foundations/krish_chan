
import 'package:flutter/material.dart';
import '../../../core/services/signaling_service.dart';

class ChatPage extends StatefulWidget {
  final String roomCode;
  final String sender;

  const ChatPage({
    super.key,
    required this.roomCode,
    required this.sender,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage>
    with SingleTickerProviderStateMixin {
  final signaling = SignalingService.instance;

  final TextEditingController msgCtrl = TextEditingController();
  final ScrollController scrollCtrl = ScrollController();

  List<Map<String, dynamic>> messages = [];

  late Function(Map<String, dynamic>) socketListener;

  bool isTyping = false;

  @override
  void initState() {
    super.initState();

    socketListener = (data) {
      if (data["roomCode"] != widget.roomCode) return;

      if (data["type"] == "chat_message") {
        setState(() {
          messages.add(data);
          isTyping = false;
        });
        _scrollToBottom();
      }

      if (data["type"] == "typing") {
        setState(() => isTyping = true);
      }

      if (data["type"] == "system_event") {
        setState(() => messages.add(data));
        _scrollToBottom();
      }
    };

    signaling.addListener(socketListener);

    signaling.send({
      "type": "system_event",
      "roomCode": widget.roomCode,
      "message": "${widget.sender} joined",
      "time": DateTime.now().millisecondsSinceEpoch,
    });
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 80), () {
      if (scrollCtrl.hasClients) {
        scrollCtrl.animateTo(
          scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void sendMsg() {
    if (msgCtrl.text.trim().isEmpty) return;

    final msg = msgCtrl.text.trim();
    msgCtrl.clear();

    signaling.send({
      "type": "chat_message",
      "roomCode": widget.roomCode,
      "sender": widget.sender,
      "message": msg,
      "time": DateTime.now().millisecondsSinceEpoch,
    });

    setState(() => isTyping = false);
    _scrollToBottom();
  }

  void sendTyping() {
    signaling.send({
      "type": "typing",
      "roomCode": widget.roomCode,
      "sender": widget.sender,
    });
  }

  @override
  void dispose() {
    signaling.removeListener(socketListener);

    signaling.send({
      "type": "system_event",
      "roomCode": widget.roomCode,
      "message": "${widget.sender} left",
      "time": DateTime.now().millisecondsSinceEpoch,
    });

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      color: const Color(0xFF0D0D0D),
      child: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: scrollCtrl,
              padding: const EdgeInsets.all(12),
              itemCount: messages.length,
              itemBuilder: (_, i) {
                final m = messages[i];

                if (m["type"] == "system_event") {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Text(
                        m["message"],
                        style: const TextStyle(
                          color: Colors.grey,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  );
                }

                final isMe = m["sender"] == widget.sender;

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisAlignment:
                        isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
                    children: [
                      if (!isMe)
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: Colors.blueGrey,
                          child: Text(
                            m["sender"][0].toUpperCase(),
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isMe
                                ? Colors.blueAccent
                                : Colors.grey.shade900,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (!isMe)
                                Text(
                                  m["sender"],
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey.shade400,
                                  ),
                                ),
                              Text(
                                m["message"],
                                style: const TextStyle(
                                    fontSize: 15, color: Colors.white),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _formatTime(m["time"]),
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          if (isTyping)
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                children: const [
                  SizedBox(width: 12),
                  Text(
                    "Typing...",
                    style: TextStyle(color: Colors.grey, fontSize: 11),
                  )
                ],
              ),
            ),

          _inputBar(theme)
        ],
      ),
    );
  }

  Widget _inputBar(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        border: Border(top: BorderSide(color: Colors.grey.shade800)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: msgCtrl,
              onChanged: (_) => sendTyping(),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Message...",
                hintStyle: TextStyle(color: Colors.grey.shade500),
                fillColor: const Color(0xFF2A2A2A),
                filled: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: sendMsg,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: Colors.blueAccent,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.send, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(int ms) {
    final dt = DateTime.fromMillisecondsSinceEpoch(ms);
    return "${dt.hour}:${dt.minute.toString().padLeft(2, "0")}";
  }
}
