import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:http/http.dart' as http;
import 'package:rekomendasimpasi/Artikel/Artikel_page.dart';
import 'package:rekomendasimpasi/Home/pilih_ahli_gizi_page.dart';
import 'package:rekomendasimpasi/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rekomendasimpasi/GrafikBayi/grafik_bayi_page.dart';
import 'package:rekomendasimpasi/MPASIpersonal/mpasi_personal.dart';
import 'package:rekomendasimpasi/ProfilAkun/profil_page.dart';
import 'package:rekomendasimpasi/chat/chat_user.dart';
import 'package:rekomendasimpasi/profil_bayi/baby_profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  // ================= DATA BAYI =================
  String namaBayi = "";
  String usiaBayi = "";
  String beratBadan = "";
  String tinggiBadan = "";

  @override
  void initState() {
    super.initState();
    _getDataBayi();
  }

Future<void> _getDataBayi() async {
  final prefs = await SharedPreferences.getInstance();
  final userId = prefs.getInt('user_id');

  print("USER ID = $userId");

  if (userId == null) {
    print("USER ID NULL");
    return;
  }

  final response = await http.get(
    Uri.parse(ApiService.getBayiByUser(userId)),
  );

  print("STATUS = ${response.statusCode}");
  print("BODY = ${response.body}");

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);

    setState(() {
      namaBayi = data['nama'] ?? "-";
      usiaBayi = data['usia_bulan'].toString();
      beratBadan = data['berat_kg'].toString();
      tinggiBadan = data['tinggi_cm'].toString();
    });
  }
}

  Widget _buildMenuCard({
  required IconData icon,
  required String title,
  required Color color,
  required Color iconColor,
  required VoidCallback onTap,
}) {
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(22),
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 28),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF2C435A),
            ),
          ),
        ],
      ),
    ),
  );
}

  // ================= PAGE LIST =================
  List<Widget> _getPages() {
    return [
      _buildHomeContent(),
      const BabyProfilePage(),
      const ArtikelPage(),
      const ProfilPage(),
    ];
  }

  // ================= BUILD =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFBFD),
      body: IndexedStack(
        index: _currentIndex,
        children: _getPages(),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // ==================== KONTEN UTAMA HOME (INDEX 0) ====================
  Widget _buildHomeContent() {
    return Stack(
      children: [
        Positioned(
          top: -100,
          right: -50,
          child: Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              color: const Color(0xFFFFEAD9).withOpacity(0.6),
              shape: BoxShape.circle,
            ),
          ),
        ),
        SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- CUSTOM APP BAR ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Food Baby",
                      style: TextStyle(
                        fontSize: 28,
                        fontFamily: "Pacifico",
                        color: Color(0xFF2C435A),
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: IconButton(
                        icon: const Icon(Iconsax.notification, color: Color(0xFF6C9DCB)),
                        onPressed: () {},
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // --- BANNER REKOMENDASI UTAMA ---
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF7FA9CE), Color(0xFF6C9DCB)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF6C9DCB).withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Menu Personal Hari Ini",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              "Rekomendasi AI spesial disesuaikan dengan kondisi si kecil.",
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.white.withOpacity(0.9),
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: const Color(0xFF5383B2),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              ),
                              onPressed: () {
                                // Untuk halaman detail resep terpisah, push biasa tetap tidak apa-apa
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const MpasiPersonalPage()),
                                );
                              },
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text("Cari Resep", style: TextStyle(fontWeight: FontWeight.bold)),
                                  SizedBox(width: 6),
                                  Icon(Icons.arrow_forward_rounded, size: 16),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                            )
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Image.asset(
                            "assets/images/babyfood.jpg",
                            width: 85,
                            height: 85,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 85,
                                height: 85,
                                color: Colors.white24,
                                child: const Icon(Icons.fastfood, color: Colors.white),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

              const Text(
                "Kondisi Si Kecil",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C435A),
                ),
              ),
              const SizedBox(height: 12),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [

                    // ================= HEADER BAYI =================
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: const BoxDecoration(
                            color: Color(0xFFFFEAD9),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Iconsax.user,
                            color: Color(0xFFE89A6E),
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 14),

                        // ================= DATA DINAMIS =================
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              namaBayi.isEmpty ? "Loading..." : namaBayi,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2C435A),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "Usia: ${usiaBayi.isEmpty ? '-' : usiaBayi} Bulan",
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.black45,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Divider(
                        color: Color(0xFFF1F4F8),
                        thickness: 1.5,
                      ),
                    ),

                    // ================= STATISTIK =================
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatItem(
                          Iconsax.weight,
                          "${beratBadan.isEmpty ? '-' : beratBadan} kg",
                          "Berat Badan",
                        ),

                        Container(
                          width: 1.5,
                          height: 35,
                          color: const Color(0xFFF1F4F8),
                        ),

                        _buildStatItem(
                          Iconsax.ruler,
                          "${tinggiBadan.isEmpty ? '-' : tinggiBadan} cm",
                          "Tinggi Badan",
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              // --- SECTION: EKSPLORASI (GRAFIK & CHAT) ---
const Text(
  "Eksplorasi",
  style: TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: Color(0xFF2C435A),
  ),
),
const SizedBox(height: 12),

