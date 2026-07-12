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
      foto: json['foto']??'',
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

  Future<int?> getUserId() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getInt('user_id');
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
      appBar: AppBar(
        title: const Text("Artikel Edukasi"),
        backgroundColor: const Color(0xFF6C9DCB),
      ),

        floatingActionButton: FloatingActionButton(
        onPressed: () async {
  final prefs = await SharedPreferences.getInstance();
  int? userId = prefs.getInt('user_id');

  if (userId == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("User tidak ditemukan"),
      ),
    );
    return;
  }

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => AddArtikelPage(
        nutritionistId: userId,
      ),
    ),
  );
},
        backgroundColor: const Color(0xFF4F7DA8),
        child: const Icon(Icons.add, color: Colors.white),
      ),

      body: FutureBuilder<List<Artikel>>(
        
        future: futureArtikel,
        builder: (context, snapshot) {

          /// LOADING
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          /// ERROR
          if (snapshot.hasError) {
            return Center(
              child: Text(
                "Error: ${snapshot.error}",
                textAlign: TextAlign.center,
              ),
            );
          }

          final artikelList = snapshot.data ?? [];

          /// EMPTY
          if (artikelList.isEmpty) {
            return const Center(
              child: Text("Data artikel kosong"),
            );
          }

          /// LIST DATA
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: artikelList.length,
            itemBuilder: (context, index) {
              final artikel = artikelList[index];

              return Container(
                margin: const EdgeInsets.only(bottom: 15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: const Color.fromARGB(255, 255, 255, 255).withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
child: ListTile(
  contentPadding: const EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 10,
  ),

  /// ICON AWAL
leading: artikel.foto.isNotEmpty
    ? ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.network(
          "${ApiService.baseUrl}/uploads/artikel/${artikel.foto}",
          width: 60,
          height: 60,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return const CircleAvatar(
              child: Icon(Icons.broken_image),
            );
          },
        ),
      )
    : const CircleAvatar(
        child: Icon(Icons.image),
      ),

  /// JUDUL
  title: Text(
    artikel.judul,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: const TextStyle(
      fontWeight: FontWeight.bold,
      fontSize: 14,
    ),
  ),

  /// DESKRIPSI
  subtitle: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: 4),
      Text(
        artikel.deskripsi,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 12,
          color: Colors.grey[600],
        ),
      ),
      const SizedBox(height: 4),
      Text(
        artikel.createdAt,
        style: const TextStyle(
          fontSize: 11,
          color: Colors.grey,
        ),
      ),
    ],
  ),

  /// BUTTON EDIT DAN DELETE
  trailing: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton(
        icon: const Icon(
          Icons.edit,
          color: Colors.blue,
        ),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddArtikelPage(
                artikel: artikel,
                nutritionistId: artikel.nutritionistId,
              ),
            ),
          ).then((_) {
  setState(() {
    futureArtikel = ApiService.getArtikelByNutritionist(
      artikel.nutritionistId,
    );
  });
});
        },
      ),
IconButton(
  icon: const Icon(
    Icons.delete,
    color: Colors.red,
  ),
  onPressed: () {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),

          title: const Text(
            "Hapus Artikel",
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),

          content: const Text(
            "Apakah Anda yakin ingin menghapus artikel ini?",
          ),

          actions: [

            // Tombol Batal
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text(
                "Batal",
                style: TextStyle(
                  color: Colors.grey,
                ),
              ),
            ),

            // Tombol Hapus
ElevatedButton(
  style: ElevatedButton.styleFrom(
    backgroundColor: Colors.red,
  ),
  onPressed: () async {

    bool success = await ApiService.deleteArtikel(artikel.id);

    Navigator.pop(context); // tutup dialog

    if (success) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Artikel berhasil dihapus",
          ),
          duration: Duration(seconds: 2),
        ),
      );

      setState(() {
        futureArtikel = ApiService.getArtikelByNutritionist(
          artikel.nutritionistId,
        );
      });

    } else {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Gagal menghapus artikel",
          ),
        ),
      );

    }

  },
  child: const Text(
    "Hapus",
    style: TextStyle(
      color: Colors.white,
    ),
  ),
),
          ],
        );
      },
    );
  },
),
                    ],
                  ),

                  onTap: () {},
                ),
              );
            },
          );
        },
      ),
    );
  }
}