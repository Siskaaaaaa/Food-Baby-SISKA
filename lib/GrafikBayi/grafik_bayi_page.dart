import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:rekomendasimpasi/GrafikBayi/bayi_model.dart';
import 'package:rekomendasimpasi/services/api_service.dart';
import 'grafik_model.dart';

class GrafikBayiPage extends StatefulWidget {
  final int userId;

const GrafikBayiPage({
  super.key,
  required this.userId,
});

  @override
  State<GrafikBayiPage> createState() => _GrafikBayiPageState();
}

class _GrafikBayiPageState extends State<GrafikBayiPage> {
  Future<List<GrafikModel>>? futureGrafik;

  @override
  void initState() {
    super.initState();
    loadBayi();
  }

  final List<FlSpot> whoMinus2 = const [
    FlSpot(0, 2.5),
    FlSpot(12, 7.5),
    FlSpot(24, 10.0),
    FlSpot(36, 11.5),
    FlSpot(48, 12.8),
    FlSpot(60, 14.0),
  ];

  final List<FlSpot> whoMedian = const [
    FlSpot(0, 3.3),
    FlSpot(12, 9.5),
    FlSpot(24, 12.2),
    FlSpot(36, 14.3),
    FlSpot(48, 16.1),
    FlSpot(60, 18.0),
  ];

  final List<FlSpot> whoPlus2 = const [
    FlSpot(0, 4.3),
    FlSpot(12, 11.5),
    FlSpot(24, 14.5),
    FlSpot(36, 17.0),
    FlSpot(48, 19.0),
    FlSpot(60, 21.0),
  ];


  List<BayiModel> daftarBayi = [];

  BayiModel? bayiDipilih;


Future<void> loadBayi() async {
  daftarBayi = await ApiService.fetchBayi(widget.userId);

  print("Jumlah bayi = ${daftarBayi.length}");

  if (daftarBayi.isNotEmpty) {
    bayiDipilih = daftarBayi.first;

    print("ID bayi = ${bayiDipilih!.id}");

    futureGrafik = ApiService.fetchGrafikByBayi(bayiDipilih!.id);

    setState(() {});
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text("Grafik Pertumbuhan Balita"),
        backgroundColor: const Color(0xFF6C9DCB),
      ),
      body: FutureBuilder<List<GrafikModel>>(
        future: futureGrafik,
        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Belum ada data"));
          }

          final data = snapshot.data!;
          data.sort((a, b) => a.usia.compareTo(b.usia));

          final userSpots = data
              .where((e) => e.berat > 0)
              .map((e) => FlSpot(e.usia.toDouble(), e.berat.toDouble()))
              .toList();

          final last = data.last;

          final bool isStunting =
              last.status.toLowerCase().contains("buruk") ||
              last.status.toLowerCase().contains("stunting");

          final bool isNormal =
              last.status.toLowerCase().contains("baik");

          final Color pointColor =
              isStunting ? Colors.red : (isNormal ? Colors.green : Colors.orange);

          double maxY = [
                ...whoPlus2.map((e) => e.y),
                ...data.map((e) => e.berat),
              ].reduce((a, b) => a > b ? a : b) +
              3;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [

                Container(
  padding: const EdgeInsets.symmetric(horizontal: 12),
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(12),
  ),
  child: DropdownButtonHideUnderline(
    child: DropdownButton<BayiModel>(
      value: bayiDipilih,
      isExpanded: true,
      hint: const Text("Pilih Bayi"),
      items: daftarBayi.map((bayi) {
        return DropdownMenuItem(
          value: bayi,
          child: Text(bayi.nama),
        );
      }).toList(),
onChanged: (value) {
  if (value == null) return;

  setState(() {
    bayiDipilih = value;
    futureGrafik = ApiService.fetchGrafikByBayi(value.id);
  });
},
    ),
  ),
),

const SizedBox(height: 20),

                // INFO
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Text(
                        "Status: ${last.status}",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: pointColor,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text("Usia: ${last.usia} bulan | BB: ${last.berat} kg"),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // GRAFIK
                Container(
                  height: 450,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: LineChart(
                    LineChartData(
                      minX: 0,
                      maxX: 60,
                      minY: 0,
                      maxY: maxY,

                      gridData: const FlGridData(show: true),
                      borderData: FlBorderData(show: true),

                      titlesData: FlTitlesData(

                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: 12,
                            getTitlesWidget: (value, meta) {
                              return Text(
                                "${value.toInt()} bln",
                                style: const TextStyle(fontSize: 10),
                              );
                            },
                          ),
                        ),

                        leftTitles: const AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                          ),
                        ),

                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: false,
                          ),
                        ),

                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: false,
                          ),
                        ),
                      ),

                      lineBarsData: [

                        // WHO +2 SD
                        LineChartBarData(
                          spots: whoPlus2,
                          color: Colors.green,
                          barWidth: 1.5,
                          dotData: const FlDotData(show: false),
                        ),

                        // WHO MEDIAN AREA
                        LineChartBarData(
                          spots: whoMedian,
                          color: Colors.transparent,
                          barWidth: 0,
                          belowBarData: BarAreaData(
                            show: true,
                            color: Colors.green.withOpacity(0.1),
                          ),
                          dotData: const FlDotData(show: false),
                        ),

                        // WHO -2 AREA
                        LineChartBarData(
                          spots: whoMinus2,
                          color: Colors.transparent,
                          barWidth: 0,
                          belowBarData: BarAreaData(
                            show: true,
                            color: Colors.orange.withOpacity(0.15),
                          ),
                          dotData: const FlDotData(show: false),
                        ),

                        // DATA ANAK
                        LineChartBarData(
                          spots: userSpots,
                          isCurved: true,
                          color: Colors.blue,
                          barWidth: 4,
                          dotData: const FlDotData(show: true),
                        ),

                        // LAST POINT
                        if (userSpots.isNotEmpty)
                          LineChartBarData(
                            spots: [userSpots.last],
                            color: pointColor,
                            barWidth: 0,
                            dotData: FlDotData(
                              show: true,
                              getDotPainter: (spot, percent, barData, index) {
                                return FlDotCirclePainter(
                                  radius: 7,
                                  color: pointColor,
                                  strokeWidth: 2,
                                  strokeColor: Colors.white,
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // STATUS
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: pointColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    isStunting
                        ? "⚠ Kami melihat si kecil membutuhkan perhatian lebih pada tumbuh kembangnya. Yuk kita perbaiki bersama, Bunda 🤍"
                        : "✔ Tumbuh kembang si kecil berjalan baik. Bunda sudah melakukan hal yang tepat 🤍",
                    style: TextStyle(color: pointColor),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}