Row(
  children: [
    Expanded(
      child: _buildMenuCard(
        icon: Iconsax.chart,
        title: "Grafik",
        color: const Color(0xFFFFE3D1),
        iconColor: const Color(0xFFE89A6E),
        onTap: () async {
          final prefs = await SharedPreferences.getInstance();
          final userId = prefs.getInt('user_id');

          if (userId == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("User belum login")),
            );
            return;
          }

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => GrafikBayiPage(
                userId: userId,
                bayiId: null,
              ),
            ),
          );
        },
      ),
    ),

    const SizedBox(width: 12),

    Expanded(
      child: _buildMenuCard(
        icon: Iconsax.message,
        title: "Chat",
        color: const Color(0xFFD1E4FF),
        iconColor: const Color(0xFF6C9DCB),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const ChatUser(),
            ),
          );
        },
      ),
    ),
  ],
),

const SizedBox(height: 12),

SizedBox(
  width: double.infinity,
  child: _buildMenuCard(
    icon: Iconsax.user_search,
    title: "Ahli Gizi",
    color: const Color(0xFFE8F5E9),
    iconColor: const Color(0xFF4CAF50),
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const PilihAhliGiziPage(),
        ),
      );
    },
  ),
),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Helper Widget: Item Statistik Bayi
  Widget _buildStatItem(IconData icon, String value, String label) {
    return Row(
      children: [
        Icon(icon, size: 24, color: const Color(0xFF6C9DCB)),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2C435A))),
            Text(label, style: const TextStyle(fontSize: 12, color: Colors.black45)),
          ],
        )
      ],
    );
  }

  // ==================== DESIGN BOTTOM NAVIGATION BAR BARU ====================
  Widget _buildBottomNav() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      height: 75,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _NavItem(
            icon: Iconsax.home,
            label: "Home",
            active: _currentIndex == 0,
            onTap: () => setState(() => _currentIndex = 0), // Mengubah halaman aktif ke index 0
          ),
          _NavItem(
            icon: Iconsax.personalcard,
            label: "Data Baby",
            active: _currentIndex == 1,
            onTap: () => setState(() => _currentIndex = 1), // Mengubah halaman aktif ke index 1
          ),
          _NavItem(
            icon: Iconsax.document,
            label: "Artikel",
            active: _currentIndex == 2,
            onTap: () => setState(() => _currentIndex = 2), // Mengubah halaman aktif ke index 2
          ),
          _NavItem(
            icon: Iconsax.user,
            label: "Profil",
            active: _currentIndex == 3,
            onTap: () => setState(() => _currentIndex = 3), // Mengubah halaman aktif ke index 3
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback? onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    this.active = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 24,
              color: active ? const Color(0xFF6C9DCB) : Colors.black38,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: active ? FontWeight.bold : FontWeight.normal,
                color: active ? const Color(0xFF6C9DCB) : Colors.black38,
              ),
            ),
          ],
        ),
      ),
    );
  }
}