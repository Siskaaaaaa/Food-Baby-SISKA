import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../StatusVerifikasi/status_verifikasi_page.dart';

class DataAhliGiziPage extends StatefulWidget {
  final bool wajibLengkapi;

  const DataAhliGiziPage({
    super.key,
    this.wajibLengkapi = false,
  });

  @override
  State<DataAhliGiziPage> createState() => _DataAhliGiziPageState();
}

class _DataAhliGiziPageState extends State<DataAhliGiziPage> {
  final TextEditingController noHpController = TextEditingController();
  final TextEditingController tempatKerjaController =
      TextEditingController();
  final TextEditingController strController = TextEditingController();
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

  bool isLoading = false;

  final Color primaryBlue = const Color(0xFF6C9DCB);

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  void dispose() {
    noHpController.dispose();
    tempatKerjaController.dispose();
    strController.dispose();
    alamatController.dispose();
    rtController.dispose();
    rwController.dispose();
    kotaController.dispose();
    super.dispose();
  }

  // ============================================================
  // LOAD DATA
  // ============================================================

  Future<void> loadData() async {
    await getKecamatan();
    await loadUser();
  }

  // ============================================================
  // LOAD DATA USER
  // ============================================================

  Future<void> loadUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final int? userId = prefs.getInt("user_id");

      if (userId == null) return;

      final response = await http.get(
        Uri.parse("${ApiService.profile}?user_id=$userId"),
      );

      if (response.statusCode != 200) return;

      final data = jsonDecode(response.body);

      if (!mounted) return;

      setState(() {
        noHpController.text = data["no_hp"] ?? "";
        tempatKerjaController.text = data["tempat_kerja"] ?? "";
        strController.text = data["str_number"] ?? "";
        alamatController.text = data["alamat"] ?? "";
        rtController.text = data["rt"] ?? "";
        rwController.text = data["rw"] ?? "";

        selectedKecamatan = data["kecamatan"];
      });

      // ========================================================
      // LOAD DESA SESUAI KECAMATAN
      // ========================================================

