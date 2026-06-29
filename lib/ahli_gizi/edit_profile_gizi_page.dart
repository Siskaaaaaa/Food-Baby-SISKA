import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rekomendasimpasi/services/api_service.dart';

class EditProfileGiziPage extends StatefulWidget {
  final Map<String, dynamic>? userData;

  const EditProfileGiziPage({
    super.key,
    this.userData,
  });

  @override
  State<EditProfileGiziPage> createState() =>
      _EditProfileGiziPageState();
}

class _EditProfileGiziPageState
    extends State<EditProfileGiziPage> {
  final Color primaryBlue = const Color(0xFF6C9DCB);

  final picker = ImagePicker();
  File? selectedImage;

  late TextEditingController nameController;
  late TextEditingController emailController;
  late TextEditingController hpController;
  late TextEditingController tempatKerjaController;
  late TextEditingController alamatController;
  late TextEditingController desaController;
  late TextEditingController kecamatanController;
  late TextEditingController kotaController;

  bool isLoading = false;

@override
void initState() {
  super.initState();

  final data = widget.userData ?? {};

  nameController = TextEditingController(
    text: data['name']?.toString() ?? '',
  );

  emailController = TextEditingController(
    text: data['email']?.toString() ?? '',
  );

  hpController = TextEditingController(
    text: data['no_hp']?.toString() ?? '',
  );

  tempatKerjaController = TextEditingController(
    text: data['tempat_kerja']?.toString() ?? '',
  );

  alamatController = TextEditingController(
    text: data['alamat']?.toString() ?? '',
  );

  desaController = TextEditingController(
    text: data['desa']?.toString() ?? '',
  );

  kecamatanController = TextEditingController(
    text: data['kecamatan']?.toString() ?? '',
  );

  kotaController = TextEditingController(
    text: data['kota']?.toString() ?? '',
  );
}
  Future<void> pickImage() async {
    final picked =
        await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        selectedImage = File(picked.path);
      });
    }
  }

Future<void> simpan() async {
  setState(() {
    isLoading = true;
  });

  try {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('user_id');

    print("USER ID : $userId");

    final body = {
      "name": nameController.text,
      "email": emailController.text,
      "no_hp": hpController.text,
      "tempat_kerja": tempatKerjaController.text,
      "alamat": alamatController.text,
      "desa": desaController.text,
      "kecamatan": kecamatanController.text,
      "kota": kotaController.text,
    };

    print("BODY : ${jsonEncode(body)}");

    final response = await http.post(
      Uri.parse("${ApiService.updateProfile}?user_id=$userId"),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode(body),
    );

    print("STATUS : ${response.statusCode}");
    print("RESPONSE : ${response.body}");

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Profil berhasil diperbarui"),
        ),
      );

      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Gagal update (${response.statusCode})",
          ),
        ),
      );
    }
  } catch (e) {
    print("ERROR : $e");

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Error : $e"),
      ),
    );
  }

  setState(() {
    isLoading = false;
  });
}

  Widget buildField(
    String label,
    IconData icon,
    TextEditingController controller,
  ) {
    return Padding(
      padding:
          const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],

      appBar: AppBar(
        title: const Text("Edit Profil"),
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
      ),

      body: SingleChildScrollView(
        padding:
            const EdgeInsets.all(20),
        child: Column(
          children: [
            GestureDetector(
              onTap: pickImage,
              child: CircleAvatar(
                radius: 55,
                backgroundColor:
                    primaryBlue.withOpacity(0.1),
                backgroundImage:
                    selectedImage != null
                        ? FileImage(
                            selectedImage!,
                          )
                        : null,
                child: selectedImage == null
                    ? Icon(
                        Icons.camera_alt,
                        size: 40,
                        color: primaryBlue,
                      )
                    : null,
              ),
            ),

            const SizedBox(height: 25),

            buildField(
              "Nama",
              Icons.person,
              nameController,
            ),

            buildField(
              "Email",
              Icons.email,
              emailController,
            ),

            buildField(
              "Nomor HP",
              Icons.phone,
              hpController,
            ),

            buildField(
              "Tempat Praktik",
              Icons.local_hospital,
              tempatKerjaController,
            ),

            buildField(
              "Alamat",
              Icons.location_on,
              alamatController,
            ),

            buildField(
              "Desa",
              Icons.home,
              desaController,
            ),

            buildField(
              "Kecamatan",
              Icons.location_city,
              kecamatanController,
            ),

            buildField(
              "Kota / Kabupaten",
              Icons.map,
              kotaController,
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                icon: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child:
                            CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.save),

                label: const Text(
                  "SIMPAN PERUBAHAN",
                ),

                style:
                    ElevatedButton.styleFrom(
                  backgroundColor:
                      primaryBlue,
                  foregroundColor:
                      Colors.white,
                ),

                onPressed:
                    isLoading ? null : simpan,
              ),
            ),
          ],
        ),
      ),
    );
  }
}