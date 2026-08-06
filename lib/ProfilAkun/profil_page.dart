import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:rekomendasimpasi/Artikel/Artikel_page.dart';
import 'package:rekomendasimpasi/MPASIpersonal/rekap_bahan_mpasi.dart';
import 'package:rekomendasimpasi/ProfilAkun/data_orang_tua_page.dart';
import 'package:rekomendasimpasi/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:iconsax/iconsax.dart';
import 'package:rekomendasimpasi/Home/home_page.dart';
import 'package:rekomendasimpasi/ProfilAkun/edit_profil.dart';
import 'package:rekomendasimpasi/Login&Register/login_page.dart';
import 'package:rekomendasimpasi/profil_bayi/baby_profile_page.dart';
import 'package:rekomendasimpasi/MPASIpersonal/riwayat_mpasi.dart';
import 'package:image_picker/image_picker.dart';

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  Map<String, dynamic>? user;
  bool isLoading = true;
  String errorMessage = "";

    bool showMoreInfo = false;
    File? _selectedImage;
    final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  void _showDeleteDialog() {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => AlertDialog(
      title: const Text("Hapus Akun"),
      content: const Text(
        "Apakah Anda yakin ingin menghapus akun?\n\n"
        "Semua data seperti profil, data bayi, riwayat MPASI, "
        "dan data lainnya akan dihapus secara permanen dan tidak dapat dikembalikan.",
      ),
      actions: [
        TextButton(
          child: const Text("Batal"),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
          ),
          onPressed: () async {
            Navigator.pop(context);
            await deleteAccount();
          },
          child: const Text(
            "Hapus",
            style: TextStyle(color: Colors.white),
          ),
        ),
      ],
    ),
  );
}

Future<void> deleteAccount() async {
  final prefs = await SharedPreferences.getInstance();
  final userId = prefs.getInt('user_id');

  if (userId == null) return;

  try {
    final response = await http.delete(
      Uri.parse(ApiService.deleteAccount(userId)),
    );

    if (response.statusCode == 200) {
      await prefs.clear();

      if (!mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          title: const Text("Berhasil"),
          content: const Text(
            "Akun berhasil dihapus secara permanen.",
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LoginPage(),
                  ),
                  (_) => false,
                );
              },
              child: const Text("OK"),
            ),
          ],
        ),
      );
    } else {
      final data = jsonDecode(response.body);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(data["message"] ?? "Gagal menghapus akun"),
        ),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Terjadi kesalahan: $e"),
      ),
    );
  }
}

Future<void> loadUser() async {
  setState(() {
    isLoading = true;
    errorMessage = "";
  });

  try {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('user_id');

    if (userId == null) {
      setState(() {
        isLoading = false;
        errorMessage = "User belum login";
      });
      return;
    }

    final response = await http.get(
      Uri.parse("${ApiService.profileOrangtua}?user_id=$userId"),
    ).timeout(const Duration(seconds: 10));

    print("Status Code : ${response.statusCode}");
    print("Response Body : ${response.body}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      print("===== DATA PROFILE =====");
      print(data);
      print("Photo URL : ${data['photo_url']}");

      setState(() {
        user = data;
        isLoading = false;
      });
    } else {
      setState(() {
        errorMessage = "Gagal memuat profil";
        isLoading = false;
      });
    }
  } on SocketException {
    setState(() {
      errorMessage = "Periksa koneksi internet Anda";
      isLoading = false;
    });
  } on FormatException {
    setState(() {
      errorMessage = "Format data dari server tidak valid";
      isLoading = false;
    });
  } catch (e) {
    print("ERROR LOAD USER : $e");

    setState(() {
      errorMessage = "Terjadi kesalahan: $e";
      isLoading = false;
    });
  }
}

  Future<void> logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (_) => false,
    );
  }

  Future<void> pilihFoto() async {
  final XFile? image = await _picker.pickImage(
    source: ImageSource.gallery,
    imageQuality: 80,
  );

  if (image != null) {
    setState(() {
      _selectedImage = File(image.path);
    });

    await uploadProfile(_selectedImage!);
  }
}

