import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:rekomendasimpasi/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class EditBabyPage extends StatefulWidget {
  final int id; // ✅ WAJIB
  final String nama;
  final String usia;
  final String berat;
  final String tinggi;
  final String alergi;
  final String preferensi;

  const EditBabyPage({
    super.key,
    required this.id,
    required this.nama,
    required this.usia,
    required this.berat,
    required this.tinggi,
    required this.alergi,
    required this.preferensi,
  });

  @override
  State<EditBabyPage> createState() => _EditBabyPageState();
}

class _EditBabyPageState extends State<EditBabyPage> {

  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  late TextEditingController namaC;
  late TextEditingController usiaC;
  late TextEditingController beratC;
  late TextEditingController tinggiC;
  late TextEditingController alergiC;
  late TextEditingController preferensiC;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    namaC = TextEditingController(text: widget.nama);
    usiaC = TextEditingController(text: widget.usia);
    beratC = TextEditingController(text: widget.berat);
    tinggiC = TextEditingController(text: widget.tinggi);
    alergiC = TextEditingController(text: widget.alergi);
    preferensiC = TextEditingController(text: widget.preferensi);
  }
  Future<void> pilihFoto() async {
  final XFile? image = await _picker.pickImage(
    source: ImageSource.gallery,
    imageQuality: 80,
  );

  if (image != null) {
    setState(() {
      _selectedImage = File(image.path);
    });
  }
}

  // ================= UPDATE =================
  Future<bool> _updateBabyData() async {
    setState(() => isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('user_id');

      if (userId == null) {
        throw Exception("User belum login");
      }

      final response = await http.put(
  Uri.parse(ApiService.updateBayi),
  headers: {'Content-Type': 'application/json'},
  body: jsonEncode({
    "id": widget.id,
    "user_id": userId,
    "nama": namaC.text,
    "usia_bulan": int.tryParse(usiaC.text) ?? 0,
    "berat_kg": double.tryParse(beratC.text) ?? 0.0,
    "tinggi_cm": double.tryParse(tinggiC.text) ?? 0.0,
    "alergi": alergiC.text,
    "preferensi": preferensiC.text,
  }),
);
      print("STATUS: ${response.statusCode}");
      print("BODY: ${response.body}");

      final result = jsonDecode(response.body);

      if (response.statusCode == 200 && result['status'] == true) {
        return true;
      } else {
        throw Exception(result['message'] ?? "Gagal update");
      }
    } catch (e) {
      print("ERROR: $e");
      return false;
    } finally {
      setState(() => isLoading = false);
    }
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF7BA8C8),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 10),
            const Text(
              "Edit Data Bayi",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 15),

            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // BACK
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: const Icon(Icons.arrow_back),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      // FOTO
                      GestureDetector(
  onTap: pilihFoto,
  child: Container(
    width: 140,
    height: 140,
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      color: Color(0xFFE8F3FA),
    ),
    child: ClipOval(
      child: _selectedImage != null
          ? Image.file(
              _selectedImage!,
              fit: BoxFit.cover,
            )
          : Image.asset(
              "assets/images/Bayi.jpg",
              fit: BoxFit.cover,
            ),
    ),
  ),
),

                      const SizedBox(height: 25),

                      buildLabel("Nama"),
                      buildField(namaC),
                      const SizedBox(height: 15),

                      buildLabel("Usia (bulan)"),
                      buildField(usiaC),
                      const SizedBox(height: 15),

                      buildLabel("Berat (kg)"),
                      buildField(beratC),
                      const SizedBox(height: 15),

                      buildLabel("Tinggi (cm)"),
                      buildField(tinggiC),
                      const SizedBox(height: 15),

                      buildLabel("Alergi"),
                      buildField(alergiC),
                      const SizedBox(height: 15),

                      buildLabel("Preferensi"),
                      buildField(preferensiC),

                      const SizedBox(height: 30),

                      // BUTTON
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text("Batal"),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: isLoading
                                  ? null
                                  : () async {
                                      bool success =
                                          await _updateBabyData();

                                      if (success) {
                                        Navigator.pop(context, true);
                                      } else {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                                "Gagal menyimpan perubahan"),
                                          ),
                                        );
                                      }
                                    },
                              child: isLoading
                                  ? const CircularProgressIndicator(
                                      color: Colors.white)
                                  : const Text("Simpan"),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildLabel(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(text),
    );
  }

  Widget buildField(TextEditingController c) {
    return TextField(
      controller: c,
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}