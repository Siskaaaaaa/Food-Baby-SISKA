import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:rekomendasimpasi/Login&Register/login_page.dart';
import 'package:rekomendasimpasi/ahli_gizi/data_ahli_gizi_page.dart';
import 'package:rekomendasimpasi/ahli_gizi/edit_profile_gizi_page.dart';
import 'package:rekomendasimpasi/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfilePageGizi extends StatefulWidget {
  const ProfilePageGizi({super.key});
  

  @override
  State<ProfilePageGizi> createState() => _ProfilePageGiziState();
}

int totalOrangTua = 0;
int totalBayi = 0;

class _ProfilePageGiziState extends State<ProfilePageGizi> {
  final ImagePicker _picker = ImagePicker();
  File? _image;

  Map<String, dynamic>? user;
  bool isLoading = true;

  // Controller untuk input
  final Color primaryBlue = const Color(0xFF6C9DCB);

  @override
  void initState() {
    super.initState();
    loadUser();
    loadStatistik();
  }

Future<void> loadUser() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('user_id');

    if (userId == null) {
      setState(() => isLoading = false);
      return;
    }

final response = await http.get(
  Uri.parse("${ApiService.profile}?user_id=$userId"),
);

    print("RAW RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (!mounted) return;

      setState(() {
        user = data is List ? data[0] : data;
        isLoading = false;
      });

      print("PHOTO FINAL: ${user?['photo_url']}");
    } else {
      setState(() => isLoading = false);
    }
  } catch (e) {
    print("ERROR: $e");
    setState(() => isLoading = false);
  }
}
  Future<void> loadStatistik() async {
    try {
      final response = await http.get(
        Uri.parse(ApiService.statistik),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (mounted) {
          setState(() {
            totalOrangTua = data['total_orangtua'] ?? 0;
            totalBayi = data['total_bayi'] ?? 0;
          });
        }
      }
    } catch (e) {
      print("Error statistik: $e");
    }
  }

  Future<void> _deleteAccount() async {
  final prefs = await SharedPreferences.getInstance();
  final userId = prefs.getInt('user_id');

  if (userId == null) return;

  final confirm = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text("Hapus Akun"),
      content: const Text(
        "Apakah Anda yakin ingin menghapus akun secara permanen?\n\nData tidak dapat dikembalikan lagi.",
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text("Batal"),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          onPressed: () => Navigator.pop(context, true),
          child: const Text("Hapus"),
        ),
      ],
    ),
  );

  if (confirm != true) return;

  try {
final response = await http.delete(
  Uri.parse(ApiService.deleteAccount(userId)),
);

    final data = jsonDecode(response.body);

if (response.statusCode == 200 && data["success"] == true) {
  await prefs.clear();

  if (!mounted) return;

  await showDialog(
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
            Navigator.pop(context);
          },
          child: const Text("OK"),
        ),
      ],
    ),
  );

  if (!mounted) return;

  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(
      builder: (_) => const LoginPage(),
    ),
    (_) => false,
  );
} else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(data["message"] ?? "Gagal menghapus akun"),
        ),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Error: $e"),
      ),
    );
  }
}

  Future<void> _pickImage() async {
    
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      File selectedFile = File(pickedFile.path);
      setState(() => _image = selectedFile); // Tampilkan di UI
      
      // TAMBAHKAN PEMANGGILAN FUNGSI UPLOAD DI SINI
      await _uploadImageToServer(selectedFile); 
    }
  }
