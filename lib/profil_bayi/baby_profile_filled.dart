import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:rekomendasimpasi/Artikel/Artikel_page.dart';
import 'package:rekomendasimpasi/Home/home_page.dart';
import 'package:rekomendasimpasi/ProfilAkun/profil_page.dart';
import 'package:rekomendasimpasi/profil_bayi/edit_baby_page.dart';
import 'package:rekomendasimpasi/profil_bayi/riwayat_pertumbuhan_page.dart';
import 'package:rekomendasimpasi/services/api_service.dart';

class BabyProfileFilledPage extends StatefulWidget {
  final int id;
  final String nama;
  final String usia;
  final String jenisKelamin;
  final String berat;
  final String tinggi;
  final String alergi;
  final String preferensi;
  final String statusGizi;
  final String zScore;
  final String? foto;

  const BabyProfileFilledPage({
    super.key,
    required this.id,
    required this.nama,
    required this.usia,
    required this.jenisKelamin,
    required this.berat,
    required this.tinggi,
    required this.alergi,
    required this.preferensi,
    required this.statusGizi,
    required this.zScore,
    required this.foto,
  });

  @override
  State<BabyProfileFilledPage> createState() =>
      _BabyProfileFilledPageState();
}

class _BabyProfileFilledPageState
    extends State<BabyProfileFilledPage> {
  late int id;
  late String nama;
  late String usia;
  late String berat;
  late String tinggi;
  late String alergi;
  late String preferensi;
  late String foto;

@override
void initState() {
  super.initState();
  id = widget.id;
  nama = widget.nama;
  usia = widget.usia;
  berat = widget.berat;
  tinggi = widget.tinggi;
  alergi = widget.alergi;
  preferensi = widget.preferensi;
  foto = widget.foto ?? '';

  print("========== FOTO ==========");
  print(foto);
  print("${ApiService.baseUrl}/uploads/bayi/$foto");

}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffAEC6D4),
      appBar: AppBar(
        backgroundColor: const Color(0xffAEC6D4),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Biodata Bayi",
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.white),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EditBabyPage(
                    id: id,
                    nama: nama,
                    usia: usia,
                    berat: berat,
                    tinggi: tinggi,
                    alergi: alergi,
                    preferensi: preferensi,
                  ),
                ),
              );

              if (result != null) {
                setState(() {
                  nama = result['nama'];
                  usia = result['usia'];
                  berat = result['berat'];
                  tinggi = result['tinggi'];
                  alergi = result['alergi'];
                  preferensi = result['preferensi'];
                });
              }
            },
          ),
        ],
      ),



      // ✅ FIX UTAMA DI SINI
      body: SingleChildScrollView(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(25),
            ),
          ),
          child: Column(
            children: [
              // FOTO
              Container(
                width: 120,
                height: 120,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xffF2F5FA),
                ),
                child: ClipOval(
  child: (foto.isNotEmpty)
      ? Image.network(
          "${ApiService.baseUrl}/uploads/bayi/$foto",
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Image.asset("assets/images/Bayi.jpg");
          },
        )
      : Image.asset("assets/images/Bayi.jpg"),
),
              ),

              const SizedBox(height: 20),

              // NAMA
              Text(
                nama,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 25),
              const SizedBox(height: 15),

Row(
  children: [
    Expanded(
      child: ElevatedButton.icon(
        icon: const Icon(Iconsax.add),
        label: const Text("Update"),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6C9DCB),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        onPressed: () {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => UpdateGrowthDialog(bayiId: id),
          );
        },
      ),
    ),

    const SizedBox(width: 10),

    Expanded(
      child: ElevatedButton.icon(
        icon: const Icon(Iconsax.chart_2),
        label: const Text("Pertumbuhan"),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => RiwayatPertumbuhanPage(
                bayiId: id,
                namaBayi: nama,
              ),
            ),
          );
        },
      ),
    ),
  ],
),
              // DATA
              buildField("Usia", "$usia bulan"),
              buildField("Berat", "$berat kg"),
              buildField("Tinggi", "$tinggi cm"),
              buildField("Alergi", alergi),
              buildField("Preferensi", preferensi),
            ],
          ),
        ),
      ),

      // OPTIONAL NAVBAR (kalau mau dipakai)
      bottomNavigationBar: _buildBottomNav(context),
    );
  }

  // ================= FIELD =================
  Widget buildField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xffF6F7F9),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(value),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  // ================= BOTTOM NAV =================
  Widget _buildBottomNav(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 25),
      height: 70,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(25),
          topRight: Radius.circular(25),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _NavItem(
            icon: Iconsax.home,
            label: "Home",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const HomePage(),
                ),
              );
            },
          ),
          const _NavItem(
            icon: Iconsax.personalcard,
            label: "Data Baby",
            active: true,
          ),
          _NavItem(
  icon: Iconsax.document,
  label: "Artikel",
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ArtikelPage(),
      ),
    );
  },
),

          _NavItem(
  icon: Iconsax.user,
  label: "Profil",
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ProfilPage(),
      ),
    );
  },
),
        ],
      ),
    );
  }
}

class UpdateGrowthDialog extends StatefulWidget {
  final int bayiId;

  const UpdateGrowthDialog({super.key, required this.bayiId});

  @override
  State<UpdateGrowthDialog> createState() => _UpdateGrowthDialogState();
}

class _UpdateGrowthDialogState extends State<UpdateGrowthDialog> {
  final TextEditingController beratController = TextEditingController();
  final TextEditingController tinggiController = TextEditingController();

  @override
  void dispose() {
    beratController.dispose();
    tinggiController.dispose();
    super.dispose();
  }

void simpan() async {
  final success = await ApiService.updateGrowthBayi(
    id: widget.bayiId,
    berat: double.parse(beratController.text),
    tinggi: double.parse(tinggiController.text),
  );

  if (!mounted) return;

  if (success) {
    Navigator.pop(context); // tutup dialog dulu

    Future.delayed(const Duration(milliseconds: 200), () {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Berhasil"),
          content: const Text("Data berhasil diupdate"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("OK"),
            )
          ],
        ),
      );
    });
  }
}
  @override
  Widget build(BuildContext context) {
return Dialog(
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(25),
  ),
  child: ClipRRect(
    borderRadius: BorderRadius.circular(25),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [

        // HEADER
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 20),
          color: const Color(0xFF6C9DCB),
          child: const Column(
            children: [
              Icon(
                Icons.monitor_weight_outlined,
                color: Colors.white,
                size: 40,
              ),
              SizedBox(height: 8),
              Text(
                "Update Pertumbuhan",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),

        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [

              TextField(
                controller: beratController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "Berat (kg)",
                  prefixIcon: const Icon(Icons.monitor_weight),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              TextField(
                controller: tinggiController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "Tinggi (cm)",
                  prefixIcon: const Icon(Icons.height),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.grey[700],
                        side: const BorderSide(
                          color: Colors.grey,
                        ),
                        padding:
                            const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Batal"),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            const Color(0xFF6C9DCB),
                        foregroundColor: Colors.white,
                        padding:
                            const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: simpan,
                      child: const Text("Simpan"),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  ),
);
  }
}

// ================= NAV ITEM =================
class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback? onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    this.active = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 24,
            color: active ? const Color(0xFF6C9DCB) : Colors.black45,
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color:
                  active ? const Color(0xFF6C9DCB) : Colors.black45,
            ),
          ),
        ],
        
      ),
    );
    
  }
}