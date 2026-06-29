import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:rekomendasimpasi/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChatPage extends StatefulWidget {
  final String patientId;
  final String patientName;

  const ChatPage({
    super.key,
    required this.patientId,
    required this.patientName,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class Message {
  final String text;
  final bool isMe;
  final String? time;

  Message({
    required this.text,
    required this.isMe,
    this.time,
  });

  factory Message.fromJson(Map<String, dynamic> json, String myId) {
    final senderId = json['sender_id']?.toString() ?? '';
    final me = senderId == myId;

    return Message(
      text: json['message']?.toString() ?? '',
      isMe: me,
      time: json['created_at']?.toString(),
    );
  }
}

String formatTime(String? raw) {
  if (raw == null || raw.isEmpty) return '';

  try {
    // Input format: "Tue, 09 Jun 2026 14:44:30 GMT"
    // Kita pecah berdasarkan spasi
    // Indeks: [0] "Tue," [1] "09" [2] "Jun" [3] "2026" [4] "14:44:30" [5] "GMT"
    
    List<String> parts = raw.split(' ');
    
    if (parts.length >= 5) {
      String timePart = parts[4]; // Mengambil "14:44:30"
      List<String> timeSplit = timePart.split(':');
      
      if (timeSplit.length >= 2) {
        return "${timeSplit[0]}:${timeSplit[1]}"; // Mengembalikan "14:44"
      }
    }
    
    return '';
  } catch (e) {
    return '';
  }
}




class _ChatPageState extends State<ChatPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<Message> _messages = [];
  Timer? _timer;

  String myId = "";

  @override
  void initState() {
    super.initState();
    loadUser();
  }

Future<void> loadUser() async {
  final prefs = await SharedPreferences.getInstance();

  final id = prefs.getInt('user_id') ??
      int.tryParse(prefs.getString('user_id') ?? '0');

  if (id == null || id == 0) return;

  if (!mounted) return;

  setState(() {
    myId = id.toString();
  });

  await loadMessages();

  _timer = Timer.periodic(
    const Duration(seconds: 2),
    (_) {
      if (mounted) {
        loadMessages();
      }
      @override
void dispose() {
  _timer?.cancel();
  _controller.dispose();
  _scrollController.dispose();
  super.dispose();
}
    },
  );
}


Future<void> loadMessages() async {
  try {
    final url = Uri.parse(
      "${ApiService.getMessages}?sender_id=$myId&receiver_id=${widget.patientId}",
    );

    debugPrint("LOGIN USER = $myId");
    debugPrint("PATIENT ID = ${widget.patientId}");
    debugPrint("URL = $url");

    final response = await http.get(url);

    // Widget sudah ditutup
    if (!mounted) return;

    debugPrint("BODY = ${response.body}");

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      final List<Message> updatedMessages =
          data.map((e) => Message.fromJson(e, myId)).toList();

      if (!mounted) return;

      setState(() {
        _messages = updatedMessages;
      });
    }
  } catch (e) {
    debugPrint("LOAD ERROR = $e");
  }
}

Future<void> sendMessage() async {
  if (_controller.text.trim().isEmpty) return;

  final String msg = _controller.text.trim();
  final String currentMyId = myId;
  final String targetId = widget.patientId;

  debugPrint("========== SEND ==========");
  debugPrint("SENDER = $currentMyId");
  debugPrint("RECEIVER = $targetId");
  debugPrint("MESSAGE = $msg");
  debugPrint("==========================");

  _controller.clear();

  try {
    final response = await http.post(
      Uri.parse(ApiService.sendMessage),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "sender_id": int.parse(currentMyId),
        "receiver_id": int.parse(targetId),
        "message": msg,
      }),
    );

    debugPrint("STATUS = ${response.statusCode}");
    debugPrint("BODY = ${response.body}");

    if (response.statusCode == 201) {
      await loadMessages();
    }
  } catch (e) {
    debugPrint("SEND ERROR: $e");
  }
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      appBar: AppBar(
        title: Text(widget.patientName, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF6C9DCB),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty
                ? const Center(child: Text("Belum ada pesan", style: TextStyle(color: Colors.grey)))
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (context, i) {
                      final msg = _messages[i];
                      debugPrint("TIME = ${msg.time}"); // 🔥 TARUH DI SINI
                      return Align(
                        alignment: msg.isMe ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: msg.isMe ? const Color(0xFF6C9DCB) : Colors.white,
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(15),
                              topRight: const Radius.circular(15),
                              bottomLeft: Radius.circular(msg.isMe ? 15 : 0),
                              bottomRight: Radius.circular(msg.isMe ? 0 : 15),
                            ),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 2)],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                msg.text,
                                style: TextStyle(
                                  color: msg.isMe ? const Color.fromARGB(255, 255, 255, 255) : const Color.fromARGB(255, 0, 0, 0),
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                formatTime(msg.time),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: msg.isMe ? Colors.white70 : Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(color: Colors.white),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: "Tulis pesan...",
                      filled: true,
                      fillColor: Colors.grey[100],
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: const Color(0xFF6C9DCB),
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white, size: 20),
                    onPressed: sendMessage,
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}