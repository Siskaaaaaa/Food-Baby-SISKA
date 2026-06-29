import 'package:flutter/material.dart';
import 'dart:convert'; // Untuk mengonversi format JSON data dari Flask
import 'package:http/http.dart' as http; // Paket untuk hit API MySQL Flask
import 'package:rekomendasimpasi/ahli_gizi/grafik_pertumbuhan.dart';
import 'package:rekomendasimpasi/services/api_service.dart'; // Membaca file grafik terpisah
import 'package:shared_preferences/shared_preferences.dart';

class DataBayiPage extends StatefulWidget {
  const DataBayiPage({super.key});

  @override
  State<DataBayiPage> createState() => _DataBayiPageState();
}

Widget _statusCard({
  required IconData icon,
  required String title,
  required int count,
  required Color color,
  VoidCallback? onTap,
}) {
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(16),
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.15),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "$count Anak",
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
class _DataBayiPageState extends State<DataBayiPage> {  // Alamat URL API Flask Backend Anda

  String selectedFilter = "Semua";

  // Fungsi untuk mengambil data JSON dari Backend Flask & MySQL
Future<List<dynamic>> fetchBayiData() async {
  try {
final prefs = await SharedPreferences.getInstance();
final nutritionistId = prefs.getInt('user_id');

final response = await http.get(
  Uri.parse(ApiService.getBayiByNutritionist(nutritionistId!)),
);
    print(response.body);

    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);

      if (decoded is Map && decoded.containsKey('data')) {
        return decoded['data'];
      } else if (decoded is List) {
        return decoded;
      }

      return [];
    } else {
      throw Exception(
        "Server Error ${response.statusCode}\n${response.body}",
      );
    }
  } catch (e) {
    throw Exception("Gagal mengambil data bayi: $e");
  }
}
  // Helper untuk menentukan warna indikator berdasarkan status gizi dari database
  Color _getIndikatorColor(String status) {
    String lowerStatus = status.toLowerCase();
    if (lowerStatus.contains("baik") || lowerStatus.contains("normal")) {
      return Colors.green;
    } else if (lowerStatus.contains("kurang") || lowerStatus.contains("buruk") || lowerStatus.contains("bgm")) {
      return Colors.redAccent;
    } else if (lowerStatus.contains("lebih") || lowerStatus.contains("obesitas")) {
      return Colors.orange;
    } else {
      return Colors.blueGrey;
    }
  }

@override
Widget build(BuildContext context) {
  const Color primaryBlue = Color(0xFF6C9DCB);
  const Color backgroundColor = Color(0xFFF8FAFC);

  return Scaffold(
    backgroundColor: backgroundColor,
    appBar: AppBar(
      elevation: 0,
      backgroundColor: primaryBlue,
      title: const Text(
        "Monitoring Balita",
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      iconTheme: const IconThemeData(
        color: Colors.white,
      ),
    ),
    body: Column(
      children: [
        // ================= HEADER =================
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: primaryBlue,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(28),
              bottomRight: Radius.circular(28),
            ),
          ),
          child: const Text(
            "Pantau status gizi anak secara berkala. Penentuan klasifikasi gizi menggunakan kalkulasi ambang batas Standar Deviasi (Z-Score) Kemkes/WHO.",
            style: TextStyle(
              color: Colors.white,
              height: 1.5,
              fontSize: 13,
            ),
          ),
        ),

        // ================= DATA BAYI =================
        Expanded(
          child: FutureBuilder<List<dynamic>>(
            future: fetchBayiData(),
            builder: (context, snapshot) {
              // Loading
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: primaryBlue,
                  ),
                );
              }

              // Error
              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      "Gagal Sinkronisasi Database:\n${snapshot.error}",
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.redAccent,
                      ),
                    ),
                  ),
                );
              }

              // Data kosong
              if (!snapshot.hasData ||
                  snapshot.data == null ||
                  snapshot.data!.isEmpty) {
                return const Center(
                  child: Text(
                    "Tidak ada data bayi terdaftar di database.",
                  ),
                );
              }

              final listBayi = snapshot.data!;
              List<dynamic> filteredBayi = listBayi;

