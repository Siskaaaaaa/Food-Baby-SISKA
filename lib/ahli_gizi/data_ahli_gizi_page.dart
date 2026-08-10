import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class DataAhliGiziPage extends StatefulWidget {
  const DataAhliGiziPage({super.key});

  @override
  State<DataAhliGiziPage> createState() => _DataAhliGiziPageState();
}

class _DataAhliGiziPageState extends State<DataAhliGiziPage> {
  final TextEditingController noHpController = TextEditingController();
  final TextEditingController tempatKerjaController = TextEditingController();
  final TextEditingController strController = TextEditingController(); // Controller STR ditambahkan
  final TextEditingController alamatController = TextEditingController();
  final TextEditingController rtController = TextEditingController();
  final TextEditingController rwController = TextEditingController();
  final TextEditingController kotaController =
      TextEditingController(text: "Kabupaten Brebes");

  List kecamatanList = [];
  List desaList = [];

  String? selectedKecamatan;
  String? selectedDesa;
  int? selectedKecamatanId;
  final Color primaryBlue = const Color(0xFF6C9DCB);

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    await getKecamatan();
    await loadUser();
  }

  Future<void> loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    int? userId = prefs.getInt("user_id");

    if (userId == null) return;

    final response = await http.get(
      Uri.parse("${ApiService.profile}?user_id=$userId"),
    );

    if (response.statusCode != 200) return;

    final data = jsonDecode(response.body);

    setState(() {
      noHpController.text = data["no_hp"] ?? "";
      tempatKerjaController.text = data["tempat_kerja"] ?? "";
      strController.text = data["str_number"] ?? ""; // Ambil data STR dari database
      alamatController.text = data["alamat"] ?? "";
      rtController.text = data["rt"] ?? "";
      rwController.text = data["rw"] ?? "";
      selectedKecamatan = data["kecamatan"];
    });

    if (selectedKecamatan != null && selectedKecamatan!.isNotEmpty) {
      final kecamatan = kecamatanList.firstWhere(
        (e) =>
            e["nama_kecamatan"]
                .toString()
                .toLowerCase() ==
            selectedKecamatan!.toLowerCase(),
        orElse: () => null,
      );

      if (kecamatan != null) {
        selectedKecamatanId = kecamatan["id"];
        await getDesa(selectedKecamatanId!);

        setState(() {
          selectedDesa = data["desa"];
        });
      }
    }
  }

  Future<void> getKecamatan() async {
    final response = await http.get(
      Uri.parse("${ApiService.baseUrl}/api/kecamatan"),
    );

    if (response.statusCode == 200) {
      setState(() {
        kecamatanList = jsonDecode(response.body);
      });
    }
  }

  Future<void> getDesa(int kecamatanId) async {
    final response = await http.get(
      Uri.parse("${ApiService.baseUrl}/api/desa/$kecamatanId"),
    );

    if (response.statusCode == 200) {
      setState(() {
        desaList = jsonDecode(response.body);
      });
    }
  }

  Future<void> simpanData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      int? userId = prefs.getInt("user_id");

      if (userId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("User tidak ditemukan")),
        );
        return;
      }

      final response = await http.post(
        Uri.parse(ApiService.updateDataAhliGizi),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "user_id": userId,
          "no_hp": noHpController.text,
          "tempat_kerja": tempatKerjaController.text,
          "str_number": strController.text, // Kirim data STR ke server
          "alamat": alamatController.text,
          "rt": rtController.text,
          "rw": rwController.text,
          "desa": selectedDesa ?? "",
          "kecamatan": selectedKecamatan ?? "",
          "kota": "Kabupaten Brebes",
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data["message"] ?? "Data berhasil disimpan"),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data["message"] ?? "Gagal menyimpan data"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error : $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        title: const Text(
          "Lengkapi Data Ahli Gizi",
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.12),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextField(
                controller: noHpController,
                label: "Nomor HP",
                icon: Icons.phone_outlined,
              ),
              _buildTextField(
                controller: strController,
                label: "Nomor STR (Surat Tanda Registrasi)",
                icon: Icons.badge_outlined,
              ),
              _buildTextField(
                controller: tempatKerjaController,
                label: "Tempat Kerja / Instansi",
                icon: Icons.local_hospital_outlined,
              ),
              _buildTextField(
                controller: alamatController,
                label: "Alamat",
                icon: Icons.location_on_outlined,
                maxLines: 2,
              ),
              _buildTextField(
                controller: kotaController,
                label: "Kabupaten",
                icon: Icons.map_outlined,
                readOnly: true,
              ),
              buildDropdown(
                label: "Kecamatan",
                value: selectedKecamatan,
                items: kecamatanList,
                onChanged: (value) {
                  final data = kecamatanList.firstWhere(
                    (item) => item['nama_kecamatan'] == value,
                    orElse: () => null,
                  );

                  setState(() {
                    selectedKecamatan = value;
                    selectedKecamatanId = data?['id'];
                    selectedDesa = null;
                    desaList.clear();
                  });

                  if (selectedKecamatanId != null) {
                    getDesa(selectedKecamatanId!);
                  }
                },
              ),
              buildDropdown(
                label: "Desa",
                value: selectedDesa,
                items: desaList,
                onChanged: (value) {
                  setState(() {
                    selectedDesa = value;
                  });
                },
              ),
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      controller: rtController,
                      label: "RT",
                      icon: Icons.numbers,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTextField(
                      controller: rwController,
                      label: "RW",
                      icon: Icons.numbers,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.save_outlined),
                  label: const Text(
                    "SIMPAN DATA",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: simpanData,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildDropdown({
    required String label,
    required String? value,
    required List items,
    required Function(String?) onChanged,
  }) {
    // Validasi aman untuk mencegah error assertion jika value tidak ada di dalam items
    String? safeValue;
    if (value != null && value.isNotEmpty) {
      bool exists = items.any((item) =>
          (item['nama_kecamatan'] ?? item['nama_desa']) == value);
      if (exists) {
        safeValue = value;
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        value: safeValue,
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.location_on_outlined),
          labelText: label,
          filled: true,
          fillColor: Colors.grey[100],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
        items: items.map<DropdownMenuItem<String>>((item) {
          String itemName = item['nama_kecamatan'] ?? item['nama_desa'];
          return DropdownMenuItem<String>(
            value: itemName,
            child: Text(itemName),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    bool readOnly = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        maxLines: maxLines,
        decoration: InputDecoration(
          prefixIcon: Icon(
            icon,
            color: Colors.grey[600],
          ),
          labelText: label,
          filled: true,
          fillColor: Colors.grey[100],
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: primaryBlue,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}