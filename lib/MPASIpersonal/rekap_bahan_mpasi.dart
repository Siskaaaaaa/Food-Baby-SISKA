import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:rekomendasimpasi/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:intl/intl.dart';

class RekapBahanMPASI extends StatefulWidget {
  final List<Map<String, dynamic>> data;

  const RekapBahanMPASI({
    super.key,
    required this.data,
  });

  @override
  State<RekapBahanMPASI> createState() => _RekapBahanMPASIState();
}

class _RekapBahanMPASIState extends State<RekapBahanMPASI> {
  Map<String, bool> checkedItems = {};

  @override
  void initState() {
    super.initState();
    loadSavedData();

      print("===== WIDGET.DATA =====");
      print(widget.data);

      loadSavedData();
  }
  

  Future<void> loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('rekap_bahan_mpasi');

    for (var e in widget.data) {
      final List items = (e['bahan'] ?? []) as List;
      for (var item in items) {
        checkedItems[item.toString()] = false;
      }
    }

    if (saved != null) {
      final Map<String, dynamic> decoded = jsonDecode(saved);
      decoded.forEach((key, value) {
        checkedItems[key] = value;
      });
    }

    setState(() {});
  }

  void deleteItem(int index) async {
  setState(() {
    final item = widget.data[index];

    // hapus semua checkbox terkait bahan di item ini
    final List items = (item['bahan'] ?? []) as List;
    for (var b in items) {
      checkedItems.remove(b.toString());
    }

    widget.data.removeAt(index);
  });

  await saveData();
}

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('rekap_bahan_mpasi', jsonEncode(checkedItems));
  }

String formatTanggal(dynamic raw) {
  if (raw == null || raw.toString().isEmpty) {
    return "Tanggal tidak tersedia";
  }

  try {
    final date = DateTime.parse(raw.toString());
    return DateFormat('dd MMM yyyy • HH:mm').format(date);
  } catch (e) {
    return "Tanggal tidak valid";
  }
}

Future<void> deleteItemFromServer(int id) async {
  final url = Uri.parse("${ApiService.baseUrl}/delete-rekap-mpasi/$id");

  final response = await http.delete(url);

  if (response.statusCode == 200) {
    return;
  } else {
    throw Exception("Gagal menghapus data");
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF91B4D0),

      appBar: AppBar(
        title: const Text("Rekap Bahan MPASI"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () async {
              setState(() {
                checkedItems.updateAll((key, value) => false);
              });
              await saveData();
            },
          )
        ],
      ),

      body: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),

        child: Column(
          children: [
            const SizedBox(height: 10),

            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Total Hari: ${widget.data.length}",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "Tercentang: ${checkedItems.values.where((e) => e).length}",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),

            const Divider(),

            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: widget.data.length,
                itemBuilder: (context, index) {
                  final e = widget.data[index];

                   print("=================================");
                    print("ITEM = $e");
                    print("ID = ${e['id']}");
                    print("CREATED_AT RAW = ${e['created_at']}");
                    print("CREATED_AT CAMEL = ${e['createdAt']}");

                    final createdAt = formatTanggal(
                      e['created_at'] ?? DateTime.now().toIso8601String(),
                    );


                  return Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F7FA),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Hari ke-${e['hari']} - ${e['menu']}",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "📅 $createdAt",
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                            final item = widget.data[index];

                            final idRaw = item['id'];

                            if (idRaw == null || idRaw.toString().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("ID kosong / tidak valid")),
                              );
                              return;
                            }

                            final int id = int.parse(idRaw.toString());

                                try {
                                  await deleteItemFromServer(id);

                                  setState(() {
                                    widget.data.removeAt(index);
                                  });

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text("Data berhasil dihapus")),
                                  );
                                } catch (e) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text("Gagal hapus: $e")),
                                  );
                                }
                              },
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        Column(
                          children: (e['bahan'] as List? ?? [])
                              .map((b) {
                            final item = b.toString();

                            return CheckboxListTile(
                              value: checkedItems[item] ?? false,
                              onChanged: (val) async {
                                setState(() {
                                  checkedItems[item] = val!;
                                });

                                await saveData();
                              },
                              title: Text(item),
                              controlAffinity:
                                  ListTileControlAffinity.leading,
                              activeColor: const Color(0xFF91B4D0),
                              dense: true,
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}