      if (selectedKecamatan != null &&
          selectedKecamatan!.isNotEmpty) {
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

          if (!mounted) return;

          setState(() {
            selectedDesa = data["desa"];
          });
        }
      }
    } catch (e) {
      debugPrint("ERROR LOAD USER: $e");
    }
  }

  // ============================================================
  // GET KECAMATAN
  // ============================================================

  Future<void> getKecamatan() async {
    try {
      final response = await http.get(
        Uri.parse("${ApiService.baseUrl}/api/kecamatan"),
      );

      if (response.statusCode == 200) {
        if (!mounted) return;

        setState(() {
          kecamatanList = jsonDecode(response.body);
        });
      }
    } catch (e) {
      debugPrint("ERROR GET KECAMATAN: $e");
    }
  }

  // ============================================================
  // GET DESA
  // ============================================================

  Future<void> getDesa(int kecamatanId) async {
    try {
      final response = await http.get(
        Uri.parse("${ApiService.baseUrl}/api/desa/$kecamatanId"),
      );

      if (response.statusCode == 200) {
        if (!mounted) return;

        setState(() {
          desaList = jsonDecode(response.body);
        });
      }
    } catch (e) {
      debugPrint("ERROR GET DESA: $e");
    }
  }

  // ============================================================
  // SIMPAN DATA AHLI GIZI
  // ============================================================

  Future<void> simpanData() async {
    // ==========================================================
    // VALIDASI FORM
    // ==========================================================

    if (noHpController.text.trim().isEmpty) {
      showMessage("Nomor HP wajib diisi");
      return;
    }

    if (strController.text.trim().isEmpty) {
      showMessage("Nomor STR wajib diisi");
      return;
    }

    if (tempatKerjaController.text.trim().isEmpty) {
      showMessage("Tempat kerja / instansi wajib diisi");
      return;
    }

    if (alamatController.text.trim().isEmpty) {
      showMessage("Alamat wajib diisi");
      return;
    }

    if (selectedKecamatan == null ||
        selectedKecamatan!.isEmpty) {
      showMessage("Kecamatan wajib dipilih");
      return;
    }

    if (selectedDesa == null ||
        selectedDesa!.isEmpty) {
      showMessage("Desa wajib dipilih");
      return;
    }

    // ==========================================================
    // CEK USER ID
    // ==========================================================

    setState(() {
      isLoading = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();

      final int? userId = prefs.getInt("user_id");

      if (userId == null) {
        showMessage("User tidak ditemukan. Silakan login kembali.");
        return;
      }

      // ========================================================
      // KIRIM DATA KE BACKEND
      // ========================================================

      final response = await http.post(
        Uri.parse(ApiService.updateDataAhliGizi),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "user_id": userId,
          "no_hp": noHpController.text.trim(),
          "tempat_kerja": tempatKerjaController.text.trim(),
          "str_number": strController.text.trim(),
          "alamat": alamatController.text.trim(),
          "rt": rtController.text.trim(),
          "rw": rwController.text.trim(),
          "desa": selectedDesa ?? "",
          "kecamatan": selectedKecamatan ?? "",
          "kota": kotaController.text.trim(),
        }),
      );

      final data = jsonDecode(response.body);

      if (!mounted) return;

      // ========================================================
      // BERHASIL
      // ========================================================

      if (response.statusCode == 200 &&
          data["success"] == true) {

        // Simpan status terbaru ke SharedPreferences
        await prefs.setString(
          "verification_status",
          data["verification_status"] ?? "pending",
        );

        // ======================================================
        // LANGSUNG KE HALAMAN STATUS VERIFIKASI
        // ======================================================

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => const StatusVerifikasiPage(),
          ),
          (route) => false,
        );

      } else {
        showMessage(
          data["message"] ?? "Gagal menyimpan data",
        );
      }
    } catch (e) {
      if (!mounted) return;

      showMessage(
        "Terjadi kesalahan:\n$e",
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // ============================================================
  // MESSAGE
  // ============================================================

  void showMessage(String message) {
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            "Informasi",
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !widget.wajibLengkapi,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && widget.wajibLengkapi) {
          showMessage(
            "Silakan lengkapi data ahli gizi terlebih dahulu.",
          );
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FA),

        appBar: AppBar(
          automaticallyImplyLeading: !widget.wajibLengkapi,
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

                // =================================================
                // INFORMASI JIKA WAJIB LENGKAPI
                // =================================================

                if (widget.wajibLengkapi) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(15),

                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF4E5),
                      borderRadius: BorderRadius.circular(14),
                    ),

                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Colors.orange,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            "Silakan lengkapi data profesi ahli gizi terlebih dahulu sebelum dapat menggunakan aplikasi.",
                            style: TextStyle(
                              color: Colors.black87,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                ],

                // =================================================
                // NOMOR HP
                // =================================================

                _buildTextField(
                  controller: noHpController,
                  label: "Nomor HP",
                  icon: Icons.phone_outlined,
                ),

                // =================================================
                // STR
                // =================================================

                _buildTextField(
                  controller: strController,
                  label: "Nomor STR (Surat Tanda Registrasi)",
                  icon: Icons.badge_outlined,
                ),

                // =================================================
                // TEMPAT KERJA
                // =================================================

                _buildTextField(
                  controller: tempatKerjaController,
                  label: "Tempat Kerja / Instansi",
                  icon: Icons.local_hospital_outlined,
                ),

                // =================================================
                // ALAMAT
                // =================================================

                _buildTextField(
                  controller: alamatController,
                  label: "Alamat",
                  icon: Icons.location_on_outlined,
                  maxLines: 2,
                ),

                // =================================================
                // KABUPATEN
                // =================================================

                _buildTextField(
                  controller: kotaController,
                  label: "Kabupaten",
                  icon: Icons.map_outlined,
                  readOnly: true,
                ),

                // =================================================
                // KECAMATAN
                // =================================================

                buildDropdown(
                  label: "Kecamatan",
                  value: selectedKecamatan,
                  items: kecamatanList,

                  onChanged: (value) {
                    final data =
                        kecamatanList.firstWhere(
                      (item) =>
                          item['nama_kecamatan'] ==
                          value,
                      orElse: () => null,
                    );

                    setState(() {
                      selectedKecamatan = value;
                      selectedKecamatanId = data?['id'];
                      selectedDesa = null;
                      desaList.clear();
                    });

                    if (selectedKecamatanId != null) {
                      getDesa(
                        selectedKecamatanId!,
                      );
                    }
                  },
                ),

                // =================================================
                // DESA
                // =================================================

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

                // =================================================
                // RT RW
                // =================================================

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

                const SizedBox(height: 10),

                // =================================================
                // TOMBOL SIMPAN
                // =================================================

                SizedBox(
                  width: double.infinity,
                  height: 55,

                  child: ElevatedButton.icon(

                    icon: isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child:
                                CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(
                            Icons.save_outlined,
                          ),

                    label: Text(
                      isLoading
                          ? "MENYIMPAN..."
                          : "SIMPAN DATA",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),

                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBlue,
                      foregroundColor: Colors.white,
                      elevation: 0,

                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(15),
                      ),
                    ),

                    onPressed:
                        isLoading ? null : simpanData,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // DROPDOWN
  // ============================================================

  Widget buildDropdown({
    required String label,
    required String? value,
    required List items,
    required Function(String?) onChanged,
  }) {
    String? safeValue;

    if (value != null && value.isNotEmpty) {
      final exists = items.any(
        (item) =>
            (item['nama_kecamatan'] ??
                item['nama_desa']) ==
            value,
      );

      if (exists) {
        safeValue = value;
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),

      child: DropdownButtonFormField<String>(
        value: safeValue,

        decoration: InputDecoration(
          prefixIcon: const Icon(
            Icons.location_on_outlined,
          ),
          labelText: label,
          filled: true,
          fillColor: Colors.grey[100],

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

        items: items.map<DropdownMenuItem<String>>(
          (item) {

            final String itemName =
                item['nama_kecamatan'] ??
                item['nama_desa'];

            return DropdownMenuItem<String>(
              value: itemName,
              child: Text(itemName),
            );
          },
        ).toList(),

        onChanged: onChanged,
      ),
    );
  }

  // ============================================================
  // TEXT FIELD
  // ============================================================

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

          contentPadding:
              const EdgeInsets.symmetric(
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