import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class GrafikPertumbuhanPage extends StatelessWidget {
  final String namaBayi;
  final double beratBadan;
  final int usiaBulan;
  final String statusGizi;
  final String zScore;
  final String keterangan;
  final List<FlSpot> dataHistoris;
  final dynamic bayiId;

  const GrafikPertumbuhanPage({
    super.key,
    required this.namaBayi,
    required this.beratBadan,
    required this.usiaBulan,
    required this.statusGizi,
    required this.zScore,
    required this.keterangan,
    this.dataHistoris = const [],
    this.bayiId,
  });

  @override
  Widget build(BuildContext context) {
    const Color primaryBlue = Color(0xFF6C9DCB);

    final List<FlSpot> displayData = dataHistoris.isEmpty
        ? [FlSpot(usiaBulan.toDouble(), beratBadan)]
        : dataHistoris;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text("Pertumbuhan $namaBayi (0-5 Thn)"),
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildInfoCard(),

            const SizedBox(height: 25),

            // =======================
            // GRAFIK WHO 0-60 BULAN
            // =======================
            Container(
              height: 420,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                children: [
                  const Text(
                    "Kurva Pertumbuhan WHO (0-60 Bulan)",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),

                  Expanded(
                    child: LineChart(
                      LineChartData(
                        minX: 0,
                        maxX: 60,
                        minY: 0,
                        maxY: 25,

                        gridData: const FlGridData(show: true),
                        borderData: FlBorderData(show: true),

                        titlesData: FlTitlesData(
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              interval: 12,
                              getTitlesWidget: (value, meta) {
                                return Text("${value.toInt()} bln",
                                    style: const TextStyle(fontSize: 10));
                              },
                            ),
                          ),
                          leftTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: true),
                          ),
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                        ),

                        lineBarsData: [

                          // =======================
                          // WHO -3 SD
                          // =======================
                          LineChartBarData(
                            spots: const [
                              FlSpot(0, 2.0),
                              FlSpot(12, 6.0),
                              FlSpot(24, 8.0),
                              FlSpot(36, 9.5),
                              FlSpot(48, 10.5),
                              FlSpot(60, 11.5),
                            ],
                            color: Colors.red,
                            barWidth: 1.5,
                            dashArray: [6, 4],
                            dotData: const FlDotData(show: false),
                          ),

                          // =======================
                          // WHO -2 SD
                          // =======================
                          LineChartBarData(
                            spots: const [
                              FlSpot(0, 2.5),
                              FlSpot(12, 7.5),
                              FlSpot(24, 10.0),
                              FlSpot(36, 11.5),
                              FlSpot(48, 12.8),
                              FlSpot(60, 14.0),
                            ],
                            color: Colors.orange,
                            barWidth: 1.5,
                            dashArray: [6, 4],
                            dotData: const FlDotData(show: false),
                          ),

                          // =======================
                          // WHO MEDIAN (0)
                          // =======================
                          LineChartBarData(
                            spots: const [
                              FlSpot(0, 3.3),
                              FlSpot(12, 9.5),
                              FlSpot(24, 12.2),
                              FlSpot(36, 14.3),
                              FlSpot(48, 16.1),
                              FlSpot(60, 18.0),
                            ],
                            color: Colors.grey,
                            barWidth: 2,
                            dotData: const FlDotData(show: false),
                          ),

                          // =======================
                          // WHO +2 SD
                          // =======================
                          LineChartBarData(
                            spots: const [
                              FlSpot(0, 4.3),
                              FlSpot(12, 11.5),
                              FlSpot(24, 14.5),
                              FlSpot(36, 17.0),
                              FlSpot(48, 19.0),
                              FlSpot(60, 21.0),
                            ],
                            color: Colors.green,
                            barWidth: 1.5,
                            dashArray: [6, 4],
                            dotData: const FlDotData(show: false),
                          ),

                          // =======================
                          // DATA ANAK
                          // =======================
                          LineChartBarData(
                            spots: displayData,
                            isCurved: true,
                            color: Colors.blue,
                            barWidth: 4,
                            dotData: const FlDotData(show: true),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            _buildEdukasiCard(statusGizi),
          ],
        ),
      ),
    );
  }

  // =======================
  // INFO CARD
  // =======================
  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStat("Usia", "$usiaBulan bln"),
              _buildStat("BB", "$beratBadan kg"),
              _buildStat("Status", statusGizi),
            ],
          ),
          const SizedBox(height: 15),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              keterangan.isNotEmpty ? keterangan : "Tidak ada keterangan",
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStat(String label, String value) {
    return Column(
      children: [
        Text(label,
            style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Text(value,
            style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }

  // =======================
  // EDUKASI CARD
  // =======================
  Widget _buildEdukasiCard(String status) {
    final String saran = status.toLowerCase().contains("baik")
        ? "Pertumbuhan anak sesuai standar WHO. Lanjutkan pola makan sehat."
        : "Ada deviasi dari kurva WHO. Perhatikan asupan gizi dan konsultasi tenaga kesehatan jika perlu.";

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.lightbulb_outline, color: Colors.blue),
              SizedBox(width: 10),
              Text("Saran Kesehatan",
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 10),
          Text(saran),
        ],
      ),
    );
  }
}