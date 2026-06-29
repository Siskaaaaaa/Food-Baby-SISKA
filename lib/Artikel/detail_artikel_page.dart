import 'package:flutter/material.dart';

class DetailArtikelPage extends StatelessWidget {
  final String title;
  final String desc;

  const DetailArtikelPage({
    super.key,
    required this.title,
    required this.desc,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),

      // ================= APPBAR =================
      appBar: AppBar(
        backgroundColor: const Color(0xffAEC6D4),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white), // back icon putih

        title: const Text(
          "Artikel",
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white, // ✅ INI YANG BIKIN TULISAN PUTIH
          ),
        ),
      ),
      
      // ================= BODY =================
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [

              // ================= CARD ARTIKEL =================
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // ================= TITLE =================
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        height: 1.3,
                        color: Colors.black87,
                      ),
                    ),

                    const SizedBox(height: 10),

                    // garis kecil elegan
                    Container(
                      width: 70,
                      height: 3,
                      decoration: BoxDecoration(
                        color: const Color(0xffAEC6D4),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // ================= DESC =================
                    Text(
                      desc,
                      textAlign: TextAlign.justify,
                      style: const TextStyle(
                        fontSize: 15.5,
                        height: 1.8,
                        color: Colors.black87,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}