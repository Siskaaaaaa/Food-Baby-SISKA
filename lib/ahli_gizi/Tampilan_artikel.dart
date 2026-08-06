import 'package:flutter/material.dart';
import 'package:rekomendasimpasi/ahli_gizi/add_artikel_page.dart';
import 'package:rekomendasimpasi/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Artikel {
  final int id;
  final String judul;
  final String deskripsi;
  final String createdAt;
  final String foto;
  final int nutritionistId;

  Artikel({
    required this.id,
    required this.judul,
    required this.deskripsi,
    required this.createdAt,
    required this.foto,
    required this.nutritionistId,
  });

  factory Artikel.fromJson(Map<String, dynamic> json) {
    return Artikel(
      id: json['id'] ?? 0,
      judul: json['judul'] ?? '',
      deskripsi: json['deskripsi'] ?? '',
      createdAt: json['created_at'] ?? '',
      foto: json['foto'] ?? '',
      nutritionistId: json['nutritionist_id'] ?? 0,
    );
  }
}

/// =======================
/// HALAMAN LIST ARTIKEL (API FLASK)
/// =======================
class TampilanArtikel extends StatefulWidget {
  const TampilanArtikel({super.key});

  @override
  State<TampilanArtikel> createState() => _TampilanArtikelState();
}

class _TampilanArtikelState extends State<TampilanArtikel> {
  late Future<List<Artikel>> futureArtikel;

  @override
  void initState() {
    super.initState();
    loadArtikel();
  }

  Future<void> loadArtikel() async {
    final prefs = await SharedPreferences.getInstance();
    int? userId = prefs.getInt('user_id');

    if (userId == null) return;

    setState(() {
      futureArtikel = ApiService.getArtikelByNutritionist(userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC), // Background lembut modern
      appBar: AppBar(
        title: const Text(
          "Artikel Edukasi",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF6C9DCB),
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final prefs = await SharedPreferences.getInstance();
          int? userId = prefs.getInt('user_id');

          if (userId == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("User tidak ditemukan")),
            );
            return;
          }

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddArtikelPage(nutritionistId: userId),
            ),
          ).then((_) => loadArtikel());
        },
        backgroundColor: const Color(0xFF4F7DA8),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          "Tambah Artikel",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),

      body: FutureBuilder<List<Artikel>>(
        future: futureArtikel,
        builder: (context, snapshot) {
          /// LOADING
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF6C9DCB)),
            );
          }

          /// ERROR
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text(
                  "Terjadi kesalahan:\n${snapshot.error}",
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ),
            );
          }

          final artikelList = snapshot.data ?? [];

          /// EMPTY
          if (artikelList.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.article_outlined, size: 75, color: Colors.grey.shade300),
                  const SizedBox(height: 12),
                  Text(
                    "Belum ada artikel edukasi",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Yuk, buat artikel pertamamu sekarang!",
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade400),
                  ),
                ],
              ),
            );
          }

          /// LIST DATA (CARD STYLE)
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: artikelList.length,
            physics: const BouncingScrollPhysics(),
            itemBuilder: (context, index) {
              final artikel = artikelList[index];

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        // Tambahkan navigasi ke detail artikel jika diperlukan di sini
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            /// FOTO ARTIKEL
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: artikel.foto.isNotEmpty
                                  ? Image.network(
                                      "${ApiService.baseUrl}/uploads/artikel/${artikel.foto}",
                                      width: 75,
                                      height: 75,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) {
                                        return Container(
                                          width: 75,
                                          height: 75,
                                          color: Colors.grey.shade100,
                                          child: const Icon(Icons.broken_image, color: Colors.grey),
                                        );
                                      },
                                    )
                                  : Container(
                                      width: 75,
                                      height: 75,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEAF7EE),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(Icons.article, color: Color(0xFF6C9DCB), size: 30),
                                    ),
                            ),
                            const SizedBox(width: 14),

                            /// INFORMASI JUDUL, DESKRIPSI & TANGGAL
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    artikel.judul,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: Color(0xFF2C435A),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    artikel.deskripsi,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600,
                                      height: 1.3,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Icon(Icons.calendar_today_rounded, size: 12, color: Colors.grey.shade400),
                                      const SizedBox(width: 4),
                                      Text(
                                        artikel.createdAt,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey.shade500,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),

                            /// TOMBOL AKSI (EDIT & DELETE)
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                InkWell(
                                  borderRadius: BorderRadius.circular(8),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => AddArtikelPage(
                                          artikel: artikel,
                                          nutritionistId: artikel.nutritionistId,
                                        ),
                                      ),
                                    ).then((_) => loadArtikel());
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(6.0),
                                    child: Icon(Icons.edit_rounded, size: 20, color: Colors.blue.shade400),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                InkWell(
                                  borderRadius: BorderRadius.circular(8),
                                  onTap: () {
                                    showDialog(
                                      context: context,
                                      builder: (context) {
                                        return AlertDialog(
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          title: const Text(
                                            "Hapus Artikel",
                                            style: TextStyle(fontWeight: FontWeight.bold),
                                          ),
                                          content: const Text(
                                            "Apakah Anda yakin ingin menghapus artikel ini dari daftar?",
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.pop(context),
                                              child: const Text("Batal", style: TextStyle(color: Colors.grey)),
                                            ),
                                            ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.redAccent,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(10),
                                                ),
                                              ),
                                              onPressed: () async {
                                                bool success = await ApiService.deleteArtikel(artikel.id);
                                                Navigator.pop(context);

                                                if (success) {
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    const SnackBar(content: Text("Artikel berhasil dihapus")),
                                                  );
                                                  loadArtikel();
                                                } else {
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    const SnackBar(content: Text("Gagal menghapus artikel")),
                                                  );
                                                }
                                              },
                                              child: const Text("Hapus", style: TextStyle(color: Colors.white)),
                                            ),
                                          ],
                                        );
                                      },
                                    );
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(6.0),
                                    child: Icon(Icons.delete_outline_rounded, size: 20, color: Colors.red.shade400),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}