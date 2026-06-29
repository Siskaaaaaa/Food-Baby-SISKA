import 'package:flutter/material.dart';
import 'package:rekomendasimpasi/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'riwayat_mpasi.dart';

class DetailMPASIPersonal extends StatelessWidget {
  final String title;
  final String image;
  final String bahan;
  final String caraMasak;
  final String usia;
  final String nutrisi;
  final String tekstur;

  const DetailMPASIPersonal({
    super.key,
    required this.title,
    required this.image,
    required this.bahan,
    required this.caraMasak,
    required this.usia,
    required this.nutrisi,
    required this.tekstur,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF91B4D0),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Detail MPASI",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),

      body: Container(
        margin: const EdgeInsets.only(top: 18),
        decoration: const BoxDecoration(
          color: Color(0xFFFDF6F0),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(40),
            topRight: Radius.circular(40),
          ),
        ),

        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ================= HERO IMAGE (lebih clean) =================
              ClipRRect(
                borderRadius: BorderRadius.circular(25),
                child: Stack(
                  children: [
                    Container(
                      height: 210,
                      width: double.infinity,
                      color: Colors.white,
                      child: image.isNotEmpty
                          ? Image.asset(image, fit: BoxFit.cover)
                          : const Icon(Icons.fastfood, size: 70, color: Color(0xFF91B4D0)),
                    ),

                    // gradient biar lebih soft
                    Container(
                      height: 210,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black.withOpacity(0.35),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),

                    // badge usia (lebih elegan)
                    Positioned(
                      bottom: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          "👶 $usia",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2D3E4E),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // ================= TITLE =================
              Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF2D3E4E),
                ),
              ),

              const SizedBox(height: 14),

              // ================= BADGES (lebih rapi column bukan row penuh rame) =================
              Row(
                children: [
                  _miniBadge("🥕 Nutrisi", nutrisi, const Color(0xFFFFC107)),
                  const SizedBox(width: 10),
                  _miniBadge("🥣 Tekstur", tekstur, const Color(0xFF4CAF50)),
                ],
              ),

              const SizedBox(height: 18),

              // ================= SECTIONS =================
              _buildBahanSection(context, bahan),
              const SizedBox(height: 12),

              _section("👩‍🍳 Cara Masak", caraMasak),

              const SizedBox(height: 28),
              
              // ================= BUTTON =================
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () async {
                    try {
                      final prefs = await SharedPreferences.getInstance();
                      final userId = prefs.getInt("user_id");

                      if (userId == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("User belum login"),
                          ),
                        );
                        return;
                      }

                      bool berhasil = await ApiService.insertRiwayatMpasi(
                        userId: userId,
                        title: title,
                        image: image,
                        bahan: bahan,
                        caraMasak: caraMasak,
                        usia: usia,
                        nutrisi: nutrisi,
                        tekstur: tekstur,
                      );

                      print("USER ID = $userId");
                      print("HASIL INSERT = $berhasil");

                      if (berhasil && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Berhasil disimpan ke riwayat"),
                          ),
                        );

                        if (berhasil && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Berhasil disimpan ke riwayat"),
                            ),
                          );

                          Navigator.pop(context);
                        }
                      }
                    } catch (e) {
                      print("ERROR INSERT: $e");
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF9D80),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    "Simpan ke Riwayat",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
Widget _buildBahanSection(BuildContext context, String bahan) {
  List<String> items =
      bahan.split(",").map((e) => e.trim()).toList();

  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFF1F1F1)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "🍽️ Bahan-Bahan",
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Color(0xFF91B4D0),
          ),
        ),
        const SizedBox(height: 10),

        ...items.map(
          (e) => Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFF7FBFF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Text(
                  "• ",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Expanded(
                  child: Text(
                    e.replaceAll("\n", " ").trim(),
                    style: const TextStyle(
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
  // ================= SECTION CARD =================
  Widget _section(String title, String content) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F1F1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF91B4D0),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            content,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.5,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  // ================= MINI BADGE =================
  Widget _miniBadge(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}