import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:rekomendasimpasi/services/api_service.dart';
import 'detail_artikel_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ArtikelPage extends StatefulWidget {
  const ArtikelPage({super.key});

  @override
  State<ArtikelPage> createState() => _ArtikelPageState();
}

class _ArtikelPageState extends State<ArtikelPage> {
  static const primaryColor = Color(0xffAEC6D4);

late Future<List<dynamic>> artikelFuture;

  @override
  void initState() {
    super.initState();
    artikelFuture = loadArtikel();
  }


Future<List<dynamic>> loadArtikel() async {
  final prefs = await SharedPreferences.getInstance();
  final userId = prefs.getInt('user_id');

  print("USER ID = $userId");

  if (userId == null) return [];

  final data = await ApiService.getArtikelByUser(userId);

  print("DATA ARTIKEL = $data");

  return data;
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),

      // ================= APPBAR =================
      appBar: AppBar(
        backgroundColor: primaryColor,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Artikel",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        child: Column(
          children: [

            // ================= SEARCH =================
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  )
                ],
              ),
              child: const TextField(
                decoration: InputDecoration(
                  icon: Icon(Iconsax.search_normal, color: primaryColor),
                  border: InputBorder.none,
                  hintText: "Cari artikel...",
                ),
              ),
            ),

            const SizedBox(height: 15),

            // ================= LIST ARTIKEL =================
            Expanded(
              child: FutureBuilder<List<dynamic>>(
                future: artikelFuture,
                builder: (context, snapshot) {

                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

if (snapshot.hasError) {
  return Center(
    child: Text("Error : ${snapshot.error}"),
  );
}

if (!snapshot.hasData || snapshot.data!.isEmpty) {
  return const Center(
    child: Text("Belum ada artikel"),
  );
}

                  final artikelList = snapshot.data!;

                  return ListView.builder(
                    itemCount: artikelList.length,
                    itemBuilder: (context, index) {
                      final item = artikelList[index];

                      return _buildCard(
                        context: context,
                        title: item['judul'] ?? '',
                        desc: item['deskripsi'] ?? '',
                        foto: item['foto'] ?? '',

                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= CARD =================
  Widget _buildCard({
    required BuildContext context,
    required String title,
    required String desc,
    required String foto,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [

          // ICON
ClipRRect(
  borderRadius: BorderRadius.circular(12),
  child: foto.isNotEmpty
      ? Image.network(
          "${ApiService.baseUrl}/uploads/artikel/$foto",
          width: 55,
          height: 55,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              width: 55,
              height: 55,
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.broken_image,
                color: primaryColor,
              ),
            );
          },
        )
      : Container(
          width: 55,
          height: 55,
          decoration: BoxDecoration(
            color: primaryColor.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.article,
            color: primaryColor,
          ),
        ),
),
          const SizedBox(width: 12),

          // CONTENT
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  desc,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),

                const SizedBox(height: 8),

                // ================= BUTTON BACA =================
                Align(
                  alignment: Alignment.centerRight,
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DetailArtikelPage(
                            title: title,
                            desc: desc,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(255, 91, 138, 166),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        "Baca",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),

              ],
            ),
          )
        ],
      ),
    );
  }
}