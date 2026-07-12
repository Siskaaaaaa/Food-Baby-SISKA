import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:rekomendasimpasi/Login&Register/verify_otp_page.dart';
import 'package:rekomendasimpasi/services/api_service.dart';
import 'login_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  bool setuju = false;
  bool sedangMemuat = false;

  bool _sembunyikanPassword = true;
  bool _sembunyikanKonfirmasiPassword = true;

  // Nilai default disesuaikan dengan kebutuhan API (bisa 'orang_tua' atau 'user')
  String role = 'orang_tua'; 

  final TextEditingController namaController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController konfirmasiPasswordController = TextEditingController();
  final TextEditingController tempatKerjaController = TextEditingController();

  @override
  void dispose() {
    namaController.dispose();
    emailController.dispose();
    passwordController.dispose();
    konfirmasiPasswordController.dispose();
    tempatKerjaController.dispose();
    super.dispose();
  }

  // ================== REGISTER FUNCTION ==================
  void daftarPengguna() async {
    if (namaController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        passwordController.text.trim().isEmpty ||
        konfirmasiPasswordController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua kolom wajib diisi')),
      );
      return;
    }

    if (passwordController.text != konfirmasiPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kata sandi tidak sama')),
      );
      return;
    }

    if (role == 'nutritionist' && tempatKerjaController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tempat kerja wajib diisi')),
      );
      return;
    }

    if (!setuju) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harap setujui kebijakan privasi')),
      );
      return;
    }

    setState(() => sedangMemuat = true);

    try {
      // Di dalam fungsi daftarPengguna()
        final response = await http.post(
          Uri.parse(ApiService.register),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'name': namaController.text.trim(),
            'email': emailController.text.trim(),
            'password': passwordController.text.trim(),
            'role': role,
            // Pastikan key ini 'workplace' karena di Flask kita memanggil data.get('workplace')
            'workplace': role == 'nutritionist' ? tempatKerjaController.text.trim() : '',
          }),
        );

      final result = jsonDecode(response.body);

      if (result['status'] == true) {
  await showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      title: const Row(
        children: [
          Icon(
            Icons.mark_email_read_rounded,
            color: Colors.green,
            size: 28,
          ),
          SizedBox(width: 8),
          Text("Registrasi Berhasil"),
        ],
      ),
      content: const Text(
        "Akun berhasil dibuat.\n\n"
        "Kode OTP telah dikirim ke email Anda. "
        "Silakan cek inbox atau folder spam kemudian lakukan verifikasi.",
        textAlign: TextAlign.center,
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6C9DCB),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text(
            "OK",
            style: TextStyle(color: Colors.white),
          ),
        ),
      ],
    ),
  );

  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (_) => VerifyOtpPage(
        email: emailController.text.trim(),
      ),
    ),
  );
} else {
  await showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      title: const Row(
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: Colors.orange,
            size: 28,
          ),
          SizedBox(width: 8),
          Text("Peringatan"),
        ],
      ),
      content: Text(
        result['message'] ?? 'Registrasi gagal',
        textAlign: TextAlign.center,
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6C9DCB),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text(
            "OK",
            style: TextStyle(color: Colors.white),
          ),
        ),
      ],
    ),
  );
}
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal terhubung ke server')),
      );
    } finally {
      setState(() => sedangMemuat = false);
    }
  }

  // ================== UI DESIGN ==================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF8EBAE3), // Soft Blue
              Color(0xFFFFE3D1), // Warm Peach
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Container(
                width: 400,
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 36),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Judul Atas
                    const Text(
                      "Buat Akun",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2C435A),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      "Daftar untuk mendapatkan rekomendasi MPASI terbaik.",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Colors.black54, height: 1.3),
                    ),
                    const SizedBox(height: 28),

                    // CUSTOM SELECTION UNTUK ROLE (Ganti dari Radio biasa)
                    const Text(
                      "Daftar Sebagai:",
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF2C435A)),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: _buildRoleButton("Orang Tua", "orang_tua")),
                        const SizedBox(width: 12),
                        Expanded(child: _buildRoleButton("Ahli Gizi", "nutritionist")),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // INPUT FORM FIELDS
                    _buildInputField(
                      controller: namaController,
                      hintText: "Nama Lengkap",
                      icon: Icons.person_outline_rounded,
                    ),
                    const SizedBox(height: 16),

                    _buildInputField(
                      controller: emailController,
                      hintText: "Alamat Email",
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),

                    _buildInputField(
                      controller: passwordController,
                      hintText: "Kata Sandi",
                      icon: Icons.lock_outline_rounded,
                      isPassword: true,
                      obscureText: _sembunyikanPassword,
                      onToggleVisibility: () {
                        setState(() => _sembunyikanPassword = !_sembunyikanPassword);
                      },
                    ),
                    const SizedBox(height: 16),

                    _buildInputField(
                      controller: konfirmasiPasswordController,
                      hintText: "Konfirmasi Kata Sandi",
                      icon: Icons.lock_clock_outlined,
                      isPassword: true,
                      obscureText: _sembunyikanKonfirmasiPassword,
                      onToggleVisibility: () {
                        setState(() => _sembunyikanKonfirmasiPassword = !_sembunyikanKonfirmasiPassword);
                      },
                    ),

                    // INPUT KHUSUS AHLI GIZI (Dinamis dengan Animasi Fade Sederhana jika memungkinkan)
                    if (role == 'nutritionist') ...[
                      const SizedBox(height: 16),
                      _buildInputField(
                        controller: tempatKerjaController,
                        hintText: "Tempat Kerja / Instansi",
                        icon: Icons.local_hospital_outlined,
                      ),
                    ],
                    const SizedBox(height: 16),

                    // CHECKBOX PRIVASI
                    Row(
                      children: [
                        SizedBox(
                          height: 24,
                          width: 24,
                          child: Checkbox(
                            value: setuju,
                            activeColor: const Color(0xFF6C9DCB),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                            onChanged: (v) {
                              setState(() => setuju = v!);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            "Saya menyetujui kebijakan privasi yang berlaku",
                            style: TextStyle(fontSize: 13, color: Colors.black54),
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 28),

                    // TOMBOL DAFTAR
                    Container(
                      height: 55,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF6C9DCB), Color(0xFF5383B2)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF6C9DCB).withOpacity(0.4),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        onPressed: sedangMemuat ? null : daftarPengguna,
                        child: sedangMemuat
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                              )
                            : const Text(
                                "Daftar Akun",
                                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // KEMBALI KE LOGIN
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Sudah punya akun? ", style: TextStyle(color: Colors.black54)),
                        GestureDetector(
  onTap: () {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginPage(),
      ),
    );
  },

                          child: const Text(
                            "Masuk di sini",
                            style: TextStyle(color: Color(0xFF5383B2), fontWeight: FontWeight.bold),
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
      ),
    );
  }

  // Helper Widget: Pembuat Custom Selector Button untuk Role
  Widget _buildRoleButton(String title, String roleValue) {
    bool isSelected = role == roleValue;
    return GestureDetector(
      onTap: () {
        setState(() => role = roleValue);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF6C9DCB) : const Color(0xFFF4F7FA),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF5383B2) : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF8DA3BB),
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  // Helper Widget: Pembuat Input Text Box Elegan
  Widget _buildInputField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    bool isPassword = false,
    bool obscureText = false,
    VoidCallback? onToggleVisibility,
    TextInputType? keyboardType,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF4F7FA),
        borderRadius: BorderRadius.circular(16),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        style: const TextStyle(color: Color(0xFF2C435A)),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: const Color(0xFF8DA3BB)),
          hintText: hintText,
          hintStyle: const TextStyle(color: Colors.black38, fontSize: 14),
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                    obscureText ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    color: const Color(0xFF8DA3BB),
                  ),
                  onPressed: onToggleVisibility,
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }
}