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
  
@override
void initState() {
  super.initState();
  loadUser();
  loadOrangTua();
}

Future<void> loadOrangTua() async {
  try {
    final response = await http.get(
      Uri.parse("${ApiService.baseUrl}/get_orang_tua"),
    );

    print("STATUS: ${response.statusCode}");
    print("BODY: ${response.body}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      print("DATA DECODE: $data");
      print("JUMLAH: ${data.length}");

      setState(() {
        orangTuaList = data;
      });
    }
  } catch (e) {
    print("ERROR LOAD ORANG TUA: $e");
  }
}
  Future<void> loadUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      String nama =
          prefs.getString('user_name') ??
          "Ahli Gizi";

      setState(() {
        namaDokter = nama;
      });

      debugPrint("=== DATA LOGIN ===");
      debugPrint("USER NAME: $namaDokter");
      debugPrint(
        "USER ID: ${prefs.getInt('user_id')}",
      );
      debugPrint(
        "ROLE: ${prefs.getString('user_role')}",
      );
    } catch (e) {
      debugPrint("ERROR LOAD USER: $e");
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
                        const CircleAvatar(
                          radius: 26,
                          backgroundColor: Colors.white,
                          child: Icon(
                            Icons.person,
                            color: primaryBlue,
                            size: 30,
                          ),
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
                      onPressed: () {},
                      child: const Text(
                        "Lihat Semua",
                        style: TextStyle(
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
                  itemCount: orangTuaList.length,
                  itemBuilder: (context, index) {
                    final item = orangTuaList[index];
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