// TAMBAHKAN KODE INI DI DALAM KELAS _ProfilePageGiziState
Future<void> _uploadImageToServer(File imageFile) async {
  final prefs = await SharedPreferences.getInstance();
  final userId = prefs.getInt('user_id');

  try {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse("${ApiService.uploadPhoto}?user_id=$userId"),
    );

    request.files.add(
      await http.MultipartFile.fromPath('photo', imageFile.path),
    );

    var response = await request.send();

    if (response.statusCode == 200) {
      final responseBody = await response.stream.bytesToString();
      final data = jsonDecode(responseBody);

      print(data);

      if (data["photo_url"] != null) {
        await prefs.setString(
          "photo_url",
          data["photo_url"].toString(),
        );
      }

      await loadUser();

      print("PHOTO URL SAVED: ${prefs.getString("photo_url")}");
    } else {
      print("Gagal upload: ${response.statusCode}");
    }
  } catch (e) {
    print("Error upload: $e");
  }
}

Future<void> logout() async {
  final bool? isConfirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      title: const Row(
        children: [
          Icon(
            Icons.logout,
            color: Colors.red,
          ),
          SizedBox(width: 8),
          Text("Konfirmasi Logout"),
        ],
      ),
      content: const Text(
        "Apakah Anda yakin ingin keluar dari akun?",
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context, false);
          },
          child: const Text("Batal"),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            Navigator.pop(context, true);
          },
          child: const Text("Keluar"),
        ),
      ],
    ),
  );

  if (isConfirmed != true) return;

  final prefs = await SharedPreferences.getInstance();
  await prefs.clear();

  if (!mounted) return;

  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(
      builder: (_) => const LoginPage(),
    ),
    (route) => false,
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text("Profil Ahli Gizi", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator(color: primaryBlue))
          : SingleChildScrollView(
              child: Column(
                children: [
Container(
  height: 140,
  decoration: BoxDecoration(
    color: primaryBlue,
    borderRadius: const BorderRadius.vertical(
      bottom: Radius.circular(30),
    ),
  ),
  child: Center(
    child: GestureDetector(
      onTap: _pickImage,
      child: CircleAvatar(
        radius: 50,
        backgroundColor: Colors.white,
        backgroundImage: (user != null &&
                user!['photo_url'] != null &&
                user!['photo_url'].toString().isNotEmpty)
            ? NetworkImage(
                "${ApiService.baseUrl}/uploads/${user!['photo_url']}?v=${DateTime.now().millisecondsSinceEpoch}",
              )
            : null,
        child: (user == null ||
                user!['photo_url'] == null ||
                user!['photo_url'].toString().isEmpty)
            ? Icon(
                Icons.person,
                color: primaryBlue,
                size: 45,
              )
            : null,
      ),
    ),
  ),
),
                  const SizedBox(height: 10),
                  // NAMA & ROLE
                  Column(
                    children: [
                      Text(
                        user?['name'] ?? 'Nama User',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Ahli Gizi",
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),

OutlinedButton.icon(
  icon: const Icon(Icons.edit),
  label: const Text("Edit Profil"),
  onPressed: () async {
    if (user == null) return;

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfileGiziPage(
          userData: user,
        ),
      ),
    );

    if (result == true) {
      loadUser();
    }
  },
),
                    ],
                  ),
                  const SizedBox(height: 15),

Padding(
  padding: const EdgeInsets.symmetric(horizontal: 20),
  child: Align(
    alignment: Alignment.centerLeft,
    child: Text(
      "Statistik",
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    ),
  ),
),

const SizedBox(height: 12),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        // ================= ORANG TUA =================
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(16),
  border: Border.all(
    color: Colors.grey.shade300,
  ),
  boxShadow: [
    BoxShadow(
      color: Colors.black12,
      blurRadius: 5,
      offset: const Offset(0, 2),
    ),
  ],
),
                            child: Column(
  children: [
    Icon(
      Icons.family_restroom,
      color: primaryBlue,
      size: 28,
    ),
    const SizedBox(height: 5),
    Text(
      "Orang Tua",
      style: TextStyle(
        color: primaryBlue,
        fontWeight: FontWeight.bold,
        fontSize: 14,
      ),
    ),
    const SizedBox(height: 5),
    Text(
      "$totalOrangTua Akun",
      style: const TextStyle(
        color: Colors.grey,
        fontSize: 12,
      ),
    ),
  ],
),
                          ),
                        ),

                        const SizedBox(width: 12),

                        

                        // ================= ANAK =================
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.grey.shade300,
                              ),
                              boxShadow: [
                                const BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 5,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                const Icon(
                                  Icons.child_care,
                                  color: Colors.green,
                                  size: 28,
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  "Anak",
                                  style: TextStyle(
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  "$totalBayi Anak",
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // KARTU DATA
const SizedBox(height: 15),

Padding(
  padding: const EdgeInsets.symmetric(horizontal: 20),
  child: Align(
    alignment: Alignment.centerLeft,
    child: Text(
      "Informasi",
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    ),
  ),
),

const SizedBox(height: 10),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: ExpansionTile(
                  leading: Icon(
                    Icons.person_outline,
                    color: primaryBlue,
                  ),
                  title: const Text(
                    "Informasi Detail",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: const Text(
                    "Klik untuk melihat data",
                  ),
                  childrenPadding: const EdgeInsets.only(
                    left: 10,
                    right: 10,
                    bottom: 10,
                  ),
                  children: [
                    _buildInfoTile(
                      Icons.email_rounded,
                      "Email",
                      user?['email']?.toString(),
                    ),
                    _buildInfoTile(
                      Icons.local_hospital_rounded,
                      "Tempat Praktik",
                      user?['tempat_kerja']?.toString(),
                    ),
                    _buildInfoTile(
                      Icons.phone,
                      "Nomor HP",
                      user?['no_hp']?.toString(),
                    ),
                    _buildInfoTile(
                      Icons.location_on,
                      "Alamat",
                      user?['alamat']?.toString(),
                    ),
                    _buildInfoTile(
                      Icons.home,
                      "Desa",
                      user?['desa']?.toString(),
                    ),
                    _buildInfoTile(
                      Icons.location_city,
                      "Kecamatan",
                      user?['kecamatan']?.toString(),
                    ),
                    _buildInfoTile(
                      Icons.map,
                      "Kota/Kabupaten",
                      user?['kota']?.toString(),
                    ),
                    _buildInfoTile(
                      Icons.calendar_month,
                      "Bergabung",
                      user?['created_at']?.toString(),
                    ),
                    _buildInfoTile(
                      Icons.badge_rounded,
                      "Nomor STR",
                      user?['str_number']?.toString(), // Sesuaikan key database backend Anda (misal: 'str_number' atau 'str')
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 15),

Padding(
  padding: const EdgeInsets.symmetric(horizontal: 20),
  child: Align(
    alignment: Alignment.centerLeft,
    child: Text(
      "Pengaturan",
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    ),
  ),
),

const SizedBox(height: 10),

Card(
  margin: const EdgeInsets.symmetric(horizontal: 20),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(15),
  ),
  child: Column(
    children: [
      ListTile(
        leading: const Icon(Icons.badge_outlined, color: Colors.green),
        title: const Text("Data Profesi"),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const DataAhliGiziPage(),
            ),
          );
        },
      ),
      const Divider(height: 1),
      ListTile(
        leading: const Icon(Icons.logout, color: Colors.red),
        title: const Text("Logout"),
        trailing: const Icon(Icons.chevron_right),
        onTap: logout,
      ),
      const Divider(height: 1),
      ListTile(
        leading: const Icon(Icons.delete_forever, color: Colors.red),
        title: const Text("Hapus Akun"),
        trailing: const Icon(Icons.chevron_right),
        onTap: _deleteAccount,
      ),
    ],
  ),
),

const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }

Widget _buildInfoTile(
  IconData icon,
  String title,
  String? value,
) {
  return ListTile(
    leading: Icon(
      icon,
      color: primaryBlue,
    ),
    title: Text(
      title,
      style: const TextStyle(
        fontSize: 12,
        color: Colors.grey,
      ),
    ),
    subtitle: Text(
      value?.toString().isNotEmpty == true
          ? value.toString()
          : "-",
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
  }