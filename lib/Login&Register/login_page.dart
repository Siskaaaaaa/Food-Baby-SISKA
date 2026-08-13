import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:rekomendasimpasi/Admin/admin_dashboard_page.dart';
import 'package:rekomendasimpasi/Login&Register/forgot_password_page.dart';
import 'package:rekomendasimpasi/Login&Register/register_page.dart';

import 'package:rekomendasimpasi/StatusVerifikasi/status_verifikasi_page.dart';

import 'package:rekomendasimpasi/ahli_gizi/data_ahli_gizi_page.dart';
import 'package:rekomendasimpasi/ahli_gizi/home_nutritionist_page.dart';

import 'package:rekomendasimpasi/services/api_service.dart';

import '../Home/home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // ============================================================
  // VARIABLE
  // ============================================================

  bool _isPasswordHidden = true;
  bool isLoading = false;

  final TextEditingController emailController =
      TextEditingController();

  final TextEditingController passwordController =
      TextEditingController();

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email'],
  );

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();

    super.dispose();
  }

  // ============================================================
  // GOOGLE LOGIN
  // ============================================================

  Future<void> googleLogin() async {
    try {
      if (mounted) {
        setState(() {
          isLoading = true;
        });
      }

      // Logout Google sebelumnya
      await _googleSignIn.signOut();

      // Login Google
      final GoogleSignInAccount? account =
          await _googleSignIn.signIn();

      // User membatalkan login
      if (account == null) {
        if (mounted) {
          setState(() {
            isLoading = false;
          });
        }

        return;
      }

      // ========================================================
      // KIRIM DATA GOOGLE KE BACKEND
      // ========================================================

      final response = await http.post(
        Uri.parse(ApiService.googleLogin),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'email': account.email,
          'name': account.displayName,
          'google_id': account.id,
        }),
      );

      print("GOOGLE LOGIN RESPONSE:");
      print(response.body);

      final data = jsonDecode(response.body);

      // ========================================================
      // LOGIN BERHASIL
      // ========================================================

      if (response.statusCode == 200 &&
          data['status'] == true) {
        final user = data['user'];

        final int userId = user['id'];

        final String name =
            user['name']?.toString() ?? '';

        final String email =
            user['email']?.toString() ?? '';

        final String role =
            user['role']?.toString() ?? '';

        final String? verificationStatus =
            user['verification_status']?.toString();

        print("=================================");
        print("GOOGLE LOGIN BERHASIL");
        print("USER ID : $userId");
        print("NAME : $name");
        print("EMAIL : $email");
        print("ROLE : $role");
        print(
          "VERIFICATION STATUS : "
          "$verificationStatus",
        );
        print("=================================");

        // ======================================================
        // SIMPAN SESSION
        // ======================================================

        final SharedPreferences prefs =
            await SharedPreferences.getInstance();

        await prefs.setString(
          'token',
          data['token']?.toString() ?? '',
        );

        await prefs.setInt(
          'user_id',
          userId,
        );

        await prefs.setString(
          'user_name',
          name,
        );

        await prefs.setString(
          'user_email',
          email,
        );

        await prefs.setString(
          'user_role',
          role,
        );

        // Simpan status verifikasi
        if (verificationStatus != null &&
            verificationStatus.isNotEmpty) {
          await prefs.setString(
            'verification_status',
            verificationStatus,
          );
        } else {
          await prefs.remove(
            'verification_status',
          );
        }

        if (!mounted) return;

        // ======================================================
        // REDIRECT SESUAI ROLE
        // ======================================================

        await _redirectByRole(
          role: role,
          verificationStatus: verificationStatus,
        );
      } else {
        showMessage(
          data['message']?.toString() ??
              'Login dengan Google gagal',
        );
      }
    } catch (e) {
      print("ERROR GOOGLE LOGIN: $e");

      showMessage(
        "Terjadi kesalahan saat login Google:\n$e",
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // ============================================================
  // LOGIN BIASA
  // ============================================================

  Future<void> login() async {
    final String email =
        emailController.text.trim();

    final String password =
        passwordController.text.trim();

    // ==========================================================
    // VALIDASI
    // ==========================================================

    if (email.isEmpty || password.isEmpty) {
      showMessage(
        "Email dan kata sandi harus diisi",
      );

      return;
    }

    if (mounted) {
      setState(() {
        isLoading = true;
      });
    }

    try {
      // ========================================================
      // REQUEST LOGIN KE BACKEND
      // ========================================================

      final Uri url =
          Uri.parse(ApiService.login);

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      print("=================================");
      print("LOGIN RESPONSE:");
      print(response.body);
      print("=================================");

      final data = jsonDecode(response.body);

      // ========================================================
      // LOGIN BERHASIL
      // ========================================================

      if (response.statusCode == 200 &&
          data['status'] == true) {
        final user = data['user'];

        // ======================================================
        // AMBIL DATA USER
        // ======================================================

        final int userId =
            user['id'];

        final String name =
            user['name']?.toString() ?? '';

        final String emailUser =
            user['email']?.toString() ?? '';

        final String role =
            user['role']?.toString() ?? '';

        // ======================================================
        // AMBIL STATUS VERIFIKASI
        // ======================================================

        final String? verificationStatus =
            user['verification_status']?.toString();

        print("=================================");
        print("LOGIN BERHASIL");
        print("USER ID : $userId");
        print("NAMA : $name");
        print("EMAIL : $emailUser");
        print("ROLE : $role");
        print(
          "VERIFICATION STATUS : "
          "$verificationStatus",
        );
        print("=================================");

        // ======================================================
        // SIMPAN SESSION
        // ======================================================

        final SharedPreferences prefs =
            await SharedPreferences.getInstance();

        await prefs.setInt(
          'user_id',
          userId,
        );

        await prefs.setString(
          'user_name',
          name,
        );

        await prefs.setString(
          'user_email',
          emailUser,
        );

        await prefs.setString(
          'user_role',
          role,
        );

        // ======================================================
        // SIMPAN STATUS VERIFIKASI
        // ======================================================

        if (verificationStatus != null &&
            verificationStatus.isNotEmpty) {
          await prefs.setString(
            'verification_status',
            verificationStatus,
          );
        } else {
          await prefs.remove(
            'verification_status',
          );
        }

        // ======================================================
        // TOKEN JIKA BACKEND MENGIRIM
        // ======================================================

        if (data['token'] != null) {
          await prefs.setString(
            'token',
            data['token'].toString(),
          );
        }

        if (!mounted) return;

        // ======================================================
        // REDIRECT
        // ======================================================

        await _redirectByRole(
          role: role,
          verificationStatus: verificationStatus,
        );
      } else {
        showMessage(
          data['message']?.toString() ??
              "Login gagal",
        );
      }
    } catch (e) {
      print("ERROR LOGIN: $e");

      showMessage(
        "Terjadi kesalahan:\n$e",
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // ============================================================
  // REDIRECT BERDASARKAN ROLE DAN VERIFICATION STATUS
  // ============================================================

  Future<void> _redirectByRole({
    required String role,
    String? verificationStatus,
  }) async {
    if (!mounted) return;

    // ==========================================================
    // ORANG TUA
    // ==========================================================

    if (role == 'orang_tua') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const HomePage(),
        ),
      );

      return;
    }

    // ==========================================================
    // AHLI GIZI
    //
    // Mendukung role:
    // - ahli_gizi
    // - nutritionist
    //
    // Sebaiknya nanti database diseragamkan menjadi satu.
    // ==========================================================

    if (role == 'ahli_gizi' ||
        role == 'nutritionist') {

      print(
        "CEK STATUS AHLI GIZI: "
        "$verificationStatus",
      );

      // ========================================================
      // BELUM MENGISI DATA
      // ========================================================

      if (verificationStatus == null ||
          verificationStatus.trim().isEmpty) {

        print(
          "STATUS: BELUM MELENGKAPI DATA AHLI GIZI",
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const DataAhliGiziPage(
              wajibLengkapi: true,
            ),
          ),
        );

        return;
      }

      // ========================================================
      // PENDING
      // ========================================================

      if (verificationStatus == 'pending') {
        print(
          "STATUS: MENUNGGU VERIFIKASI",
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) =>
                const StatusVerifikasiPage(),
          ),
        );

        return;
      }

      // ========================================================
      // REJECTED
      // ========================================================

      if (verificationStatus == 'rejected') {
        print(
          "STATUS: DATA DITOLAK",
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const DataAhliGiziPage(
              wajibLengkapi: true,
            ),
          ),
        );

        return;
      }

      // ========================================================
      // APPROVED
      // ========================================================

      if (verificationStatus == 'approved') {
        print(
          "STATUS: SUDAH DISETUJUI",
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) =>
                const HomeNutritionistPage(),
          ),
        );

        return;
      }

      // ========================================================
      // STATUS TIDAK DIKENALI
      // ========================================================

      showMessage(
        "Status verifikasi tidak dikenali:\n"
        "$verificationStatus",
      );

      return;
    }

    // ==========================================================
    // ADMIN
    // ==========================================================

    if (role == 'admin') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
              const AdminDashboardPage(),
        ),
      );

      return;
    }

    // ==========================================================
    // ROLE TIDAK DIKENALI
    // ==========================================================

    showMessage(
      "Role tidak dikenali: $role",
    );
  }

  // ============================================================
  // SHOW MESSAGE
  // ============================================================

  void showMessage(String message) {
    if (!mounted) return;

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "",
      barrierColor: Colors.black54,
      transitionDuration:
          const Duration(milliseconds: 300),
      pageBuilder: (_, __, ___) {
        return Center(
          child: Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                    BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color:
                        Colors.black.withOpacity(0.15),
                    blurRadius: 20,
                    offset:
                        const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize:
                    MainAxisSize.min,
                children: [
                  // ==================================================
                  // ICON
                  // ==================================================

                  Container(
                    width: 80,
                    height: 80,
                    decoration:
                        const BoxDecoration(
                      color:
                          Color(0xFFE8F3FF),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.info_outline_rounded,
                      size: 45,
                      color:
                          Color(0xFF5383B2),
                    ),
                  ),

                  const SizedBox(
                    height: 20,
                  ),

                  // ==================================================
                  // TITLE
                  // ==================================================

                  const Text(
                    "Informasi",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight:
                          FontWeight.bold,
                      color:
                          Color(0xFF2C435A),
                    ),
                  ),

                  const SizedBox(
                    height: 12,
                  ),

                  // ==================================================
                  // MESSAGE
                  // ==================================================

                  Text(
                    message,
                    textAlign:
                        TextAlign.center,
                    style:
                        const TextStyle(
                      fontSize: 15,
                      color:
                          Colors.black54,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(
                    height: 25,
                  ),

                  // ==================================================
                  // BUTTON
                  // ==================================================

                  SizedBox(
                    width:
                        double.infinity,
                    height: 50,
                    child:
                        ElevatedButton(
                      style:
                          ElevatedButton
                              .styleFrom(
                        backgroundColor:
                            const Color(
                          0xFF6C9DCB,
                        ),
                        shape:
                            RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius
                                  .circular(
                            15,
                          ),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(
                          context,
                        );
                      },
                      child:
                          const Text(
                        "OK",
                        style:
                            TextStyle(
                          color:
                              Colors.white,
                          fontWeight:
                              FontWeight.bold,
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
      transitionBuilder:
          (_, animation, __, child) {
        return ScaleTransition(
          scale: CurvedAnimation(
            parent: animation,
            curve:
                Curves.easeOutBack,
          ),
          child: FadeTransition(
            opacity: animation,
            child: child,
          ),
        );
      },
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration:
            const BoxDecoration(
          gradient:
              LinearGradient(
            begin:
                Alignment.topCenter,
            end:
                Alignment.bottomCenter,
            colors: [
              Color(0xFF8EBAE3),
              Color(0xFFFFE3D1),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child:
                SingleChildScrollView(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 24,
              ),
              child: Container(
                width: 400,
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 36,
                ),
                decoration:
                    BoxDecoration(
                  color: Colors.white
                      .withOpacity(0.95),
                  borderRadius:
                      BorderRadius.circular(
                    30,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black
                          .withOpacity(
                        0.08,
                      ),
                      blurRadius: 20,
                      offset:
                          const Offset(
                        0,
                        10,
                      ),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize:
                      MainAxisSize.min,
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .stretch,
                  children: [

                    // ==================================================
                    // ICON
                    // ==================================================

                    Center(
                      child:
                          Container(
                        padding:
                            const EdgeInsets
                                .all(
                          16,
                        ),
                        decoration:
                            const BoxDecoration(
                          color:
                              Color(
                            0xFFFFEAD9,
                          ),
                          shape:
                              BoxShape
                                  .circle,
                        ),
                        child:
                            const Icon(
                          Icons
                              .child_care_rounded,
                          size: 40,
                          color:
                              Color(
                            0xFFE89A6E,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 20,
                    ),

                    // ==================================================
                    // TITLE
                    // ==================================================

                    const Text(
                      "Masuk ke Akun",
                      textAlign:
                          TextAlign.center,
                      style:
                          TextStyle(
                        fontSize: 26,
                        fontWeight:
                            FontWeight.bold,
                        color:
                            Color(
                          0xFF2C435A,
                        ),
                        letterSpacing:
                            0.5,
                      ),
                    ),

                    const SizedBox(
                      height: 8,
                    ),

                    // ==================================================
                    // SUBTITLE
                    // ==================================================

                    const Text(
                      "Yuk, masuk untuk mendapatkan "
                      "rekomendasi menu MPASI personal "
                      "terbaik untuk si kecil.",
                      textAlign:
                          TextAlign.center,
                      style:
                          TextStyle(
                        fontSize: 14,
                        color:
                            Colors.black54,
                        height: 1.4,
                      ),
                    ),

                    const SizedBox(
                      height: 32,
                    ),

                    // ==================================================
                    // EMAIL
                    // ==================================================

                    _buildInputField(
                      controller:
                          emailController,
                      hintText:
                          "Alamat Email",
                      icon:
                          Icons.email_outlined,
                      keyboardType:
                          TextInputType
                              .emailAddress,
                    ),

                    const SizedBox(
                      height: 18,
                    ),

                    // ==================================================
                    // PASSWORD
                    // ==================================================

                    _buildInputField(
                      controller:
                          passwordController,
                      hintText:
                          "Kata Sandi",
                      icon:
                          Icons.lock_outline_rounded,
                      isPassword:
                          true,
                      obscureText:
                          _isPasswordHidden,
                      onToggleVisibility:
                          () {
                        setState(() {
                          _isPasswordHidden =
                              !_isPasswordHidden;
                        });
                      },
                    ),

                    const SizedBox(
                      height: 8,
                    ),

                    // ==================================================
                    // FORGOT PASSWORD
                    // ==================================================

                    Align(
                      alignment:
                          Alignment
                              .centerRight,
                      child:
                          TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const ForgotPasswordPage(),
                            ),
                          );
                        },
                        child:
                            const Text(
                          "Lupa Kata Sandi?",
                          style:
                              TextStyle(
                            color:
                                Color(
                              0xFF5383B2,
                            ),
                            fontWeight:
                                FontWeight
                                    .w600,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 20,
                    ),

                    // ==================================================
                    // LOGIN BUTTON
                    // ==================================================

                    Container(
                      height: 55,
                      decoration:
                          BoxDecoration(
                        borderRadius:
                            BorderRadius
                                .circular(
                          16,
                        ),
                        gradient:
                            const LinearGradient(
                          colors: [
                            Color(
                              0xFF6C9DCB,
                            ),
                            Color(
                              0xFF5383B2,
                            ),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color:
                                const Color(
                              0xFF6C9DCB,
                            ).withOpacity(
                              0.4,
                            ),
                            blurRadius: 12,
                            offset:
                                const Offset(
                              0,
                              6,
                            ),
                          ),
                        ],
                      ),
                      child:
                          ElevatedButton(
                        style:
                            ElevatedButton
                                .styleFrom(
                          backgroundColor:
                              Colors
                                  .transparent,
                          shadowColor:
                              Colors
                                  .transparent,
                          shape:
                              RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius
                                    .circular(
                              16,
                            ),
                          ),
                        ),
                        onPressed:
                            isLoading
                                ? null
                                : login,
                        child:
                            isLoading
                                ? const SizedBox(
                                    width:
                                        24,
                                    height:
                                        24,
                                    child:
                                        CircularProgressIndicator(
                                      color:
                                          Colors.white,
                                      strokeWidth:
                                          2.5,
                                    ),
                                  )
                                : const Text(
                                    "Masuk",
                                    style:
                                        TextStyle(
                                      color:
                                          Colors.white,
                                      fontSize:
                                          16,
                                      fontWeight:
                                          FontWeight
                                              .bold,
                                      letterSpacing:
                                          1,
                                    ),
                                  ),
                      ),
                    ),

                    const SizedBox(
                      height: 28,
                    ),

                    // ==================================================
                    // GOOGLE LOGIN
                    // ==================================================

                    SizedBox(
                      width:
                          double.infinity,
                      height: 55,
                      child:
                          OutlinedButton.icon(
                        onPressed:
                            isLoading
                                ? null
                                : googleLogin,
                        icon:
                            const Icon(
                          Icons.login,
                          color:
                              Colors.red,
                          size: 24,
                        ),
                        label:
                            const Text(
                          "Masuk dengan Google",
                          style:
                              TextStyle(
                            fontSize: 16,
                            fontWeight:
                                FontWeight
                                    .bold,
                            color:
                                Colors
                                    .black87,
                          ),
                        ),
                        style:
                            OutlinedButton
                                .styleFrom(
                          backgroundColor:
                              Colors.white,
                          side:
                              const BorderSide(
                            color:
                                Color(
                              0xFFE0E0E0,
                            ),
                          ),
                          shape:
                              RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius
                                    .circular(
                              16,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 25,
                    ),

                    // ==================================================
                    // REGISTER
                    // ==================================================

                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment
                              .center,
                      children: [
                        const Text(
                          "Belum punya akun? ",
                          style:
                              TextStyle(
                            color:
                                Colors.black54,
                            fontSize: 14,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) =>
                                        const RegisterPage(),
                              ),
                            );
                          },
                          child:
                              const Text(
                            "Daftar Sekarang",
                            style:
                                TextStyle(
                              color:
                                  Color(
                                0xFF5383B2,
                              ),
                              fontWeight:
                                  FontWeight
                                      .bold,
                              fontSize:
                                  14,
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

  // ============================================================
  // INPUT FIELD
  // ============================================================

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
      decoration:
          BoxDecoration(
        color:
            const Color(
          0xFFF4F7FA,
        ),
        borderRadius:
            BorderRadius.circular(
          16,
        ),
      ),
      child:
          TextField(
        controller:
            controller,
        obscureText:
            obscureText,
        keyboardType:
            keyboardType,
        style:
            const TextStyle(
          color:
              Color(
            0xFF2C435A,
          ),
        ),
        decoration:
            InputDecoration(
          prefixIcon:
              Icon(
            icon,
            color:
                const Color(
              0xFF8DA3BB,
            ),
          ),
          hintText:
              hintText,
          hintStyle:
              const TextStyle(
            color:
                Colors.black38,
            fontSize:
                14,
          ),
          suffixIcon:
              isPassword
                  ? IconButton(
                      icon:
                          Icon(
                        obscureText
                            ? Icons
                                .visibility_off_outlined
                            : Icons
                                .visibility_outlined,
                        color:
                            const Color(
                          0xFF8DA3BB,
                        ),
                      ),
                      onPressed:
                          onToggleVisibility,
                    )
                  : null,
          border:
              InputBorder
                  .none,
          contentPadding:
              const EdgeInsets
                  .symmetric(
            horizontal:
                16,
            vertical:
                16,
          ),
        ),
      ),
    );
  }
}