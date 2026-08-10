import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:rekomendasimpasi/Admin/admin_dashboard_page.dart';
import 'package:rekomendasimpasi/Login&Register/forgot_password_page.dart';
import 'package:rekomendasimpasi/ahli_gizi/home_nutritionist_page.dart';
import 'package:rekomendasimpasi/services/api_service.dart';
import '../Home/home_page.dart';
import 'register_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_sign_in/google_sign_in.dart';


class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _isPasswordHidden = true;
  bool isLoading = false;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final GoogleSignIn _googleSignIn = GoogleSignIn(
  scopes: ['email'],
);

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

Future<void> googleLogin() async {
  try {
    setState(() {
      isLoading = true;
    });

    await _googleSignIn.signOut();

    final GoogleSignInAccount? account =
        await _googleSignIn.signIn();

    if (account == null) {
      setState(() {
        isLoading = false;
      });
      return;
    }

    final response = await http.post(
      Uri.parse(ApiService.googleLogin),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "email": account.email,
        "name": account.displayName,
        "google_id": account.id,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data["status"] == true) {

      SharedPreferences prefs =
          await SharedPreferences.getInstance();

      // JWT
      await prefs.setString("token", data["token"]);

      // User
      await prefs.setInt("user_id", data["user"]["id"]);
      await prefs.setString("user_name", data["user"]["name"]);
      await prefs.setString("user_email", data["user"]["email"]);
      await prefs.setString("user_role", data["user"]["role"]);

      String role = data["user"]["role"];

      if (!mounted) return;

    if (role == "orang_tua") {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
      );
    } else if (role == "nutritionist") {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeNutritionistPage()),
      );
    } else if (role == "admin") {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AdminDashboardPage()),
      );
    } else {
      showMessage("Role tidak dikenali");
    }
    
    } else {
      showMessage(data["message"]);
    }

  } catch (e) {
    showMessage(e.toString());
  }

  if (mounted) {
    setState(() {
      isLoading = false;
    });
  }
}