Future<void> uploadProfile(File image) async {
  final prefs = await SharedPreferences.getInstance();
  final userId = prefs.getInt('user_id');

  var request = http.MultipartRequest(
    'POST',
    Uri.parse("${ApiService.baseUrl}/upload_profile"),
  );

  request.fields['user_id'] = userId.toString();

  request.files.add(
    await http.MultipartFile.fromPath(
      'photo',
      image.path,
    ),
  );

  final response = await request.send();

  if (response.statusCode == 200) {
    final body = await response.stream.bytesToString();
    final data = jsonDecode(body);

    setState(() {
      user!['photo_url'] = data['photo_url'];
      _selectedImage = null;
    });

    await loadUser();
  } else {
    print("Upload gagal");
  }
}

  void _navigateTo(BuildContext context, Widget page) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

@override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: const Color(0xffAEC6D4),
        elevation: 0,
        title: const Text("Profil Saya", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_square, color: Colors.white),
            onPressed: () async {
              // Pastikan user tidak null sebelum navigasi
              if (user != null) {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EditProfilPage(
                      currentName: user!['name'] ?? '',
                      currentEmail: user!['email'] ?? '',
                    ),
                  ),
                );

                // Jika user menekan simpan dan berhasil, refresh data
                if (result == true) {
                  loadUser();
                }
              }
            },
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage.isNotEmpty
              ? Center(child: Text(errorMessage))
              : user == null
                  ? const Center(child: Text("User tidak ditemukan"))
                  : _buildProfileContent(),
    );
  }

  Widget _buildProfileContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))],
            ),
            child: Column(
              children: [
GestureDetector(
  onTap: pilihFoto,
  child: Stack(
    clipBehavior: Clip.none,
    children: [
      CircleAvatar(
        radius: 50,
        backgroundImage: _selectedImage != null
            ? FileImage(_selectedImage!)
            : (user!['photo_url'] != null &&
                    user!['photo_url'].toString().isNotEmpty)
                ? NetworkImage(
                    "${ApiService.baseUrl}/uploads/profile/${user!['photo_url']}?t=${DateTime.now().millisecondsSinceEpoch}",
                  )
                : const AssetImage("assets/images/Bayi.jpg")
                    as ImageProvider,
      ),

      Positioned(
        right: -2,
        bottom: -2,
        child: Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: const Color(0xFF6C9DCB),
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            (_selectedImage != null ||
                    (user!['photo_url'] != null &&
                        user!['photo_url'].toString().isNotEmpty))
                ? Icons.edit
                : Icons.camera_alt,
            color: Colors.white,
            size: 18,
          ),
        ),
      ),
    ],
  ),
),
                const SizedBox(height: 16),
                Text(user!['name'] ?? 'Pengguna', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                Text("Bergabung sejak ${user!['created_at'] ?? '-'}", style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Column(
  children: [
    Row(
      children: [
        Expanded(
          child: _actionButton(
            "Resep Disimpan",
            Iconsax.save_2,
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RiwayatMPASI()),
            ),
          ),
        ),
        const SizedBox(width: 12),
Expanded(
  child: _actionButton(
    "Rekap Bahan",
    Iconsax.shop,
    () async {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('user_id');

      if (userId == null) return;

      try {
        final response = await http.get(
          Uri.parse("${ApiService.baseUrl}/get_mpasi_by_user/$userId"),
        );

        if (response.statusCode != 200) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Gagal ambil data MPASI")),
          );
          return;
        }

        final dataRaw = jsonDecode(response.body);

        // 🔥 pastikan format array
        if (dataRaw is! List) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Format data tidak sesuai dari server")),
          );
          return;
        }

        final List<Map<String, dynamic>> data = [];

        for (int i = 0; i < dataRaw.length; i++) {
          final mpasi = dataRaw[i] as Map<String, dynamic>;

          List<String> bahan = (mpasi['bahan'] ?? '')
              .toString()
              .split(',')
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .toList();

          data.add({
            "hari": i + 1,
            "menu": mpasi['menu'] ?? '',
            "bahan": bahan,
          });
        }

        if (!context.mounted) return;

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => RekapBahanMPASI(data: data),
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      }
    },
  ),
),
      ],
    ),

    const SizedBox(height: 12),

    // 🔥 FULL WIDTH BUTTON
    _actionButton(
      "Isi Data Orang Tua",
      Iconsax.user_edit,
      () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const DataOrangTuaPage(),
          ),
        );
      },
      fullWidth: true,
    ),
  ],
),
          const SizedBox(height: 24),
          _sectionTitle("Informasi Akun"),
