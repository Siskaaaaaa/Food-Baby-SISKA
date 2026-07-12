import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:rekomendasimpasi/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChatUser extends StatefulWidget {
  const ChatUser({super.key});

  @override
  State<ChatUser> createState() => _ChatUserState();
}

String formatTime(String? raw) {
  if (raw == null || raw.isEmpty) return '';
  
  // Contoh input: "Tue, 09 Jun 2026 14:44:30 GMT"
  try {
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

class _ChatUserState extends State<ChatUser> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<dynamic> _messages = [];
  Timer? _timer;

  int? myId;
  int? nutritionistId;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

Future<void> loadUser() async {
  try {
    final prefs = await SharedPreferences.getInstance();

    myId = prefs.getInt('user_id') ??
        int.tryParse(prefs.getString('user_id') ?? '');

    if (myId == null) {
      debugPrint("User ID tidak ditemukan");
      return;
    }

    final response = await http.get(
      Uri.parse(
        "${ApiService.getNutritionist}?user_id=$myId",
      ),
    );

    debugPrint("STATUS = ${response.statusCode}");
    debugPrint("BODY = ${response.body}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      nutritionistId = data["id"];

      debugPrint("========== CHAT USER ==========");
      debugPrint("MY ID = $myId");
      debugPrint("NUTRITIONIST ID = $nutritionistId");
      debugPrint("================================");
    } else {
      debugPrint("Ahli gizi belum dipilih");
      return;
    }

    await _fetchMessages();

    _timer = Timer.periodic(
      const Duration(seconds: 3),
      (_) => _fetchMessages(),
    );
  } catch (e) {
    debugPrint("LOAD USER ERROR: $e");
  }
}

  Future<void> _fetchMessages() async {
    if (myId == null || nutritionistId == null) return;

    try {
      final url = Uri.parse(
        "${ApiService.getMessages}?sender_id=$myId&receiver_id=$nutritionistId",
      );

      debugPrint("GET CHAT => $url");

      final response = await http.get(url);

      debugPrint("GET STATUS => ${response.statusCode}");
      debugPrint("GET BODY => ${response.body}");

      if (response.statusCode == 200 && mounted) {
        setState(() {
          _messages = jsonDecode(response.body);
        });

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController.hasClients) {
            _scrollController.jumpTo(
              _scrollController.position.maxScrollExtent,
            );
          }
        });
      }
    } catch (e) {
      debugPrint("Error fetching: $e");
    }
  }

  Future<void> _sendMessage() async {
    if (_controller.text.trim().isEmpty) return;
    if (myId == null || nutritionistId == null) return;

    String pesan = _controller.text.trim();

    debugPrint("========== KIRIM PESAN ==========");
    debugPrint("sender_id = $myId");
    debugPrint("receiver_id = $nutritionistId");
    debugPrint("message = $pesan");

    try {
      final response = await http.post(
        Uri.parse(ApiService.sendMessage),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "sender_id": myId,
          "receiver_id": nutritionistId,
          "message": pesan,
        }),
      );

      debugPrint("Status Code: ${response.statusCode}");
      debugPrint("Response Body: ${response.body}");

      if (response.statusCode == 201) {
        _controller.clear();
        await _fetchMessages();
      } else {
        debugPrint("Gagal kirim: ${response.body}");
      }
    } catch (e) {
      debugPrint("Error connection: $e");
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "Chat Ahli Gizi",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF91B4D0),
      ),
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty
                ? const Center(
                    child: Text("Belum ada pesan"),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final msg = _messages[index];
                      bool isMe = msg['sender_id'].toString() == myId.toString();
                      
                      // Ambil waktu dari API
                      String timeString = formatTime(msg['created_at']?.toString());

                      return Align(
                        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: isMe ? const Color(0xFF6C9DCB) : Colors.white,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          // UBAH DARI 'Text' MENJADI 'Column'
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                msg['message'].toString(),
                                style: TextStyle(
                                  color: isMe ? Colors.white : Colors.black,
                                ),
                              ),
                              if (timeString.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  timeString,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: isMe ? Colors.white70 : Colors.grey,
                                  ),
                                ),
                              ]
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: "Tulis pesan...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey[200],
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.send,
                    color: Color(0xFF6C9DCB),
                  ),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}