void showMessage(String message) {
  if (!mounted) return;

  showGeneralDialog(
  context: context,
  barrierDismissible: true,
  barrierLabel: "",
  barrierColor: Colors.black54,
  transitionDuration: const Duration(milliseconds: 300),
  pageBuilder: (_, __, ___) {
    return Center(
      child: Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
  mainAxisSize: MainAxisSize.min,
  children: [
    Container(
      width: 80,
      height: 80,
      decoration: const BoxDecoration(
        color: Color(0xFFE8F3FF),
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.info_outline_rounded,
        size: 45,
        color: Color(0xFF5383B2),
      ),
    ),

    const SizedBox(height: 20),

    const Text(
      "Informasi",
      style: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: Color(0xFF2C435A),
      ),
    ),

    const SizedBox(height: 12),

    Text(
      message,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontSize: 15,
        color: Colors.black54,
        height: 1.5,
      ),
    ),

    const SizedBox(height: 25),

    SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6C9DCB),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        onPressed: () => Navigator.pop(context),
        child: const Text(
          "OK",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
    ),
  ],
),
        ),
      ),
    );
  },
  transitionBuilder: (_, animation, __, child) {
    return ScaleTransition(
      scale: CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
      ),
      child: FadeTransition(
        opacity: animation,
        child: child,
      ),
    );
  },
);
}
  // ================= LOGIN FUNCTION (BACKEND) =================
  Future<void> login() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      showMessage("Email dan kata sandi harus diisi");
      return;
    }

    setState(() => isLoading = true);

    try {
      final url = Uri.parse(ApiService.login);
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == true) {
        final user = data['user'];

        final int userId = user['id'];
        final String name = user['name'];
        final String emailUser = user['email'];
        final String role = user['role'];

        // ================= SIMPAN SESSION =================
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setInt('user_id', userId);
        await prefs.setString('user_name', name);
        await prefs.setString('user_email', emailUser);
        await prefs.setString('user_role', role);

        print("LOGIN SUCCESS");
        print("ROLE : $role");

        // ================= ROLE REDIRECT =================
        if (role == 'orang_tua') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const HomePage()),
          );
        } 
        else if (role == 'nutritionist') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const HomeNutritionistPage()),
          );
        } 

        else if (role == 'admin') { // <-- TAMBAHKAN INI UNTUK ADMIN
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const AdminDashboardPage()), // Pastikan file halaman admin sudah di-import
          );
        } 
        else {
          showMessage("Role tidak dikenali");
        }
        

      } else {
        showMessage(data['message'] ?? "Login gagal");
      }
    } catch (e) {
      showMessage("Terjadi kesalahan:\n$e");
    }

    setState(() => isLoading = false);
  }

  // ================= UI (MODERN & PREMIUM DESIGN) =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // Latar belakang menggunakan kombinasi gradient biru lembut ke peach hangat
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
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                width: 400,
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 36),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95), // Efek transparan murni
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
                    // Ilustrasi Icon Mini di atas Judul
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: const BoxDecoration(
                          color: Color(0xFFFFEAD9), // Light peach background
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.child_care_rounded,
                          size: 40,
                          color: Color(0xFFE89A6E), // Deep Peach accent
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Judul Utama
                    const Text(
                      "Masuk ke Akun",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 26, 
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2C435A), // Warna teks gelap elegan
                        letterSpacing: 0.5,
                      ),
                    ),
                    
                    const SizedBox(height: 8),
                    const Text(
                      "Yuk, masuk untuk mendapatkan rekomendasi menu MPASI personal terbaik untuk si kecil.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // INPUT EMAIL
                    _buildInputField(
                      controller: emailController,
                      hintText: "Alamat Email",
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 18),

                    // INPUT PASSWORD
                    // INPUT PASSWORD
_buildInputField(
  controller: passwordController,
  hintText: "Kata Sandi",
  icon: Icons.lock_outline_rounded,
  isPassword: true,
  obscureText: _isPasswordHidden,
  onToggleVisibility: () {
    setState(() {
      _isPasswordHidden = !_isPasswordHidden;
    });
  },
),

const SizedBox(height: 8),

Align(
  alignment: Alignment.centerRight,
  child: TextButton(
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const ForgotPasswordPage(),
        ),
      );
    },
    child: const Text(
      "Lupa Kata Sandi?",
      style: TextStyle(
        color: Color(0xFF5383B2),
        fontWeight: FontWeight.w600,
      ),
    ),
  ),
),

const SizedBox(height: 20),

                    // TOMBOL MASUK (GRADIENT BUTTON)
                    Container(
                      height: 55,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF6C9DCB), // Blue
                            Color(0xFF5383B2), // Darker Blue
                          ],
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
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        // FIXED: Mengembalikan pemanggilan fungsi login asli kamu
                        onPressed: isLoading ? null : login, 
                        child: isLoading
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : const Text(
                                "Masuk",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1,
                                ),
                              ),
                              
                      ),
                    ),
                    const SizedBox(height: 28),
                    const SizedBox(height: 20),

// ================= GOOGLE LOGIN BUTTON =================
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: OutlinedButton.icon(
                          onPressed: isLoading ? null : googleLogin,
                          icon: const Icon(
                            Icons.login,
                            color: Colors.red,
                            size: 24,
                          ),
                          label: const Text(
                            "Masuk dengan Google",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            side: const BorderSide(
                              color: Color(0xFFE0E0E0),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),

const SizedBox(height: 25),
                    // TEXT DAFTAR / REGISTER
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          "Belum punya akun? ",
                          style: TextStyle(color: Colors.black54, fontSize: 14),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const RegisterPage(),
                              ),
                            );
                          },
                          child: const Text(
                            "Daftar Sekarang",
                            style: TextStyle(
                              color: Color(0xFF5383B2),
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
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

  // Helper Widget untuk membuat TextField kustom agar kode utama ringkas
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
        color: const Color(0xFFF4F7FA), // Warna dasar input yang soft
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