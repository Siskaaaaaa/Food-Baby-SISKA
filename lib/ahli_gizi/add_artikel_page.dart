import 'package:flutter/material.dart';
import 'package:rekomendasimpasi/services/api_service.dart';
import 'package:rekomendasimpasi/ahli_gizi/Tampilan_artikel.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class AddArtikelPage extends StatefulWidget {
  final Artikel? artikel;
  final int nutritionistId;
  

  const AddArtikelPage({
    super.key,
    required this.nutritionistId,
    this.artikel,
  });

  @override
  State<AddArtikelPage> createState() => _AddArtikelPageState();
}

class _AddArtikelPageState extends State<AddArtikelPage> {
  final TextEditingController judulController = TextEditingController();
  final TextEditingController deskripsiController = TextEditingController();

  final Color primary = const Color(0xFF6C9DCB);
  @override
    void initState() {
      super.initState();

      if (widget.artikel != null) {
        judulController.text = widget.artikel!.judul;
        deskripsiController.text = widget.artikel!.deskripsi;
      }
    }
  File? _image;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
  final XFile? picked = await _picker.pickImage(
    source: ImageSource.gallery,
    imageQuality: 80,
  );

  if (picked != null) {
    setState(() {
      _image = File(picked.path);
    });
  }
}

void showResultDialog({
  required bool success,
  required String message,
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
                  width: 85,
                  height: 85,
                  decoration: BoxDecoration(
                    color: success
                        ? const Color(0xFFEAF7EE)
                        : const Color(0xFFFFEBEE),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    success
                        ? Icons.check_circle_rounded
                        : Icons.cancel_rounded,
                    size: 50,
                    color: success ? Colors.green : Colors.red,
                  ),
                ),

                const SizedBox(height: 18),

                Text(
                  success ? "Berhasil" : "Gagal",
                  style: const TextStyle(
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
                    onPressed: () {
                      Navigator.pop(context);

                      if (success) {
                        Navigator.pop(context);
                      }
                    },
                    child: const Text(
                      "OK",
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF6C9DCB),
              Color(0xFFBFD7ED),
              Color(0xFFF8FAFC),
            ],
          ),
        ),

        child: SafeArea(
          child: Column(
            children: [

              // ===== HEADER =====
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      widget.artikel == null
                          ? "Tambah Artikel"
                          : "Edit Artikel",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // ===== FORM CARD =====
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(35),
                      topRight: Radius.circular(35),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 20,
                        offset: Offset(0, -5),
                      )
                    ],
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        const Text(
                          "Buat Artikel Edukasi",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 6),

                        const Text(
                          "Tulis artikel edukasi MPASI untuk orang tua bayi",
                          style: TextStyle(
                            color: Colors.black54,
                          ),
                        ),

                        const SizedBox(height: 25),

                        // ===== INPUT JUDUL =====
                        _buildInput(
                          controller: judulController,
                          icon: Icons.title,
                          hint: "Judul Artikel",
                        ),

                        const SizedBox(height: 15),

                        // ===== INPUT DESKRIPSI =====
                        _buildInput(
                          controller: deskripsiController,
                          icon: Icons.article,
                          hint: "Deskripsi Artikel",
                          maxLines: 6,
                        ),

                        const SizedBox(height: 30),

                        const SizedBox(height: 20),

GestureDetector(
  onTap: _pickImage,
  child: Container(
    width: double.infinity,
    height: 180,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: Colors.grey.shade300),
      color: Colors.grey.shade100,
    ),
    child: _image == null
        ? const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_photo_alternate,
                  size: 50,
                  color: Colors.grey),
              SizedBox(height: 10),
              Text("Pilih Foto Artikel"),
            ],
          )
        : ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.file(
              _image!,
              fit: BoxFit.cover,
            ),
          ),
  ),
),

                        // ===== BUTTON =====
                        Container(
                          width: double.infinity,
                          height: 55,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF6C9DCB), Color(0xFF4F7DA8)],
                            ),
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [
                              BoxShadow(
                                color: Color(0xFF6C9DCB).withOpacity(0.4),
                                blurRadius: 10,
                                offset: Offset(0, 5),
                              )
                            ],
                          ),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                            onPressed: () async {
                              String judul = judulController.text.trim();
                              String deskripsi = deskripsiController.text.trim();

                              if (judul.isEmpty || deskripsi.isEmpty) {
                                showResultDialog(
  success: false,
  message: "Semua field wajib diisi.",
);
                                return;
                              }
                              bool success;

                              if (widget.artikel == null) {

                                success = await ApiService.insertArtikel(
                                  judul: judul,
                                  deskripsi: deskripsi,
                                  nutritionistId: widget.nutritionistId,
                                  image: _image,
                                );

                              } else {

                                success = await ApiService.updateArtikel(
                                  widget.artikel!.id,
                                  judul,
                                  deskripsi,
                                );

                              }
                              if (success) {
  showResultDialog(
    success: true,
    message: "Artikel berhasil disimpan.",
  );
} else {
  showResultDialog(
    success: false,
    message: "Gagal menyimpan artikel.",
  );
}
                            },
                              child: Text(
                                widget.artikel == null
                                    ? "PUBLISH ARTIKEL"
                                    : "UPDATE ARTIKEL",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                        )
                      ],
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

  // ===== WIDGET INPUT MODERN =====
Widget _buildInput({
  required TextEditingController controller,
  required IconData icon,
  required String hint,
  int maxLines = 1,
}) {
  return Container(
    margin: const EdgeInsets.only(bottom: 15),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 10,
          offset: const Offset(0, 4),
        )
      ],
    ),
    child: TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: primary),
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.all(16),
      ),
    ),
  );
}
}