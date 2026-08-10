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
  int? userId;
  bool isLoading = true; // ✨ State untuk loading indicator

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  // ================= LOAD DATA =================
  Future<void> loadRiwayat() async {
    if (userId == null) {
      setState(() => isLoading = false);
      return;
    }

    try {
      final data = await ApiService.getRiwayatMpasi(userId!);
      if (!mounted) return;

      setState(() {
        riwayat = List<Map<String, dynamic>>.from(data);
        filtered = riwayat;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
    }
  }

  Future<void> loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    userId = prefs.getInt("user_id");

    if (userId != null) {
      await loadRiwayat();
    } else {
      setState(() => isLoading = false);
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

  // ================= SUCCESS DIALOG =================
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
          child: FadeTransition(opacity: animation, child: child),
        );
      },
    );
  }

  // ================= DELETE ITEM =================
  void confirmDeleteItem(int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Hapus Menu"),
        content: const Text("Apakah Anda yakin ingin menghapus menu MPASI ini dari riwayat?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              Navigator.pop(context);
              await ApiService.deleteRiwayatMpasi(id);
              await loadRiwayat();
              if (!mounted) return;
              showSuccessDialog("Menu MPASI berhasil dihapus.");
            },
            child: const Text("Hapus"),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Hapus Semua"),
        content: const Text("Yakin ingin menghapus seluruh riwayat MPASI Anda?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              Navigator.pop(context);
              if (userId == null) return;
              await ApiService.clearRiwayatMpasi(userId!);
              await loadRiwayat();
              if (!mounted) return;
              showSuccessDialog("Semua riwayat MPASI berhasil dibersihkan.");
            },
            child: const Text("Ya, Bersihkan"),
          ),
        ],
      ),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF6C9DCB), // Warna utama lebih elegan
      body: SafeArea(
        child: Column(
          children: [
            // ================= HEADER =================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => const HomePage()),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    "Riwayat MPASI",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  if (riwayat.isNotEmpty)
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.delete_sweep_rounded, color: Colors.white),
                        onPressed: confirmClearAll,
                        tooltip: "Hapus Semua",
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // ================= BODY CONTAINER =================
            Expanded(
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                decoration: const BoxDecoration(
                  color: Color(0xFFF7F9FC),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Column(
                  children: [
                    // ================= SEARCH BAR =================
                    Container(
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.08),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          )
                        ],
                      ),
                      child: TextField(
                        onChanged: search,
                        decoration: InputDecoration(
                          hintText: "Cari menu MPASI kesukaan...",
                          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                          prefixIcon: Icon(Icons.search, color: Color(0xFF6C9DCB)),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(color: Color(0xFF6C9DCB), width: 1.5),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ================= LIST VIEW =================
                    Expanded(
                      child: isLoading
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFF6C9DCB),
                              ),
                            )
                          : filtered.isEmpty
                              ? Center(
                                  child: Column(
                                         mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.receipt_long_rounded, size: 70, color: Colors.grey.shade300),
                                      const SizedBox(height: 12),
                                      Text(
                                        "Belum ada riwayat MPASI",
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        "Yuk, buat atau simpan menu MPASI si kecil sekarang!",
                                        style: TextStyle(fontSize: 13, color: Colors.grey.shade400),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                )
                              : ListView.builder(
                                  physics: const BouncingScrollPhysics(),
                                  itemCount: filtered.length,
                                  itemBuilder: (context, index) {
                                    final item = filtered[index];
                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 14),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(18),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.04),
                                            blurRadius: 10,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Material(
                                        color: Colors.transparent,
                                        borderRadius: BorderRadius.circular(18),
                                        child: InkWell(
                                          borderRadius: BorderRadius.circular(18),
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
                                                  porsi: item["porsi"] ?? "",
                                                  url: item['Url'] ?? '',
                                                ),
                                              ),
                                            );
                                          },
                                          child: Padding(
                                            padding: const EdgeInsets.all(12),
                                            child: Row(
                                              children: [
                                                // Gambar Menu
                                                ClipRRect(
                                                  borderRadius: BorderRadius.circular(12),
                                                  child: (item["image"] ?? "").isNotEmpty
                                                      ? Image.asset(
                                                          item["image"],
                                                          width: 65,
                                                          height: 65,
                                                          fit: BoxFit.cover,
                                                          errorBuilder: (context, error, stackTrace) => Container(
                                                            width: 65,
                                                            height: 65,
                                                            color: Colors.grey.shade100,
                                                            child: const Icon(Icons.fastfood, color: Colors.grey),
                                                          ),
                                                        )
                                                      : Container(
                                                          width: 65,
                                                          height: 65,
                                                          decoration: BoxDecoration(
                                                            color: const Color(0xFFEAF7EE),
                                                            borderRadius: BorderRadius.circular(12),
                                                          ),
                                                          child: const Icon(Icons.restaurant_menu, color: Color(0xFF6C9DCB)),
                                                        ),
                                                ),
                                                const SizedBox(width: 14),

                                                // Judul & Usia
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        item["title"] ?? "Tanpa Nama",
                                                        style: const TextStyle(
                                                          fontSize: 16,
                                                          fontWeight: FontWeight.bold,
                                                          color: Color(0xFF2C435A),
                                                        ),
                                                        maxLines: 1,
                                                        overflow: TextOverflow.ellipsis,
                                                      ),
                                                      const SizedBox(height: 6),
                                                      Container(
                                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                        decoration: BoxDecoration(
                                                          color: const Color(0xFFEAF7EE),
                                                          borderRadius: BorderRadius.circular(6),
                                                        ),
                                                        child: Text(
                                                          "Usia: ${item["usia"] ?? "-"}",
                                                          style: const TextStyle(
                                                            fontSize: 12,
                                                            fontWeight: FontWeight.w500,
                                                            color: Colors.green,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),

                                                // Tombol Hapus per Item
                                                IconButton(
                                                  icon: Icon(Icons.delete_outline_rounded, color: Colors.red.shade300),
                                                  onPressed: () => confirmDeleteItem(item["id"]),
                                                ),
                                              ],
                                            ),
                                          ),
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