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

void showMessage(
  String title,
  String message, {
  IconData icon = Icons.info_outline_rounded,
  Color iconColor = const Color(0xFF5E7FA6),
}) {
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
            margin: const EdgeInsets.symmetric(horizontal: 25),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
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
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 45,
                    color: iconColor,
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  title,
                  style: const TextStyle(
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

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5E7FA6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      "OK",
                      style: TextStyle(color: Colors.white),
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
  // ================== PILIH JUMLAH HARI ==================
Future<int?> pilihJumlahHari() async {
  return showDialog<int>(
    context: context,
    builder: (context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 20),
                color: const Color(0xFF5E7FA6),
                child: const Column(
                  children: [
                    Icon(
                      Icons.calendar_month,
                      color: Colors.white,
                      size: 40,
                    ),
                    SizedBox(height: 8),
                    Text(
                      "Pilih Jumlah Hari",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(
                height: 320,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: 7,
                  itemBuilder: (context, index) {
                    final hari = index + 1;

                    return ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFF5E7FA6),
                        child: Icon(
                          Icons.restaurant_menu,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      title: Text("$hari Hari"),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 18),
                      onTap: () {
                        Navigator.pop(context, hari);
                      },
                    );
                  },
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Batal"),
                  ),
                ),
              ),
            ],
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
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              // HEADER
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 22),
                color: const Color(0xFF6C9DCB),
                child: const Column(
                  children: [
                    Icon(
                      Icons.restaurant_menu_rounded,
                      color: Colors.white,
                      size: 42,
                    ),
                    SizedBox(height: 10),
                    Text(
                      "Metode Pencarian",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [

                    const Text(
                      "Pilih metode pencarian rekomendasi MPASI yang ingin digunakan.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.black54,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 25),

                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.restaurant),
                        label: const Text("Tanpa Bahan"),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.grey[700],
                          side: const BorderSide(color: Colors.grey),
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () =>
                            Navigator.pop(context, false),
                      ),
                    ),

                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.shopping_basket),
                        label: const Text("Isi Bahan"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6C9DCB),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () =>
                            Navigator.pop(context, true),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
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
showMessage(
  "Informasi",
  "Data bayi belum tersedia.",
  icon: Icons.child_care,
  iconColor: Colors.orange,
);
    return null;
  }

return showDialog<Map<String, dynamic>>(
  context: context,
  builder: (context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(25),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            // HEADER
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 20),
              color: const Color(0xFF5E7FA6),
              child: const Column(
                children: [
                  Icon(
                    Icons.child_care,
                    color: Colors.white,
                    size: 42,
                  ),
                  SizedBox(height: 8),
                  Text(
                    "Pilih Bayi",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(
              height: 300,
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: daftarBayi.length,
                separatorBuilder: (_, __) =>
                    const Divider(height: 1),
                itemBuilder: (context, index) {
                  final bayi = daftarBayi[index];

                  return ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFF5E7FA6),
                      child: Icon(
                        Icons.child_friendly,
                        color: Colors.white,
                      ),
                    ),
                    title: Text(
                      bayi['nama'] ?? '-',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      "${bayi['usia_bulan']} bulan",
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios,
                      size: 18,
                      color: Colors.grey,
                    ),
                    onTap: () {
                      Navigator.pop(context, bayi);
                    },
                  );
                },
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.close),
                  label: const Text("Batal"),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.grey[700],
                    side: const BorderSide(color: Colors.grey),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
              ),
            ),
          ],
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
showMessage(
  "Peringatan",
  "Bahan tidak boleh kosong.",
  icon: Icons.warning_amber_rounded,
  iconColor: Colors.orange,
);
                        return;
                      }

                      bahan = hasilBahan;
                    }

                    // 4. SHOW LOADING
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (_) => Dialog(
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(25),
  ),
  child: Padding(
    padding: const EdgeInsets.all(25),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: const [

        CircularProgressIndicator(
          color: Color(0xFF5E7FA6),
        ),

        SizedBox(height: 20),

        Text(
          "Sedang mencari rekomendasi MPASI...",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  ),
)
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
                      showMessage(
  "Tidak Ditemukan",
  "Belum ada rekomendasi MPASI yang sesuai dengan data bayi.",
  icon: Icons.search_off_rounded,
  iconColor: Colors.redAccent,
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