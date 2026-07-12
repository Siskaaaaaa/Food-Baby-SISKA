import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:rekomendasimpasi/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'baby_form.dart';
import 'baby_profile_filled.dart';

class BabyProfilePage extends StatefulWidget {
  const BabyProfilePage({super.key});

  @override
  State<BabyProfilePage> createState() => _BabyProfilePageState();
}

class _BabyProfilePageState extends State<BabyProfilePage> {
  List<dynamic> dataBayi = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchBabyData();
  }

  // ================= FETCH DATA =================
  Future<void> _fetchBabyData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final int? userId = prefs.getInt('user_id');

      if (userId == null) {
        throw Exception("User belum login");
      }

      final response = await http.get(
        Uri.parse("${ApiService.dataBayi}?user_id=$userId"),
      );
      
      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);

        if (result['status'] == true && result['data'] != null) {
          final data = result['data'];

          setState(() {
            dataBayi = data is List ? data : [data];
            isLoading = false;
          });
        } else {
          setState(() {
            dataBayi = [];
            isLoading = false;
          });
        }
      } else {
        throw Exception("Server error");
      }
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  void showMessage(String message) {
  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: "",
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (_, __, ___) {
      return Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 30),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircleAvatar(
                  radius: 35,
                  backgroundColor: Color(0xFFE8F5E9),
                  child: Icon(
                    Icons.check_circle,
                    color: Colors.green,
                    size: 45,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  "Berhasil",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  message,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("OK"),
                  ),
                )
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

// ================= DELETE =================
Future<void> _deleteBayi(int id) async {
  try {
    print("ID = $id");
    print("URL = ${ApiService.deleteBayi(id)}");

    final response = await http.delete(
      Uri.parse(ApiService.deleteBayi(id)),
    );

    print("STATUS = ${response.statusCode}");
    print("BODY = ${response.body}");

    final result = jsonDecode(response.body);

    if (response.statusCode == 200 &&
        result['status'] == true) {

        showMessage("Data bayi berhasil dihapus.");

      await _fetchBabyData();

    } else {
showMessage(
  result['message'] ?? "Gagal menghapus data.",
);
    }
  } catch (e) {
    print(e);

showMessage("Error: $e");
  }
}

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color(0xffAEC6D4),
      appBar: AppBar(
        backgroundColor: const Color(0xffAEC6D4),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Data Bayi",
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                constraints: BoxConstraints(
                  minHeight: screenHeight -
                      kToolbarHeight -
                      MediaQuery.of(context).padding.top,
                ),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(25)),
                ),
                child: Column(
                  children: [
                    // FOTO
                    Container(
                      width: 120,
                      height: 120,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xffF2F5FA),
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          "assets/images/Bayi.jpg",
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // BUTTON TAMBAH
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xff6C8BAF),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const BabyFormPage(),
                            ),
                          );

                          if (result == true) {
                            _fetchBabyData();
                          }
                        },
                        child: const Text(
                          "Tambah Data Bayi",
                          style: TextStyle(
                              fontSize: 16, color: Colors.white),
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    // LIST
                    dataBayi.isEmpty
                        ? const Text(
                            "Belum ada data bayi",
                            style: TextStyle(color: Colors.grey),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            physics:
                                const NeverScrollableScrollPhysics(),
                            itemCount: dataBayi.length,
                            itemBuilder: (context, index) {
                              final bayi = dataBayi[index];

                              return Container(
                                margin:
                                    const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: const Color(0xffF2F5FA),
                                  borderRadius:
                                      BorderRadius.circular(12),
                                ),
                                child: ListTile(
                                  leading: CircleAvatar(
  radius: 30,
  child: ClipOval(
    child: bayi['photo_url'] != null &&
            bayi['photo_url'].toString().isNotEmpty
        ? Image.network(
            "${ApiService.getPhotoBayi(bayi['photo_url'])}?t=${DateTime.now().millisecondsSinceEpoch}",
            width: 60,
            height: 60,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                Image.asset("assets/images/Bayi.jpg"),
          )
        : Image.asset("assets/images/Bayi.jpg"),
  ),
),
                                  title: Text(
                                    bayi['nama'] ?? '-',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                  subtitle: Text(
                                    "Usia: ${bayi['usia_bulan'] ?? '-'} bulan",
                                  ),

                                  // DELETE + DETAIL
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.delete,
                                            color: Colors.red),
                                        onPressed: () {
                                          showDialog(
                                            context: context,
                                            builder: (_) => AlertDialog(
                                              title:
                                                  const Text("Hapus Data"),
                                              content: const Text(
                                                  "Yakin ingin menghapus data bayi ini?"),
                                              actions: [
                                                TextButton(
                                                  onPressed: () =>
                                                      Navigator.pop(context),
                                                  child:
                                                      const Text("Batal"),
                                                ),
                                                TextButton(
                                                  onPressed: () {
                                                    Navigator.pop(context);
                                                    _deleteBayi(
                                                        bayi['id']);
                                                  },
                                                  child: const Text(
                                                    "Hapus",
                                                    style: TextStyle(
                                                        color: Colors.red),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                      const Icon(
                                        Icons.arrow_forward_ios,
                                        size: 16,
                                      ),
                                    ],
                                  ),

                                  // DETAIL
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                        BabyProfileFilledPage(
                                          id: bayi['id'],
                                          nama: bayi['nama'] ?? '',
                                          jenisKelamin: bayi['jenis_kelamin'] ?? '',
                                          usia: bayi['usia_bulan']?.toString() ?? '',
                                          berat: bayi['berat_kg']?.toString() ?? '',
                                          tinggi: bayi['tinggi_cm']?.toString() ?? '',
                                          alergi: bayi['alergi'] ?? '',
                                          preferensi: bayi['preferensi'] ?? '',
                                          statusGizi: bayi['status_gizi'] ?? '',
                                          zScore: bayi['z_score'] ?? '',
                                          foto: bayi['photo_url'] ?? '',
                                        ),
                                      ),
                                    ).then((_) =>
                                        _fetchBabyData()); // 🔥 refresh
                                  },
                                ),
                              );
                            },
                          ),
                  ],
                ),
              ),
            ),
    );
  }
}