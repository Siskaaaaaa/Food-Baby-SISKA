import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // <--- Import ini
import 'package:rekomendasimpasi/Login&Register/login_page.dart';
import 'package:rekomendasimpasi/Login&Register/register_page.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFFCFDFE), // Putih bersih premium
      body: Stack(
        children: [
          // ================= ORNAMEN LATAR BELAKANG =================
          Positioned(
            top: -screenSize.width * 0.2,
            right: -screenSize.width * 0.1,
            child: Container(
              width: screenSize.width * 0.7,
              height: screenSize.width * 0.7,
              decoration: const BoxDecoration(
                color: Color(0xFFFFEAD9), // Soft Peach
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -screenSize.width * 0.3,
            left: -screenSize.width * 0.2,
            child: Container(
              width: screenSize.width * 0.8,
              height: screenSize.width * 0.8,
              decoration: const BoxDecoration(
                color: Color(0xFFE7F1FA), // Soft Blue
                shape: BoxShape.circle,
              ),
            ),
          ),

          // ================= KONTEN UTAMA =================
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 10),

                    // --- ILUSTRASI UTAMA FLOATING ---
                    Container(
                      width: 240,
                      height: 240,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF6C9DCB).withOpacity(0.15),
                            blurRadius: 30,
                            offset: const Offset(0, 15),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: ClipOval(
                          child: Image.asset(
                            "assets/images/babyfood.jpg",
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: const Color(0xFFF4F7FA),
                                child: const Icon(
                                  Icons.child_care_rounded,
                                  size: 90,
                                  color: Color(0xFF8DA3BB),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 50),

                    // --- REVOLUSI TIPOGRAFI (FONT BARU) ---
                    Text(
                      "Selamat Datang di",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF8DA3BB), // Abu-abu kebiruan soft
                        letterSpacing: 2, // Memberikan jarak antar huruf agar estetik
                      ),
                    ),
                    const SizedBox(height: 8),
                    
                    // Nama aplikasi menggunakan DynaPuff (opsi lebih modern & imut dibanding Pacifico)
                    Text(
                      "Food Baby",
                      style: GoogleFonts.dynaPuff(
                        fontSize: 44,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2C435A), // Biru gelap mewah
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        "Rekomendasi menu MPASI personal berbasis AI dan panduan nutrisi terbaik untuk tumbuh kembang si kecil.",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          color: const Color(0xFF64748B), // Slate grey yang nyaman dibaca
                          height: 1.6, // Memberikan spasi antar baris kalimat
                          fontWeight: FontWeight.w400,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                    const SizedBox(height: 55),

                    // --- TOMBOL UTAMA: DAFTAR ---
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6C9DCB),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const RegisterPage()),
                          );
                        },
                        child: Text(
                          "Buat Akun",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // --- TOMBOL KEDUA: MASUK ---
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFE2E8F0), width: 2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          backgroundColor: Colors.white,
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const LoginPage()),
                          );
                        },
                        child: Text(
                          "Sudah Punya Akun? Masuk",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            color: const Color(0xFF5383B2),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}