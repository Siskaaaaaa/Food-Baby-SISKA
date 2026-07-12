import 'package:flutter/material.dart';
import 'package:rekomendasimpasi/Home/home_page.dart';
import 'package:rekomendasimpasi/MPASIpersonal/detail_mpasi_personal.dart';
import 'package:rekomendasimpasi/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RiwayatMPASI extends StatefulWidget {
  const RiwayatMPASI({super.key});

  @override
  State<RiwayatMPASI> createState() => _RiwayatMPASIState();
}

class _RiwayatMPASIState extends State<RiwayatMPASI> {
  List<Map<String, dynamic>> riwayat = [];
  List<Map<String, dynamic>> filtered = [];

  // 🔥 HARDCODE USER ID (sementara)
  int? userId;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

void showSuccessDialog(String message) {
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
                  width: 85,
                  height: 85,
                  decoration: const BoxDecoration(
                    color: Color(0xFFEAF7EE),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    size: 50,
                    color: Colors.green,
                  ),
                ),

                const SizedBox(height: 18),

                const Text(
                  "Berhasil",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2C435A),
                  ),
                ),

                const SizedBox(height: 10),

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
                      backgroundColor: const Color(0xFF6C9DCB),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      "OK",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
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
// ================= LOAD DATA =================
Future<void> loadRiwayat() async {
  if (userId == null) {
    print("USER ID NULL");
    return;
  }

  final data = await ApiService.getRiwayatMpasi(userId!);

  print("DATA RIWAYAT = $data");

  if (!mounted) return;

  setState(() {
    riwayat = List<Map<String, dynamic>>.from(data);
    filtered = riwayat;
  });
}

Future<void> loadUser() async {
  final prefs = await SharedPreferences.getInstance();

  userId = prefs.getInt("user_id");

  print("USER ID = $userId");

  if (userId != null) {
    await loadRiwayat();
  }
}

  // ================= SEARCH =================
  void search(String query) {
    setState(() {
      filtered = riwayat.where((item) {
        final title = (item["title"] ?? "").toString().toLowerCase();
        return title.contains(query.toLowerCase());
      }).toList();
    });
  }

  // ================= DELETE =================
void confirmDeleteItem(int id) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      title: const Text("Konfirmasi"),
      content: const Text("Hapus menu ini?"),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Tidak"),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          onPressed: () async {
            Navigator.pop(context);

            await ApiService.deleteRiwayatMpasi(id);
            await loadRiwayat();

            if (!mounted) return;

            showSuccessDialog("Menu MPASI berhasil dihapus.");
          },
          child: const Text("Ya"),
        ),
      ],
    ),
  );
}
// ================= CLEAR ALL =================
void confirmClearAll() {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      title: const Text("Konfirmasi"),
      content: const Text("Hapus semua riwayat MPASI?"),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Tidak"),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          onPressed: () async {
            Navigator.pop(context);

            if (userId == null) return;

            await ApiService.clearRiwayatMpasi(userId!);
            await loadRiwayat();

            if (!mounted) return;

            showSuccessDialog("Semua riwayat MPASI berhasil dihapus.");
          },
          child: const Text("Ya"),
        ),
      ],
    ),
  );
}
  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF91B4D0),

      body: SafeArea(
        child: Column(
          children: [

            // ================= HEADER =================
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const HomePage()),
                      );
                    },
                  ),
                  const Text(
                    "Riwayat MPASI",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.delete_forever, color: Colors.red),
                    onPressed: confirmClearAll,
                  ),
                ],
              ),
            ),

            // ================= BODY =================
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(15),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(25),
                    topRight: Radius.circular(25),
                  ),
                ),
                child: Column(
                  children: [

                    TextField(
                      onChanged: search,
                      decoration: InputDecoration(
                        hintText: "Cari MPASI...",
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    Expanded(
                      child: filtered.isEmpty
                          ? const Center(child: Text("Belum ada riwayat MPASI"))
                          : ListView.builder(
                              itemCount: filtered.length,
                              itemBuilder: (context, index) {
                                final item = filtered[index];

                                return Card(
                                  child: ListTile(

                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => DetailMPASIPersonal(
                                            title: item["title"] ?? "",
                                            image: item["image"] ?? "",
                                            bahan: item["bahan"] ?? "",
                                            caraMasak: item["caraMasak"] ?? "",
                                            usia: item["usia"] ?? "",
                                            nutrisi: item["nutrisi"] ?? "",
                                            tekstur: item["tekstur"] ?? "",
                                          ),
                                        ),
                                      );
                                    },

                                    leading: (item["image"] ?? "").isNotEmpty
                                        ? Image.asset(
                                            item["image"],
                                            width: 60,
                                            height: 60,
                                            fit: BoxFit.cover,
                                          )
                                        : const Icon(Icons.fastfood),

                                    title: Text(item["title"] ?? ""),
                                    subtitle: Text("Usia: ${item["usia"] ?? ""}"),

                                    trailing: IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      onPressed: () => confirmDeleteItem(item["id"]),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
      }