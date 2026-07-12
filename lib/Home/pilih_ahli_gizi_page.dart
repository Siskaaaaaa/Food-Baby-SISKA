import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:iconsax/iconsax.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rekomendasimpasi/services/api_service.dart';

class PilihAhliGiziPage extends StatefulWidget {
  const PilihAhliGiziPage({super.key});

  @override
  State<PilihAhliGiziPage> createState() => _PilihAhliGiziPageState();
}

class _PilihAhliGiziPageState extends State<PilihAhliGiziPage> {
  List<dynamic> ahliGizi = [];

  String? selectedAhliGizi;
  int? selectedAhliGiziId;

  String kecamatan = "";
  String kota = "";

  bool isLoading = true;

  bool sudahMemilih = false;

@override
void initState() {
  super.initState();
  init();
}

Future<void> init() async {
  await checkSudahMemilih();
  await getAhliGiziByWilayah();
}

  Future<void> getAhliGiziByWilayah() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('user_id');

      if (userId == null) {
        setState(() => isLoading = false);
        return;
      }

      // Ambil data profil orang tua
      final profileResponse = await http.get(
        Uri.parse(
          "${ApiService.profileOrangtua}?user_id=$userId",
        ),
      );

      if (profileResponse.statusCode != 200) {
        setState(() => isLoading = false);
        return;
      }

      final user = jsonDecode(profileResponse.body);

      kecamatan = user['kecamatan'] ?? '';
      kota = user['kota'] ?? '';

      final response = await http.get(
        Uri.parse(
          "${ApiService.baseUrl}/get_nutritionist_by_area?kecamatan=$kecamatan&kota=$kota",
        ),
      );

      if (response.statusCode == 200) {
        setState(() {
          ahliGizi = jsonDecode(response.body);
        });
      }
    } catch (e) {
      debugPrint(e.toString());
    }

    setState(() {
      isLoading = false;
    });
  }

Future<void> checkSudahMemilih() async {
  final prefs = await SharedPreferences.getInstance();
  final userId = prefs.getInt("user_id");

  if (userId == null) return;

  final response = await http.get(
    Uri.parse(
      "${ApiService.baseUrl}/check_selected_nutritionist/$userId",
    ),
  );

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);

    setState(() {
      sudahMemilih = data["selected"];
    });
  }
}

Future<void> simpanPilihan() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('user_id');

    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("User tidak ditemukan"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (selectedAhliGiziId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Pilih ahli gizi terlebih dahulu"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    debugPrint("=== SIMPAN KONSULTASI ===");
    debugPrint("user_id : $userId");
    debugPrint("nutritionist_id : $selectedAhliGiziId");
    debugPrint("url : ${ApiService.pilihAhliGizi()}");

    final response = await http.post(
      Uri.parse(ApiService.pilihAhliGizi()),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "user_id": userId,
        "nutritionist_id": selectedAhliGiziId,
      }),
    );

    debugPrint("STATUS : ${response.statusCode}");
    debugPrint("BODY : ${response.body}");

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result["message"] ?? "Ahli gizi berhasil dipilih",
          ),
          backgroundColor: Colors.green,
        ),
      );

      if (mounted) {
        Navigator.pop(context, true);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Error ${response.statusCode}\n${response.body}",
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  } catch (e) {
    debugPrint("ERROR SIMPAN : $e");

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Terjadi kesalahan: $e"),
        backgroundColor: Colors.red,
      ),
    );
  }
}
Widget _buildAhliGiziCard(Map<String, dynamic> data) {
  final bool isSelected = selectedAhliGiziId == data['id'];

  return GestureDetector(
   onTap: sudahMemilih
    ? null
    : () {
        setState(() {
          selectedAhliGiziId = data['id'];
          selectedAhliGizi = data['name'];
        });
      },
    child: Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isSelected
            ? const Color(0xFFEAF4FF)
            : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected
              ? const Color(0xFF6C9DCB)
              : Colors.grey.shade300,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: const Color(0xFF6C9DCB),
            child: Text(
              data['name']
                  .toString()
                  .substring(0, 1)
                  .toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.person,
                      size: 16,
                      color: Color(0xFF6C9DCB),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        data['name'] ?? '-',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                Row(
                  children: [
                    Icon(
                      Icons.location_on,
                      size: 16,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        data['tempat_kerja'] ?? '-',
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          if (isSelected)
            const Icon(
              Icons.check_circle,
              color: Color(0xFF6C9DCB),
            ),
        ],
      ),
    ),
  );
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFBFD),

      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF6C9DCB),
                Color(0xFF7FA9CE),
              ],
            ),
          ),
        ),
        title: const Text(
          "Pilih Ahli Gizi",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF6C9DCB),
                          Color(0xFFBFD7EA),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Iconsax.user_search,
                          color: Colors.white,
                          size: 30,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            "Ahli Gizi Sesuai Wilayah Anda",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 15),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Kecamatan : $kecamatan",
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 5),
                        
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  if (sudahMemilih)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 15),
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.lock, color: Colors.orange),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            "Anda sudah memilih ahli gizi. Pilihan tidak dapat diubah.",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: ahliGizi.isEmpty
                        ? const Center(
                            child: Text(
                              "Belum ada ahli gizi di wilayah ini",
                            ),
                          )
                        : ListView.builder(
                            itemCount: ahliGizi.length,
                            itemBuilder: (context, index) {
                              return _buildAhliGiziCard(
                                ahliGizi[index],
                              );
                            },
                          ),
                  ),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: (selectedAhliGiziId == null || sudahMemilih)
    ? null
    : simpanPilihan,
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            const Color(0xFF6C9DCB),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        "Simpan Pilihan",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}