if (selectedFilter != "Semua") {
  filteredBayi = listBayi.where((bayi) {
    final status =
        (bayi['status_gizi'] ?? '')
            .toString()
            .toLowerCase();

    return status.contains(selectedFilter);
  }).toList();
}
              final giziBuruk = listBayi.where((b) {
                final status =
                    (b['status_gizi'] ?? '')
                        .toString()
                        .toLowerCase();
                return status.contains('buruk');
              }).length;

              final giziKurang = listBayi.where((b) {
                final status =
                    (b['status_gizi'] ?? '')
                        .toString()
                        .toLowerCase();
                return status.contains('kurang');
              }).length;

              final giziBaik = listBayi.where((b) {
                final status =
                    (b['status_gizi'] ?? '')
                        .toString()
                        .toLowerCase();

                return status.contains('baik') ||
                    status.contains('normal');
              }).length;

              final giziLebih = listBayi.where((b) {
                final status =
                    (b['status_gizi'] ?? '')
                        .toString()
                        .toLowerCase();

                return status.contains('lebih') ||
                    status.contains('obesitas');
              }).length;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 2,
                    children: [
                      _statusCard(
                        icon: Icons.sentiment_very_dissatisfied,
                        title: "Gizi Buruk",
                        count: giziBuruk,
                        color: Colors.red,
                        onTap: () {
                          setState(() {
                            selectedFilter = "buruk";
                          });
                        },
                      ),
                      _statusCard(
                        icon: Icons.warning_amber_rounded,
                        title: "Gizi Kurang",
                        count: giziKurang,
                        color: Colors.orange,
                        onTap: () {
                          setState(() {
                            selectedFilter = "kurang";
                          });
                        },
                      ),
                      _statusCard(
                        icon: Icons.favorite,
                        title: "Gizi Baik",
                        count: giziBaik,
                        color: Colors.green,
                        onTap: () {
                          setState(() {
                            selectedFilter = "baik";
                          });
                        },
                      ),
                      _statusCard(
                        icon: Icons.fastfood,
                        title: "Gizi Lebih",
                        count: giziLebih,
                        color: Colors.blue,
                        onTap: () {
                          setState(() {
                            selectedFilter = "lebih";
                          });
                        },
                      ),
                    ],
                  ),
                ),

                // 🔥 LIST HARUS DI LUAR GRID
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: filteredBayi.length, // penting
                    itemBuilder: (context, index) {
                      final bayi = filteredBayi[index];

                      return BayiCard(
                        nama: bayi['nama']?.toString() ?? "Tanpa Nama",
                        usia: bayi['usia_bulan'] != null
                            ? "${bayi['usia_bulan']} Bulan"
                            : "- Bulan",
                        berat: bayi['berat_kg'] != null
                            ? "${bayi['berat_kg']} Kg"
                            : "- Kg",
                        tinggi: bayi['tinggi_cm'] != null
                            ? "${bayi['tinggi_cm']} Cm"
                            : "- Cm",
                        orangTua: bayi['user_id'] != null
                            ? "ID User: ${bayi['user_id']}"
                            : "-",
                        statusGizi: bayi['status_gizi']?.toString() ?? "Belum Dihitung",
                        zScore: bayi['z_score']?.toString() ?? "0.0 SD",
                        statusColor: _getIndikatorColor(
                          bayi['status_gizi']?.toString() ?? "",
                        ),
                        onTapGrafik: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => GrafikPertumbuhanPage(
                                namaBayi: bayi['nama'] ?? "Anak",
                                beratBadan: double.tryParse(
                                      bayi['berat_kg'].toString(),
                                    ) ??
                                    0.0,
                                usiaBulan: int.tryParse(
                                      bayi['usia_bulan'].toString(),
                                    ) ??
                                    0,
                                statusGizi: bayi['status_gizi'] ?? "Belum Dihitung",
                                zScore: bayi['z_score']?.toString() ?? "0.0 SD",
                                keterangan: bayi['keterangan'] ?? "Tidak ada keterangan",
                                bayiId: null,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            );            
            },
          ),
        ),
      ],
    ),
  );
}
} 

class BayiCard extends StatelessWidget {
  final String nama;
  final String usia;
  final String berat;
  final String tinggi;
  final String orangTua;
  final String statusGizi;   
  final String zScore; 
  final Color statusColor;   
  final VoidCallback onTapGrafik; 

  const BayiCard({
    super.key,
    required this.nama,
    required this.usia,
    required this.berat,
    required this.tinggi,
    required this.orangTua,
    required this.statusGizi,
    required this.zScore, 
    required this.statusColor,
    required this.onTapGrafik,
  });

  @override
  Widget build(BuildContext context) {
    const Color primaryBlue = Color(0xFF6C9DCB);
    const Color accentPeach = Color(0xFFFF9E79);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: accentPeach.withOpacity(0.15),
                  child: const Icon(Icons.child_care, color: accentPeach, size: 30),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nama,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Orang Tua: $orangTua",
                        style: const TextStyle(color: Colors.black54, fontSize: 12),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              statusGizi,
                              style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.blueGrey.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              "Z-Score: $zScore",
                              style: TextStyle(color: Colors.blueGrey[700], fontSize: 11, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(height: 1, color: Color(0xFFEDF2F7)),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _infoItem("Usia", usia, Icons.cake_rounded),
                _infoItem("Berat Badan", berat, Icons.monitor_weight_rounded),
                _infoItem("Tinggi Badan", tinggi, Icons.straighten_rounded),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onTapGrafik, 
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.show_chart_rounded, size: 20),
                label: const Text("Lihat Grafik Pertumbuhan Anak", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoItem(String title, String value, IconData icon) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: Colors.black38),
            const SizedBox(width: 4),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          ],
        ),
        const SizedBox(height: 4),
        Text(title, style: const TextStyle(color: Colors.black45, fontSize: 11)),
      ],
    );
  }
}