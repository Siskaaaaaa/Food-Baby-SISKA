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

  // ===================== Fungsi fetch detail menu dari Flask =====================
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

    print(mpasiList.first);

    return Scaffold(
      backgroundColor: const Color(0xFF91B4D0),
      body: SafeArea(
        child: Column(
          children: [
            // ===== APPBAR MANUAL TETAP SAMA =====
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(15),
                    child: Container(
                      width: 45,
                      height: 45,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 18,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                  ),

                  const SizedBox(width: 15),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Rencana MPASI",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          "${mpasiList.length} Menu tersedia untuk bayi Anda",
                          style: TextStyle(
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
ElevatedButton.icon(
  onPressed: () async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('user_id');

    if (userId == null) return;

    // 1. GENERATE DATA DARI LIST
    final data = generateDailyShoppingList();

    // 2. SIMPAN KE DATABASE
    final response = await http.post(
      Uri.parse("${ApiService.baseUrl}/save_rekap_bahan"),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "user_id": userId,
        "rekap": data,
      }),
    );

    // 3. CEK RESPONSE
    if (response.statusCode == 200) {

      if (!context.mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RekapBahanMPASI(data: data),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Gagal simpan rekap")),
      );
    }
  },
  icon: const Icon(Icons.shopping_cart),
  label: const Text("Rekap Bahan"),
),            
             // ===== LIST VIEW DENGAN CARD MODERN =====
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
                ),
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: mpasiList.length,
                  itemBuilder: (context, index) {
                    final mpasi = mpasiList[index];
                    print(mpasi);

                    return _buildMenuButton(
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


Widget _buildMenuButton({
  required BuildContext context,
  required int nomorHari,
  required Map<String, dynamic> mpasiData,
}) {
  return InkWell(
    borderRadius: BorderRadius.circular(25),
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
          ),
        ),
      );
    },
    child: Container(
      margin: const EdgeInsets.only(bottom: 18),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: 12,
            sigmaY: 12,
          ),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFE3F2FD),
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                // ICON BULAT
                Container(
                  width: 65,
                  height: 65,
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 58, 119, 168).withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.restaurant_menu_rounded,
                    color: Color(0xFF91B4D0),
                    size: 32,
                  ),
                ),

                const SizedBox(width: 15),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Menu Hari ke-$nomorHari",
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: Color.fromARGB(255, 69, 121, 180),
                        ),
                      ),

                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF91B4D0).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          mpasiData['usia'] ?? '',
                          style: const TextStyle(
                            color: Color(0xFF2D3748),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      Text(
                        mpasiData['menu'] ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF4A5568),
                          fontSize: 14,
                        ),
                      ) 
                    ],
                  ),
                ),

                Container(
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 18,
                    color: Color(0xFF91B4D0),
                  ),
                ),
              ],
            ),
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

  // Widget ini menggantikan mpasiCard Anda tanpa mengubah logika navigasi
  Widget _buildModernCard({
    required BuildContext context,
    required String title,
    required String usia,
    required String bahan,
    required Map<String, dynamic> mpasiData,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 4)),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 50, height: 50,
          decoration: BoxDecoration(color: const Color(0xFFFFDAB9), borderRadius: BorderRadius.circular(12)),
          child: const Icon(Icons.restaurant, color: Colors.white),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(usia, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
            if (bahan.isNotEmpty) Text("Nutrisi: $bahan", style: TextStyle(fontSize: 11, color: Colors.blue.shade300)),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          // FUNGSIONALITAS NAVIGASI TETAP SAMA
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DetailMPASIPersonal(
                title: title,
                image: '', // Sesuaikan jika ada field gambar
                bahan: mpasiData['bahan'] ?? '',
                caraMasak: mpasiData['cara_masak'] ?? '',
                usia: mpasiData['usia'] ?? '',
                nutrisi: mpasiData['nutrisi'] ?? '',
                tekstur: mpasiData['tekstur'] ?? '',
              ),
            ),
          );
        },
      ),
    );
  }
}