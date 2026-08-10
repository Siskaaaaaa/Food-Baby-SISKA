import 'package:flutter/material.dart';
import 'package:rekomendasimpasi/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'riwayat_mpasi.dart';
import 'package:url_launcher/url_launcher.dart';

class DetailMPASIPersonal extends StatelessWidget {
  final String title;
  final String image;
  final String bahan;
  final String caraMasak;
  final String usia;
  final String nutrisi;
  final String tekstur;
  final String porsi;
  final String url;

  const DetailMPASIPersonal({
    super.key,
    required this.title,
    required this.image,
    required this.bahan,
    required this.caraMasak,
    required this.usia,
    required this.nutrisi,
    required this.tekstur,
    required this.porsi,
    required this.url,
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
Container(
  width: double.infinity,
  padding: const EdgeInsets.all(22),
  decoration: BoxDecoration(
    gradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFF4A90E2), // Biru terang yang mencolok
        Color(0xFF2C3E50), // Biru gelap elegan (Navy)
      ],
    ),
    borderRadius: BorderRadius.circular(26),
    boxShadow: [
      BoxShadow(
        color: const Color(0xFF4A90E2).withOpacity(0.4),
        blurRadius: 20,
        offset: const Offset(0, 10),
      ),
    ],
  ),
  child: Stack(
    children: [
      Positioned(
        right: -30,
        top: -30,
        child: Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12),
            shape: BoxShape.circle,
          ),
        ),
      ),
      Positioned(
        bottom: -40,
        right: 20,
        child: Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.06),
            shape: BoxShape.circle,
          ),
        ),
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.restaurant_menu_rounded, size: 14, color: Colors.white),
                SizedBox(width: 6),
                Text(
                  "Rekomendasi MPASI",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              height: 1.3,
              shadows: [
                Shadow(color: Colors.black26, offset: Offset(0, 2), blurRadius: 4),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _headerChip("👶 $usia"),
              _headerChip("🥕 $nutrisi"),
              _headerChip("🥣 $tekstur"),
              _headerChip("🍽️ $porsi"),
            ],
          ),
        ],
      ),
    ],
  ),
),
              const SizedBox(height: 14),
              
              // ================= SECTIONS =================
              _buildBahanSection(context, bahan),
              const SizedBox(height: 12),

              _buildUrlSection(context, url),
              const SizedBox(height: 12),

              _buildCaraMasakSection(caraMasak),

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
                        porsi: porsi,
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
  final items = bahan
      .split(RegExp(r'[,\n]+'))
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  final colors = [
    const Color(0xFFFFB74D), // Orange
    const Color(0xFF81C784), // Green
    const Color(0xFF64B5F6), // Blue
    const Color(0xFFE57373), // Pink
    const Color(0xFFBA68C8), // Purple
    const Color(0xFFFFD54F), // Amber
  ];

  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: const Color(0xFFF1F1F1),
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.05),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        /// HEADER
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.kitchen_rounded,
                color: Color(0xFFFFA726),
                size: 18,
              ),
            ),

            const SizedBox(width: 10),

            const Text(
              "Bahan-Bahan",
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3142),
              ),
            ),

            const Spacer(),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF91B4D0).withOpacity(.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                "${items.length} Item",
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF91B4D0),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        /// GRID
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            mainAxisExtent: 52,
          ),
          itemBuilder: (context, index) {
            final color = colors[index % colors.length];

            return Container(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: color.withOpacity(.12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: color.withOpacity(.35),
                ),
              ),
              child: Text(
                items[index],
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF3F414E),
                  height: 1.25,
                ),
              ),
            );
          },
        ),
      ],
    ),
  );
}
  // ================= SECTION CARD =================
Widget _buildCaraMasakSection(String caraMasak) {
  final steps = caraMasak
      .split(RegExp(r'\n+'))
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  final colors = [
    const Color(0xFFFFB74D), // Orange
    const Color(0xFF81C784), // Hijau
    const Color(0xFF64B5F6), // Biru
    const Color(0xFFE57373), // Pink
    const Color(0xFFBA68C8), // Ungu
    const Color(0xFFFFD54F), // Kuning
  ];

  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0xFFF1F1F1)),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.04),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.soup_kitchen_rounded,
                color: Color(0xFF66BB6A),
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              "Cara Memasak",
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3142),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        ...List.generate(steps.length, (index) {
          final color = colors[index % colors.length];

          // Membersihkan nomor bawaan teks jika ada (misal: "1. Cuci...") agar tidak double dengan nomor urut otomatis
          final cleanStepText = steps[index].replaceFirst(RegExp(r'^\d+\.\s*'), '');

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: color.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Nomor Urut Langkah (Minimalis & Rapi, Menggantikan kotak besar sebelumnya)
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: color.withOpacity(0.4),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    "${index + 1}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                
                const SizedBox(width: 12),

                // Teks Langkah Memasak
                Expanded(
                  child: Text(
                    cleanStepText,
                    style: const TextStyle(
                      fontSize: 13.5,
                      height: 1.45,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF3F414E),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    ),
  );
}

Widget _buildUrlSection(BuildContext context, String url) {
  if (url.trim().isEmpty) {
    return const SizedBox.shrink();
  }

  String cleanUrl = url.trim();

  // Mengambil URL asli dari format Markdown:
  // [https://youtu.be/xxxxx](https://youtu.be/xxxxx)
  final markdownMatch = RegExp(
    r'\]\((https?://[^)]+)\)',
  ).firstMatch(cleanUrl);

  if (markdownMatch != null) {
    cleanUrl = markdownMatch.group(1)!;
  } else {
    // Jika bukan format Markdown, ambil URL langsung
    final urlMatch = RegExp(
      r'https?://[^\s\])]+',
    ).firstMatch(cleanUrl);

    if (urlMatch != null) {
      cleanUrl = urlMatch.group(0)!;
    }
  }

  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: const Color(0xFFF1F1F1),
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.04),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEBEE),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.play_circle_fill_rounded,
                color: Color(0xFFE53935),
                size: 20,
              ),
            ),

            const SizedBox(width: 10),

            const Expanded(
              child: Text(
                "Video Resep",
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D3142),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () async {
            final uri = Uri.tryParse(cleanUrl);

            if (uri == null ||
                !uri.hasScheme ||
                !uri.hasAuthority) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("URL video tidak valid"),
                ),
              );
              return;
            }

            try {
              final launched = await launchUrl(
                uri,
                mode: LaunchMode.externalApplication,
              );

              if (!launched && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Tidak dapat membuka video"),
                  ),
                );
              }
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      "Terjadi kesalahan saat membuka video",
                    ),
                  ),
                );
              }
            }
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 13,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF5F5),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: const Color(0xFFFFCDD2),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.link_rounded,
                  color: Color(0xFFE53935),
                  size: 20,
                ),

                const SizedBox(width: 10),

const Expanded(
  child: Text(
    "Tonton Video Resep",
    style: TextStyle(
      fontSize: 13,
      color: Color(0xFFE53935),
      fontWeight: FontWeight.w700,
    ),
  ),
),
                const SizedBox(width: 8),

                const Icon(
                  Icons.open_in_new_rounded,
                  color: Color(0xFFE53935),
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
Widget _headerChip(String text) {
  return Container(
    padding: const EdgeInsets.symmetric(
      horizontal: 12,
      vertical: 6,
    ),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(.22),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w600,
        fontSize: 12,
      ),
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