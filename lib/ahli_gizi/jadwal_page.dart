import 'package:flutter/material.dart';
import 'package:rekomendasimpasi/services/api_service.dart';
import 'package:rekomendasimpasi/services/notification_service.dart';
import 'package:intl/intl.dart';

class JadwalPage extends StatefulWidget {
  const JadwalPage({super.key});

  @override
  State<JadwalPage> createState() => _JadwalPageState();
}

class _JadwalPageState extends State<JadwalPage> {
  final List<Map<String, dynamic>> _list = [];

  final judulC = TextEditingController();
  final waktuC = TextEditingController();
  final tanggalC = TextEditingController();

  @override
  void initState() {
    super.initState();
    load();
  }

  // ================= LOAD DATA =================
Future<void> load() async {
  final data = await ApiService.getJadwalApi();

  print("=== DATA DARI API ===");
  print(data);

  setState(() {
    _list.clear();

    for (var e in data as List) {
      print(e);

      _list.add({
        "id": e["id"],
        "judul": e["judul"],
        "waktu": e["waktu"],
        "tanggal": e["tanggal"] ?? "-",
        "done": false,
      });
    }
  });
}

void delete(int index) async {
  final id = _list[index]["id"];

  try {
    await ApiService.deleteJadwalApi(id);
    await NotificationService.cancelNotification(id);

    setState(() {
      _list.removeAt(index);
    });

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Icon(
            Icons.delete_forever,
            color: Colors.red,
            size: 60,
          ),
          content: const Text(
            "Jadwal berhasil dihapus",
            textAlign: TextAlign.center,
          ),
          actions: [
            Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text("OK"),
              ),
            ),
          ],
        );
      },
    );

  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Gagal: $e"),
        backgroundColor: Colors.red,
      ),
    );
  }
}
  // ================= ADD =================
  void add() {
    judulC.clear();
    waktuC.clear();
    tanggalC.clear();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return _formSheet(
          title: "Tambah Jadwal",
          onSave: () async {
  try {
    await ApiService.tambahJadwalApi(
      judul: judulC.text,
      waktu: waktuC.text,
      tanggal: tanggalC.text,
    );

    print("Tanggal: ${tanggalC.text}");
    print("Jam: ${waktuC.text}");

final jadwal = DateFormat(
  "dd-MM-yyyy HH:mm",
).parse(
  "${tanggalC.text} ${waktuC.text}",
);

print("Tanggal input : ${tanggalC.text}");
print("Jam input     : ${waktuC.text}");
print("Jadwal        : $jadwal");
print("Sekarang      : ${DateTime.now()}");
print("Selisih       : ${jadwal.difference(DateTime.now()).inSeconds} detik");

await NotificationService.scheduleNotification(
  id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
  title: "Agenda Hari Ini",
  body: judulC.text,
  dateTime: jadwal,
);

    print("Notifikasi berhasil dijadwalkan");

    await load();

    Navigator.pop(context); // tutup form

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Icon(
            Icons.check_circle,
            color: Colors.green,
            size: 60,
          ),
          content: const Text(
            "Jadwal berhasil disimpan",
            textAlign: TextAlign.center,
          ),
          actions: [
            Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text("OK"),
              ),
            ),
          ],
        );
      },
    );

  } catch (e, s) {
  print("ERROR: $e");
  print(s);

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text("Gagal menyimpan: $e"),
      backgroundColor: Colors.red,
    ),
  );
}
},
        );
      },
    );
  }

  // ================= EDIT =================
void edit(int index) {
  final item = _list[index];

  judulC.text = item["judul"];
  waktuC.text = item["waktu"];
  tanggalC.text = item["tanggal"];

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) {
      return _formSheet(
        title: "Edit Jadwal",
        onSave: () async {
          try {
            await ApiService.updateJadwalApi(
              item["id"],
              judulC.text,
              waktuC.text,
              tanggalC.text,
            );

            await NotificationService.cancelNotification(item["id"]);

final jadwal = DateTime.parse(
  "${tanggalC.text} ${waktuC.text}:00",
);

await NotificationService.scheduleNotification(
  id: item["id"],
  title: "Pengingat MPASI",
  body: judulC.text,
  dateTime: jadwal,
);

            await load(); // refresh dari DB (WAJIB)

            Navigator.pop(context);
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("Gagal update: $e"),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
      );
    },
  );
}
  // ================= FORM =================
  Widget _formSheet({required String title, required Function() onSave}) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        top: 20,
        left: 20,
        right: 20,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          TextField(
            controller: judulC,
            decoration: _input("Judul kegiatan", Icons.event),
          ),

          const SizedBox(height: 10),

          TextField(
            controller: tanggalC,
            decoration: _input("Tanggal (2026-06-27)", Icons.calendar_today),
          ),

          const SizedBox(height: 10),

          TextField(
            controller: waktuC,
            decoration: _input("Jam (09:00)", Icons.schedule),
          ),

          const SizedBox(height: 15),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C9DCB),
                padding: const EdgeInsets.all(14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              onPressed: onSave,
              child: const Text("Simpan"),
            ),
          )
        ],
      ),
    );
  }

  InputDecoration _input(String hint, IconData icon) {
    return InputDecoration(
      prefixIcon: Icon(icon),
      hintText: hint,
      filled: true,
      fillColor: Colors.grey.shade100,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
    );
  }

  // ================= CARD =================
Widget card(Map<String, dynamic> item, int index) {
  final done = item["done"];

  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(24),
      color: Colors.white,
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.08),
          blurRadius: 25,
          offset: const Offset(0, 10),
        )
      ],
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // CHECK BUTTON BESAR
        GestureDetector(
          onTap: () {
            setState(() {
              item["done"] = !item["done"];
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done ? Colors.green : Colors.transparent,
              border: Border.all(
                color: done ? Colors.green : Colors.grey.shade400,
                width: 2,
              ),
            ),
            child: done
                ? const Icon(Icons.check,
                    color: Colors.white, size: 18)
                : null,
          ),
        ),

        const SizedBox(width: 14),

        // CONTENT
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item["judul"],
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  decoration:
                      done ? TextDecoration.lineThrough : null,
                ),
              ),

              const SizedBox(height: 8),

              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  "📅 ${item["tanggal"]}",
                  style: const TextStyle(fontSize: 12),
                ),
              ),

              const SizedBox(height: 6),

              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  "⏰ ${item["waktu"]}",
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        ),

        // ACTION BUTTON BESAR
        Column(
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue),
              onPressed: () => edit(index),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => delete(index),
            ),
          ],
        ),
      ],
    ),
  );
}
  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),

      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF6C9DCB),
        child: const Icon(Icons.add),
        onPressed: add,
      ),

      body: Column(
        children: [
          // HEADER
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 25),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF6C9DCB), Color(0xFF8BB8E8)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // 🔙 BACK BUTTON + TITLE
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),

                    const SizedBox(width: 5),

                    const Text(
                      "Jadwal Kamu",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 5),

                const Text(
                  "Kelola aktivitas harian dengan lebih teratur",
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // LIST
          Expanded(
            child: _list.isEmpty
                ? const Center(
                    child: Text(
                      "Belum ada jadwal",
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    itemCount: _list.length,
                    itemBuilder: (context, index) {
                      return card(_list[index], index);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}