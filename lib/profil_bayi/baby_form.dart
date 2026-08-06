import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:rekomendasimpasi/profil_bayi/baby_profile_page.dart';
import 'package:rekomendasimpasi/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class BabyFormPage extends StatefulWidget {
  const BabyFormPage({super.key});

  @override
  State<BabyFormPage> createState() => _BabyFormPageState();
}

class _BabyFormPageState extends State<BabyFormPage> {
  final TextEditingController namaC = TextEditingController();
  final TextEditingController beratC = TextEditingController();
  final TextEditingController tinggiC = TextEditingController();
  final TextEditingController lilaC = TextEditingController();
  final TextEditingController alergiC = TextEditingController();
  final TextEditingController preferensiC = TextEditingController();
  String? jenisKelamin;
  DateTime? tanggalLahir;

  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  int? userId;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _ambilUserId();
  }

  Future<void> _ambilUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      userId = prefs.getInt('user_id');
    });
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

  @override
  void dispose() {
    namaC.dispose();
    beratC.dispose();
    tinggiC.dispose();
    lilaC.dispose();
    alergiC.dispose();
    preferensiC.dispose();
    super.dispose();
  }

  // ================= HITUNG USIA =================
  int hitungUsiaBulan(DateTime lahir) {
    final now = DateTime.now();
    int years = now.year - lahir.year;
    int months = now.month - lahir.month;
    return (years * 12) + months;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffAEC6D4),
      appBar: AppBar(
        backgroundColor: const Color(0xffAEC6D4),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Tambahkan Data Bayi",
          style: TextStyle(color: Colors.white, fontSize: 20),
        ),
      ),
      body: SingleChildScrollView(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              const SizedBox(height: 20),

              // FOTO
              Center(
                child: GestureDetector(
                  onTap: pilihFoto,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xffF2F5FA),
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
              ),

              const SizedBox(height: 30),

              buildInput("Nama", "Masukkan Nama", namaC),

              const Text("Jenis Kelamin"),
              const SizedBox(height: 6),

              DropdownButtonFormField<String>(
                value: jenisKelamin,
                items: const [
                  DropdownMenuItem(value: "L", child: Text("Laki-laki")),
                  DropdownMenuItem(value: "P", child: Text("Perempuan")),
                ],
                onChanged: (value) {
                  setState(() {
                    jenisKelamin = value;
                  });
                },
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // TANGGAL LAHIR
              const Text("Tanggal Lahir"),
              const SizedBox(height: 6),

              GestureDetector(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    locale: const Locale('id', 'ID'),
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) {
                    setState(() {
                      tanggalLahir = picked;
                    });
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(10),
                    color: Colors.white,
                  ),
                  child: Text(
                    tanggalLahir == null
                        ? "Pilih Tanggal Lahir"
                        : "${tanggalLahir!.day}-${tanggalLahir!.month}-${tanggalLahir!.year}",
                  ),
                ),
              ),

              const SizedBox(height: 12),

              buildInput("Berat (kg)", "Masukkan Berat", beratC,
                  keyboard: TextInputType.number),

              buildInput("Tinggi (cm)", "Masukkan Tinggi", tinggiC,
                  keyboard: TextInputType.number),
              buildInput(
                "LILA (cm)",
                "Masukkan Lingkar Lengan Atas",
                lilaC,
                keyboard: TextInputType.number,
              ),
buildInput(
  "Alergi Bahan Makanan",
  "Masukkan alergi atau '-' jika tidak ada",
  alergiC,
),

buildInput(
  "Makanan yang Disukai",
  "Masukkan preferensi atau '-' jika tidak ada",
  preferensiC,
),

const SizedBox(height: 20),
              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: isLoading ? null : _simpanData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff6C8BAF),
                  padding: const EdgeInsets.all(14),
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Simpan"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= SIMPAN =================
  Future<void> _simpanData() async {
    if (userId == null) return;

    if (tanggalLahir == null || jenisKelamin == null) {
showMessage(
  "Informasi",
  "Lengkapi semua data terlebih dahulu.",
);
      return;
    }

    final nama = namaC.text.trim();
    final beratText = beratC.text.trim();
    final tinggiText = tinggiC.text.trim();
    final lilaText = lilaC.text.trim();

    if (nama.isEmpty ||
        beratText.isEmpty ||
        tinggiText.isEmpty ||
        lilaText.isEmpty) {
      showMessage(
        "Informasi",
        "Semua data wajib diisi.",
      );
      return;
    }

    double berat;
    double tinggi;
    double lila;

    try {
  berat = double.parse(beratText);
  tinggi = double.parse(tinggiText);
  lila = double.parse(lilaText);
} catch (_) {
  showMessage(
    "Format Salah",
    "Berat, tinggi, dan LILA harus berupa angka.",
    icon: Icons.warning_amber_rounded,
    iconColor: Colors.orange,
  );
  return;
}

    final usia = hitungUsiaBulan(tanggalLahir!);

    setState(() => isLoading = true);

try {
  var request = http.MultipartRequest(
    "POST",
    Uri.parse(ApiService.dataBayi),
  );

  request.fields["user_id"] = userId.toString();
  request.fields["nama"] = nama;
  request.fields["jenis_kelamin"] = jenisKelamin!;
  request.fields["usia_bulan"] = usia.toString();
  request.fields["berat_kg"] = berat.toString();
  request.fields["tinggi_cm"] = tinggi.toString();
  request.fields["lila_cm"] = lila.toString();
  request.fields["alergi"] = alergiC.text.trim();
  request.fields["preferensi"] = preferensiC.text.trim();

  // Upload foto
  if (_selectedImage != null) {
    request.files.add(
      await http.MultipartFile.fromPath(
        "photo",
        _selectedImage!.path,
      ),
    );
  }

  var streamedResponse = await request.send();

  var response = await http.Response.fromStream(streamedResponse);

  final result = jsonDecode(response.body);

if ((response.statusCode == 200 || response.statusCode == 201) &&
    result["status"] == true) {
  namaC.clear();
  beratC.clear();
  tinggiC.clear();
  lilaC.clear();
  alergiC.clear();
  preferensiC.clear();

  setState(() {
    jenisKelamin = null;
    tanggalLahir = null;
    _selectedImage = null;
  });

  Navigator.pop(context, true);
} else {
showMessage(
  "Gagal",
  result["message"] ?? "Gagal menyimpan data",
  icon: Icons.error_outline_rounded,
  iconColor: Colors.red,
);
  }
} catch (e) {
  showMessage(
    "Terjadi Kesalahan",
    "Error: $e",
    icon: Icons.warning_amber_rounded,
    iconColor: Colors.orange,
  );
} finally {
  if (mounted) {
    setState(() => isLoading = false);
  }
}
  }

  void showMessage(String title, String message,
    {IconData icon = Icons.info_outline_rounded,
    Color iconColor = const Color(0xFF5383B2)}) {
  if (!mounted) return;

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
              borderRadius: BorderRadius.circular(30),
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
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 45,
                    color: iconColor,
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2C435A),
                  ),
                ),

                const SizedBox(height: 12),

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
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6C8BAF),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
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

  // ================= WIDGET INPUT =================
  Widget buildInput(
      String label, String hint, TextEditingController controller,
      {TextInputType keyboard = TextInputType.text}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboard,
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}