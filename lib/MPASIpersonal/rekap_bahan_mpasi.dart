import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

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
  }

  // ================= LOAD DATA =================
  Future<void> loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('rekap_bahan_mpasi');

    // init default semua false
    for (var e in widget.data) {
      List<String> items = (e['bahan'] as List<String>);
      for (var item in items) {
        checkedItems[item] = false;
      }
    }

    // kalau ada data tersimpan
    if (saved != null) {
      final Map<String, dynamic> decoded = jsonDecode(saved);

      decoded.forEach((key, value) {
        checkedItems[key] = value;
      });
    }

    setState(() {});
  }

  // ================= SAVE DATA =================
  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('rekap_bahan_mpasi', jsonEncode(checkedItems));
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

            // ================= SUMMARY =================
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

            // ================= LIST =================
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: widget.data.length,
                itemBuilder: (context, index) {
                  final e = widget.data[index];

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
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                "Hari ke-${e['hari']} - ${e['menu']}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ),

                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {},
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        Column(
                          children: (e['bahan'] as List<String>).map((b) {
                            return CheckboxListTile(
                              value: checkedItems[b] ?? false,
                              onChanged: (val) async {
                                setState(() {
                                  checkedItems[b] = val!;
                                });

                                await saveData();
                              },
                              title: Text(b),
                              controlAffinity: ListTileControlAffinity.leading,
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