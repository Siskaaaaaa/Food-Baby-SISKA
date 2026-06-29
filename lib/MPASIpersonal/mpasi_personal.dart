import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:rekomendasimpasi/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'daftar_mpasi_personal.dart';

class MpasiPersonalPage extends StatefulWidget {
  const MpasiPersonalPage({super.key});

  @override
  State<MpasiPersonalPage> createState() => _MpasiPersonalPageState();
}

class _MpasiPersonalPageState extends State<MpasiPersonalPage> {

  List<Map<String, dynamic>> daftarBayi = [];

  @override
  void initState() {
    super.initState();
    getDaftarBayi();
  }

Future<void> getDaftarBayi() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final int? userId = prefs.getInt('user_id');

    if (userId == null) {
      print("User belum login");
      return;
    }

    final response = await http.get(
      Uri.parse("${ApiService.baseUrl}/api/bayi?user_id=$userId"),
    );

    print("RAW: ${response.body}");

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      setState(() {
        daftarBayi = List<Map<String, dynamic>>.from(decoded);
      });
    }
  } catch (e) {
    print("ERROR: $e");
  }
}
  // ================== PILIH JUMLAH HARI ==================
  Future<int?> pilihJumlahHari() async {
    return showDialog<int>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Pilih Jumlah Hari"),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: 7,
              itemBuilder: (context, index) {
                int hari = index + 1;
                return ListTile(
                  title: Text("$hari Hari"),
                  onTap: () {
                    Navigator.pop(context, hari);
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  // ================== INPUT BAHAN ==================
  Future<String?> inputBahan() async {
    TextEditingController bahanController = TextEditingController();

    return showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Isi Bahan Tersedia"),
          content: TextField(
            controller: bahanController,
            decoration: const InputDecoration(
              hintText: "Contoh: ayam, wortel, kentang",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, bahanController.text);
              },
              child: const Text("Lanjut"),
            ),
          ],
        );
      },
    );
  }

  Future<bool?> pilihModeBahan() async {
    return showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Pilih Metode Pencarian"),
          content: const Text(
            "Anda dapat mencari rekomendasi MPASI berdasarkan bahan yang tersedia atau langsung menggunakan data bayi.",
          ),
          actions: [
            TextButton.icon(
              onPressed: () => Navigator.pop(context, false),
              icon: const Icon(Icons.restaurant_menu),
              label: const Text("Tanpa Bahan"),
            ),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context, true),
              icon: const Icon(Icons.shopping_basket),
              label: const Text("Isi Bahan"),
            ),
          ],
        );
      },
    );
  }

  // ================== FUNCTION API ==================
Future<List<Map<String, dynamic>>> getRekomendasiMPASI({
  required String nama,
  required int usia,
  required double berat,
  required double tinggi,
  required String alergi,
  required String preferensi,
  required String bahan,
}) async {
  try {
    final url = Uri.parse(ApiService.rekomendasiMpasi);

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nama': nama,
        'usia': usia,
        'berat': berat,
        'tinggi': tinggi,
        'alergi': alergi,
        'preferensi': preferensi,
        'bahan': bahan,
      }),
    ).timeout(const Duration(seconds: 15));

    print("Response: ${response.body}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      final rawList = data['rekomendasi_menu'];

      if (rawList is List) {
        return List<Map<String, dynamic>>.from(rawList);
      }
    }

    return [];
  } catch (e) {
    print("Error: $e");
    return [];
  }
}

Future<Map<String, dynamic>?> pilihBayi() async {
  if (daftarBayi.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Data bayi belum tersedia"),
      ),
    );
    return null;
  }

  return showDialog<Map<String, dynamic>>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text("Pilih Bayi"),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: daftarBayi.length,
            itemBuilder: (context, index) {
              final bayi = daftarBayi[index];

              return ListTile(
                title: Text(bayi['nama'] ?? '-'),
                subtitle: Text("${bayi['usia_bulan']} bulan"),
                onTap: () => Navigator.pop(context, bayi),
              );
            },
          ),
        ),
      );
    },
  );
}

  // ================== UI ==================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        title: const Text(
          "Rekomendasi MPASI",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              // ===== LOGO =====
              SizedBox(
                height: 150,
                child: Image.asset(
                  "assets/images/logo_rekomendasi.jpg",
                  fit: BoxFit.contain,
                ),
              ),

              const SizedBox(height: 30),

              // ===== CARD =====
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 22,
                  horizontal: 20,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1ECE8),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Text(
                  "Cari Rekomendasi\nMakanan Pendamping\nAsi Personal",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // ===== BUTTON =====
              SizedBox(
                width: 180,
                height: 45,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5E7FA6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),

                  onPressed: () async {

                    // 1. PILIH BAYI
                    final bayi = await pilihBayi();
                    if (bayi == null) return;

                    // 2. PILIH HARI
                    final jumlahHari = await pilihJumlahHari();
                    if (jumlahHari == null) return;

                    // 3. PILIH OPSI BAHAN
                    final isiBahan = await pilihModeBahan();
                    if (isiBahan == null) return;

                    String bahan = "";

                    // Jika user memilih isi bahan
                    if (isiBahan) {
                      final hasilBahan = await inputBahan();

                      if (hasilBahan == null || hasilBahan.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Bahan tidak boleh kosong"),
                          ),
                        );
                        return;
                      }

                      bahan = hasilBahan;
                    }

                    // 4. SHOW LOADING
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (_) => const Center(
                        child: CircularProgressIndicator(),
                      ),
                    );

                    List<Map<String, dynamic>> rekomendasi = [];

                    try {
                      rekomendasi = await getRekomendasiMPASI(
                        nama: bayi['nama'] ?? '',
                        usia: int.tryParse(bayi['usia_bulan'].toString()) ?? 6,
                        berat: double.tryParse(bayi['berat_kg'].toString()) ?? 0,
                        tinggi: double.tryParse(bayi['tinggi_cm'].toString()) ?? 0,
                        alergi: bayi['alergi'] ?? '',
                        preferensi: bayi['preferensi'] ?? '',
                        bahan: bahan, // kosong jika tidak isi bahan
                      );

                      rekomendasi = rekomendasi.take(jumlahHari).toList();

                    } catch (e) {
                      print("Error saat memanggil API: $e");
                    } finally {
                      if (mounted) {
                        Navigator.of(context, rootNavigator: true).pop();
                      }
                    }

                    // 5. HASIL
                    if (rekomendasi.isNotEmpty) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DaftarMPASIPersonal(
                            mpasiList: rekomendasi,
                          ),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Tidak ada rekomendasi tersedia"),
                        ),
                      );
                    }
                  },

                  child: const Text(
                    "Cari Resep",
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}