import 'package:flutter/material.dart';
import 'package:rekomendasimpasi/services/api_service.dart';

class RiwayatPertumbuhanPage extends StatefulWidget {
  final int bayiId;
  final String namaBayi;

  const RiwayatPertumbuhanPage({
    super.key,
    required this.bayiId,
    required this.namaBayi,
  });

  @override
  State<RiwayatPertumbuhanPage> createState() =>
      _RiwayatPertumbuhanPageState();
}

class _RiwayatPertumbuhanPageState
    extends State<RiwayatPertumbuhanPage> {
  List data = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final result = await ApiService.getRiwayatPertumbuhan(
      widget.bayiId,
    );

    setState(() {
      data = result;
      isLoading = false;
    });
  }

  String formatTanggal(String tanggal) {
    try {
      final dateTime = DateTime.parse(tanggal);

      return "${dateTime.day.toString().padLeft(2, '0')}/"
          "${dateTime.month.toString().padLeft(2, '0')}/"
          "${dateTime.year} "
          "${dateTime.hour.toString().padLeft(2, '0')}:"
          "${dateTime.minute.toString().padLeft(2, '0')}";
    } catch (e) {
      return tanggal;
    }
  }

  Widget buildInfoRow(
    String label,
    String value,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 4,
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: const Color(0xFF6C9DCB),
          ),
          const SizedBox(width: 8),
          Text(
            "$label : ",
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  Widget buildRiwayatCard(Map item) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.calendar_month,
                  color: Color(0xFF6C9DCB),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    formatTanggal(
                      item['tanggal'].toString(),
                    ),
                    style: const TextStyle(
                      fontWeight:
                          FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            const Divider(),

            buildInfoRow(
              "Usia",
              "${item['usia_bulan']} bulan",
              Icons.child_care,
            ),

            buildInfoRow(
              "Berat",
              "${item['berat_kg']} kg",
              Icons.monitor_weight,
            ),

            buildInfoRow(
              "Tinggi",
              "${item['tinggi_cm']} cm",
              Icons.height,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(
        0xffF5F7FA,
      ),
      appBar: AppBar(
        elevation: 0,
        backgroundColor:
            const Color(0xFF6C9DCB),
        title: Text(
          "Riwayat ${widget.namaBayi}",
          style: const TextStyle(
            color: Colors.white,
            fontWeight:
                FontWeight.bold,
          ),
        ),
      ),
      body: isLoading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : data.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.history,
                        size: 80,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 12),
                      Text(
                        "Belum ada riwayat pertumbuhan",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight:
                              FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: loadData,
                  child: ListView(
                    padding:
                        const EdgeInsets.all(16),
                    children: [
                      Container(
                        padding:
                            const EdgeInsets.all(
                          16,
                        ),
                        decoration:
                            BoxDecoration(
                          color: const Color(
                            0xFF6C9DCB,
                          ),
                          borderRadius:
                              BorderRadius
                                  .circular(
                            16,
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons
                                  .insights,
                              color:
                                  Colors.white,
                              size: 30,
                            ),
                            const SizedBox(
                              width: 12,
                            ),
                            Expanded(
                              child: Text(
                                "Total Riwayat: ${data.length}",
                                style:
                                    const TextStyle(
                                  color:
                                      Colors
                                          .white,
                                  fontWeight:
                                      FontWeight
                                          .bold,
                                  fontSize:
                                      16,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(
                        height: 16,
                      ),

                      ...data.map(
                        (item) =>
                            buildRiwayatCard(
                          item,
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}