import 'package:flutter/material.dart';
import 'package:rekomendasimpasi/services/api_service.dart';

class MonitoringBayiPage extends StatefulWidget {
  const MonitoringBayiPage({super.key});

  @override
  State<MonitoringBayiPage> createState() => _MonitoringBayiPageState();
}

class _MonitoringBayiPageState extends State<MonitoringBayiPage> {
  final Color primaryColor = const Color(0xFF2563EB);
  final Color scaffoldBg = const Color(0xFFF8FAFC);
  final Color textPrimary = const Color(0xFF0F172A);
  final Color textSecondary = const Color(0xFF64748B);

  late Future<List<dynamic>> futureMonitoring;

  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    futureMonitoring = ApiService.getMonitoringBayiAdmin();
  }

  Future<void> _refreshData() async {
    setState(() {
      futureMonitoring = ApiService.getMonitoringBayiAdmin();
    });

    await futureMonitoring;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBg,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,

        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: textPrimary,
            size: 20,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),

        title: Text(
          'Monitoring Bayi',
          style: TextStyle(
            color: textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),

        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: Icon(
              Icons.refresh_rounded,
              color: primaryColor,
            ),
            onPressed: _refreshData,
          ),
          const SizedBox(width: 8),
        ],

        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: Colors.grey.shade200,
          ),
        ),
      ),

      body: FutureBuilder<List<dynamic>>(
        future: futureMonitoring,

        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildLoading();
          }

          if (snapshot.hasError) {
            return _buildError(snapshot.error.toString());
          }

          final data = snapshot.data ?? [];

          debugPrint('======================================');
          debugPrint('MONITORING BAYI FLUTTER');
          debugPrint('Jumlah data: ${data.length}');
          debugPrint('Data: $data');
          debugPrint('======================================');

          if (data.isEmpty) {
            return _buildEmpty();
          }

          return _buildContent(data);
        },
      ),
    );
  }

  // ============================================================
  // CONTENT
  // ============================================================

  Widget _buildContent(List<dynamic> data) {
    /*
     * DATA DARI API BERBENTUK:
     *
     * [
     *   {
     *     nama: ika,
     *     nama_orang_tua: siska,
     *     puskesmas: puskesmas pemaron,
     *     ...
     *   }
     * ]
     *
     * Jadi kita kelompokkan berdasarkan puskesmas.
     */

    final Map<String, List<dynamic>> groupedData = {};

    for (final item in data) {
      final namaPuskesmas =
          (item['puskesmas'] ?? 'Puskesmas Belum Ditentukan')
              .toString()
              .trim();

      if (!groupedData.containsKey(namaPuskesmas)) {
        groupedData[namaPuskesmas] = [];
      }

      groupedData[namaPuskesmas]!.add(item);
    }

    final List<Map<String, dynamic>> puskesmasList = [];

    groupedData.forEach((namaPuskesmas, bayiList) {
      puskesmasList.add({
        'puskesmas': namaPuskesmas,
        'bayi': bayiList,
      });
    });

    // SEARCH
    final filteredPuskesmas = puskesmasList.where((item) {
      final nama =
          item['puskesmas'].toString().toLowerCase();

      return nama.contains(
        searchQuery.toLowerCase(),
      );
    }).toList();

    final int totalBayi = data.length;

    return RefreshIndicator(
      onRefresh: _refreshData,

      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),

        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            // ==================================================
            // HEADER
            // ==================================================

            Text(
              'Pemantauan Pertumbuhan Bayi',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: textPrimary,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              'Pantau kondisi dan perkembangan bayi '
              'berdasarkan Puskesmas.',
              style: TextStyle(
                fontSize: 13,
                color: textSecondary,
                height: 1.4,
              ),
            ),

            const SizedBox(height: 20),

            // ==================================================
            // SEARCH
            // ==================================================

            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Colors.grey.shade200,
                ),
              ),

              child: TextField(
                onChanged: (value) {
                  setState(() {
                    searchQuery = value;
                  });
                },

                decoration: InputDecoration(
                  hintText: 'Cari nama Puskesmas...',

                  hintStyle: TextStyle(
                    color: textSecondary,
                    fontSize: 13,
                  ),

                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: primaryColor,
                  ),

                  suffixIcon: searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.clear_rounded,
                          ),
                          onPressed: () {
                            setState(() {
                              searchQuery = '';
                            });
                          },
                        )
                      : null,

                  border: InputBorder.none,

                  contentPadding:
                      const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 15,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ==================================================
            // SUMMARY
            // ==================================================

            Row(
              children: [
                _buildSummaryCard(
                  value: '${puskesmasList.length}',
                  label: 'Puskesmas',
                  icon: Icons.local_hospital_rounded,
                  color: primaryColor,
                ),

                const SizedBox(width: 12),

                _buildSummaryCard(
                  value: '$totalBayi',
                  label: 'Total Bayi',
                  icon: Icons.child_care_rounded,
                  color: Colors.teal,
                ),
              ],
            ),

            const SizedBox(height: 28),

            // ==================================================
            // TITLE
            // ==================================================

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,

              children: [
                Text(
                  'Daftar Puskesmas',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                ),

                Text(
                  '${filteredPuskesmas.length} Puskesmas',
                  style: TextStyle(
                    fontSize: 12,
                    color: textSecondary,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // ==================================================
            // LIST PUSKESMAS
            // ==================================================

            if (filteredPuskesmas.isEmpty)
              _buildSearchEmpty()
            else
              ...filteredPuskesmas.map(
                (puskesmas) => _buildPuskesmasCard(
                  context,
                  puskesmas,
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // SUMMARY CARD
  // ============================================================

  Widget _buildSummaryCard({
    required String value,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),

        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),

          border: Border.all(
            color: Colors.grey.shade200,
          ),
        ),

        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),

              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),

              child: Icon(
                icon,
                color: color,
                size: 22,
              ),
            ),

            const SizedBox(width: 12),

            Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // PUSKESMAS CARD
  // ============================================================

  Widget _buildPuskesmasCard(
    BuildContext context,
    dynamic puskesmas,
  ) {
    final String namaPuskesmas =
        puskesmas['puskesmas']?.toString() ?? '-';

    final List bayi =
        puskesmas['bayi'] is List
            ? puskesmas['bayi']
            : [];

    final int jumlahBayi = bayi.length;

    int normal = 0;
    int stunting = 0;
    int giziLebih = 0;

    for (final item in bayi) {
      final statusGizi =
          item['status_gizi']?.toString().toLowerCase() ?? '';

      final statusStunting =
          item['status_stunting']?.toString().toLowerCase() ?? '';

      if (statusGizi.contains('normal')) {
        normal++;
      }

      if (statusStunting.contains('stunting') ||
          statusStunting.contains('risiko')) {
        stunting++;
      }

      if (statusGizi.contains('lebih') ||
          statusGizi.contains('obesitas')) {
        giziLebih++;
      }
    }

    // Ambil nama ahli gizi dari data bayi pertama
    String ahliGizi = '-';

    if (bayi.isNotEmpty) {
      ahliGizi =
          bayi.first['nama_ahli_gizi']?.toString() ?? '-';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),

        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),

      child: Material(
        color: Colors.transparent,

        child: InkWell(
          borderRadius: BorderRadius.circular(18),

          onTap: () {
            Navigator.push(
              context,

              MaterialPageRoute(
                builder: (_) => DaftarBayiPage(
                  puskesmas: puskesmas,
                ),
              ),
            );
          },

          child: Padding(
            padding: const EdgeInsets.all(18),

            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,

                      decoration: BoxDecoration(
                        color:
                            primaryColor.withOpacity(0.1),
                        borderRadius:
                            BorderRadius.circular(15),
                      ),

                      child: Icon(
                        Icons.local_hospital_rounded,
                        color: primaryColor,
                        size: 27,
                      ),
                    ),

                    const SizedBox(width: 14),

                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,

                        children: [
                          Text(
                            namaPuskesmas,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight:
                                  FontWeight.bold,
                              color: textPrimary,
                            ),
                          ),

                          const SizedBox(height: 5),

                          Row(
                            children: [
                              Icon(
                                Icons
                                    .medical_services_outlined,
                                size: 14,
                                color: textSecondary,
                              ),

                              const SizedBox(width: 5),

                              Expanded(
                                child: Text(
                                  ahliGizi == '-'
                                      ? '$jumlahBayi Bayi Terdaftar'
                                      : 'Ahli Gizi: $ahliGizi',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color:
                                        textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                      color: Colors.grey.shade400,
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                Divider(
                  height: 1,
                  color: Colors.grey.shade200,
                ),

                const SizedBox(height: 16),

                Row(
                  children: [
                    _buildPuskesmasStat(
                      '$jumlahBayi',
                      'Bayi',
                      Colors.blue,
                    ),

                    _buildPuskesmasStat(
                      '$normal',
                      'Normal',
                      Colors.green,
                    ),

                    _buildPuskesmasStat(
                      '$stunting',
                      'Stunting',
                      Colors.orange,
                    ),

                    _buildPuskesmasStat(
                      '$giziLebih',
                      'Gizi Lebih',
                      Colors.redAccent,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // STAT PUSKESMAS
  // ============================================================

  Widget _buildPuskesmasStat(
    String value,
    String label,
    Color color,
  ) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),

          const SizedBox(height: 3),

          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // LOADING
  // ============================================================

  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisAlignment:
            MainAxisAlignment.center,

        children: [
          CircularProgressIndicator(
            color: primaryColor,
          ),

          const SizedBox(height: 14),

          Text(
            'Memuat data monitoring...',
            style: TextStyle(
              color: textSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ERROR
  // ============================================================

  Widget _buildError(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),

        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,

          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 55,
              color: Colors.redAccent,
            ),

            const SizedBox(height: 15),

            Text(
              'Gagal Memuat Data',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: textPrimary,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                color: textSecondary,
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  futureMonitoring =
                      ApiService.getMonitoringBayiAdmin();
                });
              },

              icon: const Icon(
                Icons.refresh_rounded,
              ),

              label: const Text(
                'Coba Lagi',
              ),

              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,

                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),

                shape:
                    RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // EMPTY
  // ============================================================

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),

        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,

          children: [
            Icon(
              Icons.child_friendly_rounded,
              size: 60,
              color: Colors.grey.shade400,
            ),

            const SizedBox(height: 15),

            Text(
              'Belum Ada Data Monitoring',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: textPrimary,
              ),
            ),

            const SizedBox(height: 7),

            Text(
              'Belum terdapat data bayi '
              'yang dapat ditampilkan.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // SEARCH EMPTY
  // ============================================================

  Widget _buildSearchEmpty() {
    return Container(
      width: double.infinity,

      padding:
          const EdgeInsets.symmetric(
        vertical: 50,
      ),

      child: Column(
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 45,
            color: Colors.grey.shade400,
          ),

          const SizedBox(height: 12),

          Text(
            'Puskesmas tidak ditemukan',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

// ==================================================================
// DAFTAR BAYI
// ==================================================================

class DaftarBayiPage extends StatelessWidget {
  final dynamic puskesmas;

  const DaftarBayiPage({
    super.key,
    required this.puskesmas,
  });

  final Color primaryColor =
      const Color(0xFF2563EB);

  final Color scaffoldBg =
      const Color(0xFFF8FAFC);

  final Color textPrimary =
      const Color(0xFF0F172A);

  final Color textSecondary =
      const Color(0xFF64748B);

  @override
  Widget build(BuildContext context) {
    final List bayi =
        puskesmas['bayi'] is List
            ? puskesmas['bayi']
            : [];

    final String namaPuskesmas =
        puskesmas['puskesmas']?.toString() ?? '-';

    return Scaffold(
      backgroundColor: scaffoldBg,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,

        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: textPrimary,
            size: 20,
          ),

          onPressed: () {
            Navigator.pop(context);
          },
        ),

        title: Text(
          namaPuskesmas,
          style: TextStyle(
            color: textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),

        children: [
          // ======================================================
          // HEADER PUSKESMAS
          // ======================================================

          Container(
            padding: const EdgeInsets.all(18),

            decoration: BoxDecoration(
              color: primaryColor,
              borderRadius:
                  BorderRadius.circular(18),
            ),

            child: Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.all(12),

                  decoration: BoxDecoration(
                    color: Colors.white
                        .withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),

                  child: const Icon(
                    Icons.local_hospital_rounded,
                    color: Colors.white,
                    size: 25,
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [
                      const Text(
                        'Monitoring Puskesmas',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        namaPuskesmas,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        '${bayi.length} bayi terdaftar',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ======================================================
          // TITLE
          // ======================================================

          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,

            children: [
              Text(
                'Daftar Bayi',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: textPrimary,
                ),
              ),

              Container(
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),

                decoration: BoxDecoration(
                  color:
                      primaryColor.withOpacity(0.1),
                  borderRadius:
                      BorderRadius.circular(8),
                ),

                child: Text(
                  '${bayi.length} Bayi',
                  style: TextStyle(
                    fontSize: 11,
                    color: primaryColor,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          if (bayi.isEmpty)
            _buildEmptyBayi()
          else
            ...bayi.map(
              (data) => _buildBayiCard(
                context,
                data,
              ),
            ),
        ],
      ),
    );
  }

  // ============================================================
  // EMPTY BAYI
  // ============================================================

  Widget _buildEmptyBayi() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(35),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),

        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),

      child: Column(
        children: [
          Icon(
            Icons.child_friendly_rounded,
            size: 50,
            color: Colors.grey.shade400,
          ),

          const SizedBox(height: 12),

          Text(
            'Belum ada data bayi',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // BAYI CARD
  // ============================================================

  Widget _buildBayiCard(
    BuildContext context,
    dynamic bayi,
  ) {
    final String statusGizi =
        bayi['status_gizi']?.toString() ?? '-';

    final Color statusColor =
        _statusColor(statusGizi);

    final String jenisKelamin =
        bayi['jenis_kelamin']?.toString() ?? '-';

    return Container(
      margin:
          const EdgeInsets.only(bottom: 14),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),

        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),

      child: Material(
        color: Colors.transparent,

        child: InkWell(
          borderRadius:
              BorderRadius.circular(18),

          onTap: () {
            Navigator.push(
              context,

              MaterialPageRoute(
                builder: (_) =>
                    DetailMonitoringBayiPage(
                  bayi: bayi,
                ),
              ),
            );
          },

          child: Padding(
            padding: const EdgeInsets.all(16),

            child: Row(
              children: [
                // FOTO / ICON
                Container(
                  width: 58,
                  height: 58,

                  decoration: BoxDecoration(
                    color:
                        primaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),

                  child: Icon(
                    jenisKelamin == 'P' ||
                            jenisKelamin
                                .toLowerCase()
                                .contains('perempuan')
                        ? Icons.face_3_rounded
                        : Icons.face_rounded,

                    color: primaryColor,
                    size: 31,
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [
                      Text(
                        bayi['nama']?.toString() ?? '-',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight:
                              FontWeight.bold,
                          color: textPrimary,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        '${bayi['usia_bulan'] ?? 0} bulan • '
                        '$jenisKelamin',
                        style: TextStyle(
                          fontSize: 11,
                          color: textSecondary,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Row(
                        children: [
                          _miniInfo(
                            'BB',
                            '${bayi['berat_kg'] ?? '-'} kg',
                          ),

                          const SizedBox(width: 12),

                          _miniInfo(
                            'TB',
                            '${bayi['tinggi_cm'] ?? '-'} cm',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.end,

                  children: [
                    Container(
                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),

                      decoration: BoxDecoration(
                        color: statusColor
                            .withOpacity(0.1),
                        borderRadius:
                            BorderRadius.circular(8),
                      ),

                      child: Text(
                        statusGizi,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 9,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    Icon(
                      Icons
                          .arrow_forward_ios_rounded,
                      size: 13,
                      color:
                          Colors.grey.shade400,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _miniInfo(
    String label,
    String value,
  ) {
    return Row(
      children: [
        Text(
          '$label ',
          style: TextStyle(
            fontSize: 10,
            color: textSecondary,
            fontWeight: FontWeight.bold,
          ),
        ),

        Text(
          value,
          style: TextStyle(
            fontSize: 10,
            color: textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Color _statusColor(String status) {
    final value = status.toLowerCase();

    if (value.contains('normal')) {
      return Colors.green;
    }

    if (value.contains('lebih') ||
        value.contains('obesitas')) {
      return Colors.orange;
    }

    if (value.contains('risiko')) {
      return Colors.orange;
    }

    if (value.contains('kurang') ||
        value.contains('buruk') ||
        value.contains('stunting')) {
      return Colors.red;
    }

    return primaryColor;
  }
}

// ==================================================================
// DETAIL MONITORING BAYI
// ==================================================================

class DetailMonitoringBayiPage
    extends StatelessWidget {
  final dynamic bayi;

  const DetailMonitoringBayiPage({
    super.key,
    required this.bayi,
  });

  final Color primaryColor =
      const Color(0xFF2563EB);

  final Color scaffoldBg =
      const Color(0xFFF8FAFC);

  final Color textPrimary =
      const Color(0xFF0F172A);

  final Color textSecondary =
      const Color(0xFF64748B);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBg,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,

        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: textPrimary,
            size: 20,
          ),

          onPressed: () {
            Navigator.pop(context);
          },
        ),

        title: Text(
          'Detail Monitoring',
          style: TextStyle(
            color: textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
      ),

      body: SingleChildScrollView(
        physics:
            const BouncingScrollPhysics(),

        padding: const EdgeInsets.all(20),

        child: Column(
          children: [
            // ====================================================
            // PROFILE BAYI
            // ====================================================

            Container(
              width: double.infinity,

              padding:
                  const EdgeInsets.all(22),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                    BorderRadius.circular(20),

                border: Border.all(
                  color: Colors.grey.shade200,
                ),
              ),

              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,

                    decoration: BoxDecoration(
                      color:
                          primaryColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),

                    child: Icon(
                      bayi['jenis_kelamin'] == 'P'
                          ? Icons.face_3_rounded
                          : Icons.face_rounded,

                      color: primaryColor,
                      size: 42,
                    ),
                  ),

                  const SizedBox(height: 14),

                  Text(
                    bayi['nama']?.toString() ?? '-',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight:
                          FontWeight.bold,
                      color: textPrimary,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    '${bayi['jenis_kelamin'] ?? '-'} • '
                    '${bayi['usia_bulan'] ?? 0} bulan',
                    style: TextStyle(
                      fontSize: 12,
                      color: textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ====================================================
            // INFORMASI PENDAMPINGAN
            // ====================================================

            _buildSection(
              title: 'Informasi Pendampingan',
              icon: Icons.people_alt_rounded,

              child: Column(
                children: [
                  _buildDataRow(
                    'Orang Tua',
                    bayi['nama_orang_tua'],
                  ),

                  _buildDataRow(
                    'Email Orang Tua',
                    bayi['email_orang_tua'],
                  ),

                  _buildDataRow(
                    'No. HP',
                    bayi['no_hp'],
                  ),

                  _buildDataRow(
                    'Ahli Gizi',
                    bayi['nama_ahli_gizi'],
                  ),

                  _buildDataRow(
                    'Puskesmas',
                    bayi['puskesmas'],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ====================================================
            // STATUS PERTUMBUHAN
            // ====================================================

            _buildSection(
              title: 'Status Pertumbuhan',
              icon:
                  Icons.monitor_heart_rounded,

              child: Column(
                children: [
                  _buildStatusRow(
                    'Status Gizi',
                    bayi['status_gizi'],
                    _statusColor(
                      bayi['status_gizi'],
                    ),
                  ),

                  _buildStatusRow(
                    'Status Stunting',
                    bayi['status_stunting'],
                    _statusColor(
                      bayi['status_stunting'],
                    ),
                  ),

                  _buildStatusRow(
                    'Status Wasting',
                    bayi['status_wasting'],
                    _statusColor(
                      bayi['status_wasting'],
                    ),
                  ),

                  _buildStatusRow(
                    'Z-Score',
                    bayi['z_score'],
                    primaryColor,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ====================================================
            // DATA FISIK
            // ====================================================

            _buildSection(
              title: 'Data Pertumbuhan Fisik',
              icon:
                  Icons.straighten_rounded,

              child: Column(
                children: [
                  _buildDataRow(
                    'Usia',
                    '${bayi['usia_bulan'] ?? 0} bulan',
                  ),

                  _buildDataRow(
                    'Berat Badan',
                    '${bayi['berat_kg'] ?? '-'} kg',
                  ),

                  _buildDataRow(
                    'Tinggi Badan',
                    '${bayi['tinggi_cm'] ?? '-'} cm',
                  ),

                  _buildDataRow(
                    'LILA',
                    bayi['lila_cm'] == null
                        ? '-'
                        : '${bayi['lila_cm']} cm',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ====================================================
            // Z SCORE
            // ====================================================

            _buildSection(
              title: 'Parameter Z-Score',
              icon:
                  Icons.analytics_rounded,

              child: Column(
                children: [
                  _buildDataRow(
                    'Z-WFA',
                    bayi['z_wfa'] == null
                        ? '-'
                        : '${bayi['z_wfa']} SD',
                  ),

                  _buildDataRow(
                    'Z-HFA',
                    bayi['z_hfa'] == null
                        ? '-'
                        : '${bayi['z_hfa']} SD',
                  ),

                  _buildDataRow(
                    'Z-WFH',
                    bayi['z_wfh'] == null
                        ? '-'
                        : '${bayi['z_wfh']} SD',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ====================================================
            // INFORMASI TAMBAHAN
            // ====================================================

            _buildSection(
              title: 'Informasi Tambahan',
              icon:
                  Icons.info_outline_rounded,

              child: Column(
                children: [
                  _buildDataRow(
                    'Alergi',
                    bayi['alergi'],
                  ),

                  _buildDataRow(
                    'Preferensi',
                    bayi['preferensi'],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ====================================================
            // ALAMAT
            // ====================================================

            _buildSection(
              title: 'Alamat Orang Tua',
              icon:
                  Icons.location_on_outlined,

              child: Column(
                children: [
                  _buildDataRow(
                    'Alamat',
                    bayi['alamat'],
                  ),

                  _buildDataRow(
                    'RT',
                    bayi['rt'],
                  ),

                  _buildDataRow(
                    'RW',
                    bayi['rw'],
                  ),

                  _buildDataRow(
                    'Desa',
                    bayi['desa'],
                  ),

                  _buildDataRow(
                    'Kecamatan',
                    bayi['kecamatan'],
                  ),

                  _buildDataRow(
                    'Kota',
                    bayi['kota'],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ====================================================
            // KETERANGAN
            // ====================================================

            _buildSection(
              title: 'Keterangan',
              icon:
                  Icons.description_outlined,

              child: Align(
                alignment:
                    Alignment.centerLeft,

                child: Text(
                  bayi['keterangan']?.toString() ??
                      '-',
                  style: TextStyle(
                    fontSize: 13,
                    color: textSecondary,
                    height: 1.5,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // SECTION
  // ============================================================

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),

        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.all(8),

                decoration: BoxDecoration(
                  color:
                      primaryColor.withOpacity(0.1),

                  borderRadius:
                      BorderRadius.circular(9),
                ),

                child: Icon(
                  icon,
                  color: primaryColor,
                  size: 18,
                ),
              ),

              const SizedBox(width: 10),

              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight:
                      FontWeight.bold,
                  color: textPrimary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          child,
        ],
      ),
    );
  }

  // ============================================================
  // DATA ROW
  // ============================================================

  Widget _buildDataRow(
    String label,
    dynamic value,
  ) {
    final String displayValue =
        value == null ||
                value.toString().trim().isEmpty
            ? '-'
            : value.toString();

    return Padding(
      padding:
          const EdgeInsets.only(bottom: 13),

      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: textSecondary,
              ),
            ),
          ),

          const SizedBox(width: 15),

          Flexible(
            child: Text(
              displayValue,
              textAlign: TextAlign.right,

              style: TextStyle(
                fontSize: 12,
                fontWeight:
                    FontWeight.w600,
                color: textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // STATUS ROW
  // ============================================================

  Widget _buildStatusRow(
    String label,
    dynamic value,
    Color color,
  ) {
    final String displayValue =
        value == null ||
                value.toString().trim().isEmpty
            ? '-'
            : value.toString();

    return Padding(
      padding:
          const EdgeInsets.only(bottom: 13),

      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: textSecondary,
              ),
            ),
          ),

          Container(
            padding:
                const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 6,
            ),

            decoration: BoxDecoration(
              color:
                  color.withOpacity(0.1),

              borderRadius:
                  BorderRadius.circular(8),
            ),

            child: Text(
              displayValue,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight:
                    FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // STATUS COLOR
  // ============================================================

  Color _statusColor(dynamic status) {
    final value =
        status?.toString().toLowerCase() ?? '';

    if (value.contains('normal')) {
      return Colors.green;
    }

    if (value.contains('lebih') ||
        value.contains('obesitas')) {
      return Colors.orange;
    }

    if (value.contains('risiko')) {
      return Colors.orange;
    }

    if (value.contains('kurang') ||
        value.contains('buruk') ||
        value.contains('stunting')) {
      return Colors.red;
    }

    return primaryColor;
  }
}