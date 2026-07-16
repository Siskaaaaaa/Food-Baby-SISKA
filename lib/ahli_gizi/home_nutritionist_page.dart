import 'package:flutter/material.dart';
import 'package:rekomendasimpasi/ahli_gizi/Tampilan_artikel.dart';
import 'package:rekomendasimpasi/ahli_gizi/add_artikel_page.dart';
import 'package:rekomendasimpasi/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rekomendasimpasi/ahli_gizi/chatlistpage.dart';
import 'package:rekomendasimpasi/ahli_gizi/data_bayi.dart';
import 'package:rekomendasimpasi/ahli_gizi/jadwal_page.dart';
import 'package:rekomendasimpasi/ahli_gizi/profile_page_gizi.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class HomeNutritionistPage extends StatefulWidget {
  const HomeNutritionistPage({super.key});

  @override
  State<HomeNutritionistPage> createState() =>
      _HomeNutritionistPageState();
}

class _HomeNutritionistPageState
    extends State<HomeNutritionistPage> {

  String namaDokter = "Memuat...";
  List<dynamic> orangTuaList = [];

  bool lihatSemua = false;
  String? photoUrl;
  
@override
void initState() {
  super.initState();
  loadUser();
  loadOrangTua();
}

Future<void> loadOrangTua() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final nutritionistId = prefs.getInt('user_id');

    if (nutritionistId == null) return;

    final response = await http.get(
      Uri.parse(
        "${ApiService.baseUrl}/get_orang_tua/$nutritionistId",
      ),
    );

    print(response.statusCode);
    print(response.body);

    if (response.statusCode == 200) {
      setState(() {
        orangTuaList = jsonDecode(response.body);
      });
    }
  } catch (e) {
    print("ERROR: $e");
  }
}

Future<void> loadUser() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt("user_id");

    if (userId == null) return;

    final response = await http.get(
      Uri.parse("${ApiService.profile}?user_id=$userId"),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      setState(() {
        namaDokter = data["name"] ?? "Ahli Gizi";
        photoUrl = data["photo_url"];
      });

      debugPrint("PHOTO HOME: $photoUrl");
    }
  } catch (e) {
    debugPrint(e.toString());
  }
}
  @override
  Widget build(BuildContext context) {
    const Color primaryBlue = Color(0xFF6C9DCB);
    const Color softPeach = Color(0xFFFFF0E6);
    const Color accentPeach = Color(0xFFFF9E79);
    const Color backgroundColor = Color(0xFFF8FAFC);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.only(
              top: 60,
              left: 20,
              right: 20,
              bottom: 25,
            ),
            decoration: const BoxDecoration(
              color: primaryBlue,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
  radius: 26,
  backgroundColor: Colors.white,
  backgroundImage: (photoUrl != null && photoUrl!.isNotEmpty)
      ? NetworkImage(
          "${ApiService.baseUrl}/uploads/$photoUrl?v=${DateTime.now().millisecondsSinceEpoch}",
        )
      : null,
  child: (photoUrl == null || photoUrl!.isEmpty)
      ? const Icon(
          Icons.person,
          color: primaryBlue,
          size: 30,
        )
      : null,
),
                        const SizedBox(width: 12),

                        Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              namaDokter,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight:
                                    FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 3),
                            const Text(
                              "Ahli Gizi Anak",
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    IconButton(
                      icon: const Icon(
                        Icons.account_circle,
                        color: Colors.white,
                        size: 34,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const ProfilePageGizi(),
                          ),
                        );
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color:
                        Colors.white.withOpacity(0.15),
                    borderRadius:
                        BorderRadius.circular(16),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.stars_rounded,
                        color: Colors.white,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          "Kelola konsultasi dan edukasi MPASI pasien Anda hari ini.",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.5,
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const DataBayiPage(),
                          ),
                        );
                      },
                      child: _buildStatCard(
                        "Monitoring Balita",
                        "12",
                        Icons.people_alt_rounded,
                        primaryBlue,
                        primaryBlue.withOpacity(0.1),
                      ),
                    ),

                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ChatListPage(),
                          ),
                        );
                      },
                      child: _buildStatCard(
                        "Chat",
                        "5",
                        Icons.chat_bubble_rounded,
                        accentPeach,
                        softPeach,
                      ),
                    ),        
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TampilanArtikel(),
                          ),
                        );
                      },
                      child: _buildStatCard(
                        "Artikel",
                        "+",
                        Icons.add_circle_rounded,
                        primaryBlue,
                        primaryBlue.withOpacity(0.1),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const JadwalPage(),
                          ),
                        );
                      },
                      child: _buildStatCard(
                        "Agenda",
                        "3",
                        Icons.calendar_today_rounded,
                        accentPeach,
                        softPeach,
                      ),
                    ),
                  ],
                ),

                
                const SizedBox(height: 30),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Daftar orang tua",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          lihatSemua = !lihatSemua;
                        });
                      },
                      child: Text(
                        lihatSemua ? "Sembunyikan" : "Lihat Semua",
                        style: const TextStyle(
                          color: primaryBlue,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: lihatSemua
                    ? orangTuaList.length
                    : (orangTuaList.length > 3 ? 3 : orangTuaList.length),
                  itemBuilder: (context, index) {
                    final item = orangTuaList[index];

                    return _buildPatientItem(
                      name: item["name"] ?? "-",
                      status: item["email"] ?? "-",
                      time: item["no_hp"] ?? "-",
                      avatarColor: primaryBlue,
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
    Color bgColor,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 10,
        horizontal: 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blueGrey.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: color,
              size: 20,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPatientItem({
    required String name,
    required String status,
    required String time,
    required Color avatarColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blueGrey.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 6,
        ),
        leading: CircleAvatar(
          backgroundColor: avatarColor.withOpacity(0.1),
          child: Text(
            name[0],
            style: TextStyle(
              color: avatarColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(status),
        trailing: Text(
          time,
          style: const TextStyle(
            fontSize: 11,
            color: Colors.black38,
          ),
        ),
      ),
    );
  }
}