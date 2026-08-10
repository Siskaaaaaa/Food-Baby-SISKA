import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:rekomendasimpasi/MPASIpersonal/rekap_bahan_mpasi.dart';
import 'package:rekomendasimpasi/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'detail_mpasi_personal.dart';

class DaftarMPASIPersonal extends StatelessWidget {
  final List<Map<String, dynamic>> mpasiList;

  const DaftarMPASIPersonal({super.key, required this.mpasiList});

  Future<Map<String, dynamic>?> fetchDetailMenu(String title) async {
    try {
      final encodedTitle = Uri.encodeComponent(title.trim());
      final url = Uri.parse(ApiService.detailMpasiUrl(encodedTitle));
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        if (jsonData['status'] == true) {
          return jsonData['data'];
        }
      }
    } catch (e) {
      debugPrint('Error fetch detail: $e');
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF7FAFD1),
      body: SafeArea(
        child: Column(
          children: [
            // ===== HEADER / APPBAR DENGAN GRADASI & DEKORASI MODERN =====
            Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF8AB6E1),
                    Color(0xFF5C93C4),
                  ],
                ),
              ),
              child: Stack(
                children: [
                  // Dekorasi lingkaran transparan
                  Positioned(
                    right: -25,
                    top: -25,
                    child: Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          width: 45,
                          height: 45,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                            ),
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),

                      const SizedBox(width: 15),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Rencana MPASI",
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 0.3,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              "${mpasiList.length} Menu tersedia untuk bayi Anda",
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.85),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // TOMBOL REKAP BAHAN
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () async {
                            final prefs = await SharedPreferences.getInstance();
                            final userId = prefs.getInt('user_id');

                            if (userId == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("User belum login")),
                              );
                              return;
                            }

                            final data = generateDailyShoppingList();

                            final response = await http.post(
                              Uri.parse("${ApiService.baseUrl}/save_rekap_bahan"),
                              headers: {"Content-Type": "application/json"},
                              body: jsonEncode({
                                "user_id": userId,
                                "rekap": data,
                              }),
                            );

                            if (response.statusCode == 200) {
                              final getResponse = await http.get(
                                Uri.parse("${ApiService.baseUrl}/get_rekap_bahan/$userId"),
                              );

                              if (getResponse.statusCode == 200) {
                                final List<dynamic> json = jsonDecode(getResponse.body);
                                final List<Map<String, dynamic>> dataServer =
                                    json.map((e) => Map<String, dynamic>.from(e)).toList();

                                if (!context.mounted) return;

                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => RekapBahanMPASI(data: dataServer),
                                  ),
                                );
                              } else {
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text("Gagal mengambil data rekap")),
                                );
                              }
                            } else {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Gagal simpan rekap")),
                              );
                            }
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF9D80),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.15),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.shopping_bag_rounded, size: 16, color: Colors.white),
                                SizedBox(width: 6),
                                Text(
                                  "Rekap",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ===== ISI LIST MENU DENGAN CARD MODERN =====
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFFFDF6F0),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(32),
                    topRight: Radius.circular(32),
                  ),
                ),
                child: ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: mpasiList.length,
                  itemBuilder: (context, index) {
                    final mpasi = mpasiList[index];

                    return _buildMenuCard(
                      context: context,
                      nomorHari: index + 1,
                      mpasiData: mpasi,
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Card Menu Harian yang Lebih Kaya Informasi & Estetik
  Widget _buildMenuCard({
    required BuildContext context,
    required int nomorHari,
    required Map<String, dynamic> mpasiData,
  }) {
    // Variasi warna aksen kartu berdasarkan hari agar terlihat berwarna-warni & hidup
    final accentColors = [
      const Color(0xFFFFB74D), // Orange
      const Color(0xFF81C784), // Hijau
      const Color(0xFF64B5F6), // Biru
      const Color(0xFFE57373), // Pink
      const Color(0xFFBA68C8), // Ungu
    ];
    final color = accentColors[(nomorHari - 1) % accentColors.length];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFF1F1F1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DetailMPASIPersonal(
                  title: mpasiData['menu'] ?? '',
                  image: '',
                  bahan: mpasiData['bahan'] ?? '',
                  caraMasak: mpasiData['cara_masak'] ?? '',
                  usia: mpasiData['usia'] ?? '',
                  nutrisi: mpasiData['nutrisi'] ?? '',
                  tekstur: mpasiData['tekstur'] ?? '',
                  porsi: mpasiData['porsi'] is double
                    ? mpasiData['porsi'].toInt().toString()
                    : mpasiData['porsi']?.toString() ?? '',
                  url: mpasiData['Url'] ?? '',
                ),
              ),
            );
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Row(
              children: [
                // Garis Aksen Vertikal Berwarna di Pinggir Kiri Card
                Container(
                  width: 6,
                  height: 110,
                  color: color,
                ),

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Baris Atas: Label Hari & Badge Usia
                        Row(
                          children: [
                            Text(
                              "Hari ke-$nomorHari",
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                                color: color,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                mpasiData['usia'] ?? '',
                                style: TextStyle(
                                  color: color,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        // Judul Menu Makanan
                        Text(
                          mpasiData['menu'] ?? '',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF2D3142),
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            height: 1.3,
                          ),
                        ),

                        const SizedBox(height: 10),

                        // Informasi Tambahan Singkat (Nutrisi / Tekstur)
                        Row(
                          children: [
                            const Icon(Icons.eco_rounded, size: 13, color: Colors.grey),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                mpasiData['nutrisi'] ?? '-',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Map<String, dynamic>> generateDailyShoppingList() {
    List<Map<String, dynamic>> result = [];

    for (int i = 0; i < mpasiList.length; i++) {
      final mpasi = mpasiList[i];
      String bahan = mpasi['bahan'] ?? '';

      List<String> items = bahan
          .split(",")
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      result.add({
        "id": mpasi['id']?.toString() ?? "",
        "hari": i + 1,
        "menu": mpasi['menu'] ?? '',
        "bahan": items,
        "created_at": DateTime.now().toIso8601String(),
      });
    }

    return result;
  }
}