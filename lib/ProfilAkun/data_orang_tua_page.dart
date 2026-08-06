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
  final TextEditingController rtController = TextEditingController();
  final TextEditingController rwController = TextEditingController();
  final TextEditingController noHpController = TextEditingController();
  final TextEditingController kotaController = TextEditingController(
  text: "Kabupaten Brebes",
);

Widget buildDropdown({
  required String label,
  required String? value,
  required List items,
  required Function(String?) onChanged,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: DropdownButtonFormField<String>(
      value: value,

      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.grey.shade50,

        prefixIcon: const Icon(
          Iconsax.location,
          color: Color(0xFF7AA3C8),
        ),

        labelText: label,

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
      ),

      items: items.map<DropdownMenuItem<String>>((item) {

        return DropdownMenuItem<String>(
          value: item['nama_kecamatan'] ?? item['nama_desa'],
          child: Text(
            item['nama_kecamatan'] ?? item['nama_desa'],
          ),
        );

      }).toList(),

      onChanged: onChanged,

      validator: (value) {
        if (value == null || value.isEmpty) {
          return "$label belum dipilih";
        }
        return null;
      },
    ),
  );
}

List kecamatanList = [];
List desaList = [];

String? selectedKecamatan;
String? selectedDesa;

int? selectedKecamatanId;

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
  userId = prefs.getInt('user_id');

  if (userId == null) return;

  final response = await http.get(
    Uri.parse("${ApiService.profile}?user_id=$userId"),
  );

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);

    print("DATA USER:");
    print(data);


    // Format nama agar sama dengan database
    String? formatNama(String? text) {
      if (text == null || text.isEmpty) return null;

      return text
          .trim()
          .toLowerCase()
          .split(' ')
          .map((e) =>
              e.isNotEmpty
                  ? e[0].toUpperCase() + e.substring(1)
                  : e)
          .join(' ');
    }


    final namaKecamatan = formatNama(data['kecamatan']);
    final namaDesa = data['desa']?.toString().trim();


    setState(() {

      namaController.text = data['name'] ?? '';

      alamatController.text = data['alamat'] ?? '';

      // Dropdown Kecamatan
      selectedKecamatan = namaKecamatan;


      // Dropdown Desa
      selectedDesa = namaDesa;


      rtController.text = data['rt'] ?? '';

      rwController.text = data['rw'] ?? '';


      // Kabupaten otomatis
      kotaController.text = "Kabupaten Brebes";


      noHpController.text = data['no_hp'] ?? '';

    });



    print("Kecamatan dipilih : $selectedKecamatan");


    // Cari ID Kecamatan
    if (selectedKecamatan != null &&
        kecamatanList.isNotEmpty) {


      final kecamatan = kecamatanList.firstWhere(
        (item) =>
            item['nama_kecamatan']
                .toString()
                .toLowerCase() ==
            selectedKecamatan!
                .toLowerCase(),

        orElse: () => null,
      );


      if (kecamatan != null) {


        selectedKecamatanId = kecamatan['id'];


        print(
          "ID Kecamatan : $selectedKecamatanId"
        );


        // Ambil desa berdasarkan kecamatan
        await getDesa(selectedKecamatanId!);



        setState(() {

          selectedDesa = namaDesa;

        });


        print(
          "Desa dipilih : $selectedDesa"
        );

      }

    }

  }
}
Future<void> getDesa(int kecamatanId) async {


  final response = await http.get(
    Uri.parse(
      "${ApiService.baseUrl}/api/desa/$kecamatanId"
    ),
  );


  if(response.statusCode == 200){

    setState((){

      desaList = jsonDecode(response.body);

    });

  }

}

Future<void> getKecamatan() async {

  final response = await http.get(
    Uri.parse("${ApiService.baseUrl}/api/kecamatan"),
  );


  if(response.statusCode == 200){

    setState((){

      kecamatanList = jsonDecode(response.body);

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

        "desa": selectedDesa ?? "",

        "rt": rtController.text,
        "rw": rwController.text,

        "kecamatan": selectedKecamatan ?? "",

        "kota": "Kabupaten Brebes",

        "no_hp": noHpController.text,
      },
    );


    if (response.statusCode == 200) {

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const ProfilPage(),
        ),
      );


    } else {

      showMessage(
        "Gagal memperbarui data orang tua."
      );

    }
  }
}
  void showMessage(String message) {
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
                  decoration: const BoxDecoration(
                    color: Color(0xFFEAF7EF),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_outline_rounded,
                    size: 45,
                    color: Colors.green,
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  "Berhasil",
                  style: TextStyle(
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

                const SizedBox(height: 25),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7AA3C8),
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
                        fontSize: 16,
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
                      label: "Kabupaten/Kota",
                      controller: kotaController,
                    ),

                    buildInput(
                      label: "Alamat",
                      controller: alamatController,
                      icon: Iconsax.location,
                    ),
buildDropdown(
  label: "Kecamatan",
  value: selectedKecamatan,
  items: kecamatanList,
  onChanged: (value){

    final data = kecamatanList.firstWhere(
      (item)=>item['nama_kecamatan']==value
    );


    setState(() {

      selectedKecamatan = value;

      selectedKecamatanId = data['id'];

      selectedDesa = null;

      desaList=[];

    });


    getDesa(data['id']);

  },
),



buildDropdown(
  label: "Desa",
  value: selectedDesa,
  items: desaList,
  onChanged: (value){

    setState((){

      selectedDesa=value;

    });

  },
),



Row(
 children:[
  Expanded(
   child: buildInput(
    label:"RT",
    controller:rtController,
    type:TextInputType.number
   ),
  ),

  SizedBox(width:10),

  Expanded(
   child: buildInput(
    label:"RW",
    controller:rwController,
    type:TextInputType.number
   ),
  ),
 ]
),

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