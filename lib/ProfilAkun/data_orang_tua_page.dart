import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rekomendasimpasi/services/api_service.dart';
import 'package:rekomendasimpasi/ProfilAkun/profil_page.dart';

class DataOrangTuaPage extends StatefulWidget {
  const DataOrangTuaPage({super.key});

  @override
  State<DataOrangTuaPage> createState() => _DataOrangTuaPageState();
}

class _DataOrangTuaPageState extends State<DataOrangTuaPage> {
  final _formKey = GlobalKey<FormState>();

  int? userId;

  final TextEditingController namaController = TextEditingController();
  final TextEditingController alamatController = TextEditingController();
  final TextEditingController desaController = TextEditingController();
  final TextEditingController rtController = TextEditingController();
  final TextEditingController rwController = TextEditingController();
  final TextEditingController kecamatanController = TextEditingController();
  final TextEditingController kotaController = TextEditingController();
  final TextEditingController noHpController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    userId = prefs.getInt('user_id');

    if (userId == null) return;

    final response = await http.get(
      Uri.parse("${ApiService.profile}?user_id=$userId"),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      setState(() {
        namaController.text = data['name'] ?? '';
        alamatController.text = data['alamat'] ?? '';
        desaController.text = data['desa'] ?? '';
        rtController.text = data['rt'] ?? '';
        rwController.text = data['rw'] ?? '';
        kecamatanController.text = data['kecamatan'] ?? '';
        kotaController.text = data['kota'] ?? '';
        noHpController.text = data['no_hp'] ?? '';
      });
    }
  }

  void simpanData() async {
    if (_formKey.currentState!.validate()) {
      final response = await http.post(
        Uri.parse("${ApiService.updateUser}"),
        body: {
          "user_id": userId.toString(),
          "alamat": alamatController.text,
          "desa": desaController.text,
          "rt": rtController.text,
          "rw": rwController.text,
          "kecamatan": kecamatanController.text,
          "kota": kotaController.text,
          "no_hp": noHpController.text,
        },
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Data orang tua berhasil diperbarui"),
          ),
        );
      }
    }
  }

  Widget buildInput({
    required String label,
    required TextEditingController controller,
    IconData? icon,
    TextInputType? type,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: type,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.grey.shade50,
          prefixIcon: Icon(icon ?? Iconsax.user, color: const Color(0xFF7AA3C8)),
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return "$label tidak boleh kosong";
          }
          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),

      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Data Orang Tua",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF7AA3C8),
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_2, color: Colors.white),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const ProfilPage()),
            );
          },
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF7AA3C8), Color(0xFFB3D4E6)],
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Lengkapi Data Orang Tua",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    "Data ini digunakan untuk identifikasi anak",
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                  )
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    buildInput(
                      label: "Nama Orang Tua",
                      controller: namaController,
                      icon: Iconsax.user,
                    ),
                    buildInput(
                      label: "Alamat",
                      controller: alamatController,
                      icon: Iconsax.location,
                    ),
                    buildInput(label: "Desa", controller: desaController),
                    Row(
                      children: [
                        Expanded(
                          child: buildInput(
                            label: "RT",
                            controller: rtController,
                            type: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: buildInput(
                            label: "RW",
                            controller: rwController,
                            type: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    buildInput(label: "Kecamatan", controller: kecamatanController),
                    buildInput(label: "Kota", controller: kotaController),
                    buildInput(
                      label: "No HP",
                      controller: noHpController,
                      icon: Iconsax.call,
                      type: TextInputType.phone,
                    ),

                    const SizedBox(height: 10),

                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: simpanData,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7AA3C8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          "Simpan Data",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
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