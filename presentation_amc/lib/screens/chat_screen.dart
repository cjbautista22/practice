import 'package:flutter/material.dart';
import '../services/gemini_services.dart';

class ChatScreen extends StatefulWidget {
  final String role;
  final String title;

  const ChatScreen({super.key, required this.role, required this.title});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final controller = TextEditingController();
  List<Map<String, dynamic>> messages = [];
  bool loading = false;

  void send() async {
    String text = controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      messages.add({"text": text, "isUser": true});
      loading = true;
    });

    controller.clear();

    String reply =
    await GeminiService.sendMessage(role: widget.role, message: text);

    setState(() {
      messages.add({"text": reply, "isUser": false});
      loading = false;
    });
  }

  Widget bubble(msg) {
    bool isUser = msg["isUser"];

    return Container(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      padding: const EdgeInsets.all(10),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isUser
              ? const Color(0xffFF4FA3)
              : const Color(0xff2a003d),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          msg["text"],
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff14001f),
      appBar: AppBar(title: Text(widget.title)),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              children: messages.map(bubble).toList(),
            ),
          ),
          if (loading)
            const Padding(
              padding: EdgeInsets.all(8),
              child: CircularProgressIndicator(color: Color(0xffFF4FA3)),
            ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: Color(0xff1f002b),
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: "Ask something...",
                      hintStyle: TextStyle(color: Colors.white54),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: Color(0xffFF4FA3)),
                  onPressed: send,
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