_box(
  child: Column(
    children: [
      _listTile(Iconsax.sms, "Email", user!['email'] ?? '-'),
      const Divider(),

      _listTile(Iconsax.call, "No HP", user!['no_hp'] ?? '-'),
      const Divider(),

      _listTile(Iconsax.location, "Alamat", user!['alamat'] ?? '-'),

      if (showMoreInfo) ...[
        const Divider(),
        _listTile(Iconsax.building, "Desa", user!['desa'] ?? '-'),
        const Divider(),
        _listTile(Iconsax.grid_33, "RT / RW",
            "${user!['rt'] ?? '-'} / ${user!['rw'] ?? '-'}"),
        const Divider(),
        _listTile(Iconsax.map, "Kecamatan", user!['kecamatan'] ?? '-'),
        const Divider(),
        _listTile(Iconsax.global, "Kota", user!['kota'] ?? '-'),
        const Divider(),
        _listTile(Iconsax.lock, "Password", "••••••••"),
      ],

      const SizedBox(height: 10),

      GestureDetector(
        onTap: () {
          setState(() {
            showMoreInfo = !showMoreInfo;
          });
        },
        child: Text(
          showMoreInfo ? "Sembunyikan" : "Lihat Semua",
          style: const TextStyle(
            color: Color(0xff6C9DCB),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    ],
  ),
),
        const SizedBox(height: 30),

SizedBox(
  width: double.infinity,
  height: 50,
  child: OutlinedButton.icon(
    onPressed: () => logout(context),
    icon: const Icon(Iconsax.logout, color: Colors.redAccent),
    label: const Text(
      "Keluar Akun",
      style: TextStyle(
        color: Colors.redAccent,
        fontWeight: FontWeight.bold,
      ),
    ),
    style: OutlinedButton.styleFrom(
      side: const BorderSide(color: Colors.redAccent),
    ),
  ),
),

const SizedBox(height: 15),

SizedBox(
  width: double.infinity,
  height: 50,
  child: ElevatedButton.icon(
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.red,
      foregroundColor: Colors.white,
    ),
    icon: const Icon(Icons.delete_forever),
    label: const Text(
      "Hapus Akun Permanen",
      style: TextStyle(fontWeight: FontWeight.bold),
    ),
    onPressed: () {
      _showDeleteDialog();
    },
  ),
),
        ],
      ),
    );
  }

  

Widget _actionButton(
  String label,
  IconData icon,
  VoidCallback onTap, {
  bool fullWidth = false,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      width: fullWidth ? double.infinity : null,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFEBF2F7),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: const Color(0xff7AA3C8)),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    ),
  );
}

  Widget _listTile(IconData icon, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              Text(subtitle, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          )
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Align(alignment: Alignment.centerLeft, child: Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))));
  }

  Widget _box({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.grey.shade100, blurRadius: 5)]),
      child: child,
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    return SafeArea(
      child: Container(
        height: 70,
        padding: const EdgeInsets.symmetric(horizontal: 25),
        decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Colors.black12))),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _NavItem(icon: Iconsax.home, label: "Home", onTap: () => _navigateTo(context, const HomePage())),
            _NavItem(icon: Iconsax.personalcard, label: "Data Baby", onTap: () => _navigateTo(context, const BabyProfilePage())),
            _NavItem(icon: Iconsax.document, label: "Artikel", onTap: () => _navigateTo(context, const ArtikelPage())),
            const _NavItem(icon: Iconsax.user, label: "Profil", active: true),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback? onTap;

  const _NavItem({required this.icon, required this.label, this.active = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: active ? const Color(0xFF6C9DCB) : Colors.black45),
          Text(label, style: TextStyle(color: active ? const Color(0xFF6C9DCB) : Colors.black45, fontSize: 12)),
        ],
      ),
    );
  }
}