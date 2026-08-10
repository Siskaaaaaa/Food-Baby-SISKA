import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:rekomendasimpasi/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

    print("===== WIDGET.DATA =====");
    print(widget.data);

    loadSavedData();
  }

  // ============================================================
  // LOAD CHECKBOX
  // ============================================================

  Future<void> loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();

    final saved = prefs.getString('rekap_bahan_mpasi');

    // Reset checkbox
    checkedItems.clear();

    for (final e in widget.data) {
      final bahan = e['bahan'];

      if (bahan is List) {
        for (final item in bahan) {
          checkedItems[item.toString()] = false;
        }
      }
    }

    // Load checkbox tersimpan
    if (saved != null && saved.isNotEmpty) {
      try {
        final Map<String, dynamic> decoded = jsonDecode(saved);

        decoded.forEach((key, value) {
          checkedItems[key] = value == true;
        });
      } catch (e) {
        print("ERROR LOAD CHECKBOX = $e");
      }
    }

    if (!mounted) return;

    setState(() {});
  }

  // ============================================================
  // SAVE CHECKBOX
  // ============================================================

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      'rekap_bahan_mpasi',
      jsonEncode(checkedItems),
    );
  }

  // ============================================================
  // FORMAT TANGGAL
  // ============================================================

  String formatTanggal(dynamic raw) {
    if (raw == null || raw.toString().trim().isEmpty) {
      return "Tanggal tidak tersedia";
    }

    try {
      final date = DateTime.parse(raw.toString());

      return DateFormat(
        'dd MMM yyyy • HH:mm',
        'id_ID',
      ).format(date);
    } catch (e) {
      print("ERROR FORMAT TANGGAL = $e");

      return "Tanggal tidak valid";
    }
  }

  // ============================================================
  // DELETE DARI SERVER
  // ============================================================

  Future<void> deleteItemFromServer(int id) async {
    final url = Uri.parse(
      "${ApiService.baseUrl}/delete-rekap-mpasi/$id",
    );

    print("=================================");
    print("DELETE REKAP MPASI");
    print("ID = $id");
    print("URL = $url");

    final response = await http.delete(
      url,
      headers: {
        "Accept": "application/json",
      },
    );

    print("STATUS = ${response.statusCode}");
    print("RESPONSE = ${response.body}");
    print("=================================");

    if (response.statusCode != 200) {
      throw Exception(
        "Gagal menghapus data (${response.statusCode})",
      );
    }
  }

  // ============================================================
  // HAPUS CHECKBOX BAHAN
  // ============================================================

  void removeCheckboxForItem(Map<String, dynamic> item) {
    final bahan = item['bahan'];

    if (bahan is List) {
      for (final b in bahan) {
        checkedItems.remove(b.toString());
      }
    }
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF91B4D0),

      // ========================================================
      // APP BAR
      // ========================================================

      appBar: AppBar(
        title: const Text(
          "Rekap Bahan MPASI",
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,

        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),

            onPressed: () async {
              setState(() {
                checkedItems.updateAll(
                  (key, value) => false,
                );
              });

              await saveData();
            },
          ),
        ],
      ),

      // ========================================================
      // BODY
      // ========================================================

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

            // ==================================================
            // STATISTIK
            // ==================================================

            Padding(
              padding: const EdgeInsets.all(12),

              child: Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,

                children: [
                  Text(
                    "Total Hari: ${widget.data.length}",

                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Text(
                    "Tercentang: "
                    "${checkedItems.values.where((e) => e).length}",

                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const Divider(),

            // ==================================================
            // LIST
            // ==================================================

            Expanded(
              child: widget.data.isEmpty
                  ? const Center(
                      child: Text(
                        "Belum ada rekap MPASI",
                        style: TextStyle(
                          color: Colors.grey,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),

                      itemCount: widget.data.length,

                      itemBuilder: (context, index) {
                        final e = widget.data[index];

                        // ==================================================
                        // DEBUG
                        // ==================================================

                        print("=================================");
                        print("INDEX = $index");
                        print("ITEM = $e");
                        print("ID = ${e['id']}");
                        print(
                          "CREATED_AT RAW = ${e['created_at']}",
                        );
                        print(
                          "CREATED_AT CAMEL = ${e['createdAt']}",
                        );
                        print("=================================");

                        // ==================================================
                        // ID
                        // ==================================================

                        final dynamic idRaw = e['id'];

                        int? id;

                        if (idRaw != null) {
                          id = int.tryParse(
                            idRaw.toString(),
                          );
                        }

                        // ==================================================
                        // CREATED AT
                        // ==================================================

                        final createdAt = formatTanggal(
                          e['created_at'],
                        );

                        // ==================================================
                        // BAHAN
                        // ==================================================

                        final List bahan =
                            e['bahan'] is List
                                ? e['bahan'] as List
                                : [];

                        // ==================================================
                        // CARD
                        // ==================================================

                        return Container(
                          margin: const EdgeInsets.only(
                            bottom: 14,
                          ),

                          padding: const EdgeInsets.all(12),

                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F7FA),

                            borderRadius:
                                BorderRadius.circular(12),

                            boxShadow: [
                              BoxShadow(
                                color: Colors.black
                                    .withOpacity(0.05),

                                blurRadius: 5,

                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),

                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,

                            children: [
                              // ============================================
                              // HEADER
                              // ============================================

                              Row(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,

                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,

                                      children: [
                                        Text(
                                          "Hari ke-${e['hari']} - "
                                          "${e['menu']}",

                                          style:
                                              const TextStyle(
                                            fontWeight:
                                                FontWeight.bold,

                                            fontSize: 15,
                                          ),
                                        ),

                                        const SizedBox(
                                          height: 4,
                                        ),

                                        Text(
                                          "📅 $createdAt",

                                          style:
                                              const TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                          ),
                                        ),

                                        // DEBUG ID
                                        if (id != null)
                                          Text(
                                            "ID: $id",

                                            style:
                                                const TextStyle(
                                              fontSize: 10,
                                              color: Colors.grey,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),

                                  // ========================================
                                  // DELETE
                                  // ========================================

                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: Colors.red,
                                    ),

                                    onPressed: () async {
                                      // ==================================
                                      // CEK ID
                                      // ==================================

                                      if (id == null) {
                                        ScaffoldMessenger
                                            .of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              "ID data tidak ditemukan.",
                                            ),
                                          ),
                                        );

                                        print(
                                          "DELETE GAGAL: ID NULL",
                                        );

                                        return;
                                      }

                                      // ==================================
                                      // KONFIRMASI
                                      // ==================================

                                      final confirm =
                                          await showDialog<bool>(
                                        context: context,

                                        builder: (context) {
                                          return AlertDialog(
                                            title: const Text(
                                              "Hapus Data?",
                                            ),

                                            content: Text(
                                              "Apakah kamu yakin "
                                              "ingin menghapus "
                                              "rekap MPASI ini?",
                                            ),

                                            actions: [
                                              TextButton(
                                                onPressed: () {
                                                  Navigator.pop(
                                                    context,
                                                    false,
                                                  );
                                                },

                                                child:
                                                    const Text(
                                                  "Batal",
                                                ),
                                              ),

                                              ElevatedButton(
                                                onPressed: () {
                                                  Navigator.pop(
                                                    context,
                                                    true,
                                                  );
                                                },

                                                child:
                                                    const Text(
                                                  "Hapus",
                                                ),
                                              ),
                                            ],
                                          );
                                        },
                                      );

                                      if (confirm != true) {
                                        return;
                                      }

                                      // ==================================
                                      // DELETE SERVER
                                      // ==================================

                                      try {
                                        await deleteItemFromServer(
                                          id!,
                                        );

                                        if (!mounted) {
                                          return;
                                        }

                                        setState(() {
                                          removeCheckboxForItem(
                                            e,
                                          );

                                          widget.data.removeAt(
                                            index,
                                          );
                                        });

                                        await saveData();

                                        if (!mounted) {
                                          return;
                                        }

                                        ScaffoldMessenger
                                            .of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              "Data berhasil dihapus",
                                            ),
                                          ),
                                        );
                                      } catch (error) {
                                        if (!mounted) {
                                          return;
                                        }

                                        ScaffoldMessenger
                                            .of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              "Gagal menghapus: "
                                              "$error",
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                ],
                              ),

                              const SizedBox(height: 10),

                              // ============================================
                              // BAHAN
                              // ============================================

                              Column(
                                children: bahan.map((b) {
                                  final item =
                                      b.toString();

                                  return CheckboxListTile(
                                    value:
                                        checkedItems[item] ??
                                            false,

                                    onChanged:
                                        (value) async {
                                      setState(() {
                                        checkedItems[item] =
                                            value ?? false;
                                      });

                                      await saveData();
                                    },

                                    title: Text(item),

                                    controlAffinity:
                                        ListTileControlAffinity
                                            .leading,

                                    activeColor:
                                        const Color(
                                      0xFF91B4D0,
                                    ),

                                    dense: true,

                                    contentPadding:
                                        EdgeInsets.zero,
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