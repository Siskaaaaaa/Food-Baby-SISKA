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
  final TextEditingController alamatController = TextEditingController();
  final TextEditingController desaController = TextEditingController();
  final TextEditingController rtController = TextEditingController();
  final TextEditingController rwController = TextEditingController();
  final TextEditingController kecamatanController = TextEditingController();
  final TextEditingController kotaController = TextEditingController();

  final Color primaryBlue = const Color(0xFF6C9DCB);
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
        "alamat": alamatController.text,
        "desa": desaController.text,
        "rt": rtController.text,
        "rw": rwController.text,
        "kecamatan": kecamatanController.text,
        "kota": kotaController.text,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(data["message"]),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(data["message"]),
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
              const Text(
                "Informasi Pribadi",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              _buildTextField(
                controller: noHpController,
                label: "Nomor HP",
                icon: Icons.phone_outlined,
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
                controller: desaController,
                label: "Desa",
                icon: Icons.home_outlined,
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

              _buildTextField(
                controller: kecamatanController,
                label: "Kecamatan",
                icon: Icons.location_city_outlined,
              ),

              _buildTextField(
                controller: kotaController,
                label: "Kota / Kabupaten",
                icon: Icons.map_outlined,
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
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