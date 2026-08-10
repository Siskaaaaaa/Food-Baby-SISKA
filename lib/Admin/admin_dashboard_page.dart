import 'package:flutter/material.dart';
import 'package:rekomendasimpasi/Admin/DataUserPage.dart';
import 'package:rekomendasimpasi/Admin/MonitoringBayiPage.dart';
import 'package:rekomendasimpasi/Admin/VerificationPage.dart';
import 'package:rekomendasimpasi/services/api_service.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() =>
      _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  final Color primaryColor = const Color(0xFF2563EB);
  final Color scaffoldBg = const Color(0xFFF8FAFC);
  final Color textPrimary = const Color(0xFF0F172A);
  final Color textSecondary = const Color(0xFF64748B);

  late Future<Map<String, dynamic>> futureStatistik;

  @override
  void initState() {
    super.initState();
    futureStatistik = _loadStatistik();
  }

  // ============================================================
  // LOAD STATISTIK ADMIN
  // ============================================================

  Future<Map<String, dynamic>> _loadStatistik() async {
    try {
      final response = await ApiService.getStatistikAdmin();

      debugPrint('STATISTIK ADMIN: $response');

      return {
        'orang_tua':
            int.tryParse('${response['orang_tua'] ?? 0}') ?? 0,
        'ahli_gizi':
            int.tryParse('${response['ahli_gizi'] ?? 0}') ?? 0,
      };
    } catch (e) {
      debugPrint('ERROR STATISTIK ADMIN: $e');

      throw Exception(
        'Gagal mengambil statistik admin: $e',
      );
    }
  }

  // ============================================================
  // REFRESH
  // ============================================================

  Future<void> _refreshData() async {
    setState(() {
      futureStatistik = _loadStatistik();
    });

    try {
      await futureStatistik;
    } catch (_) {
      // Error akan ditampilkan oleh FutureBuilder
    }
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBg,

      // ========================================================
      // APP BAR
      // ========================================================

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 16,

        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(
                Icons.admin_panel_settings_rounded,
                color: primaryColor,
                size: 19,
              ),
            ),

            const SizedBox(width: 9),

            // Expanded mencegah overflow
            Expanded(
              child: Text(
                'Food Baby Admin',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
          ],
        ),

        actions: [
          // REFRESH
          IconButton(
            tooltip: 'Refresh',
            icon: Icon(
              Icons.refresh_rounded,
              color: primaryColor,
            ),
            onPressed: _refreshData,
          ),

          // NOTIFIKASI
          IconButton(
            tooltip: 'Notifikasi',
            icon: Icon(
              Icons.notifications_none_rounded,
              color: textPrimary,
            ),
            onPressed: () {},
          ),

          // LOGOUT
IconButton(
  tooltip: 'Logout',
  icon: const Icon(
    Icons.logout_rounded,
    color: Colors.redAccent,
  ),
  onPressed: () {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.redAccent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.logout_rounded,
                  color: Colors.redAccent,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Konfirmasi Logout',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: const Text(
            'Apakah Anda yakin ingin keluar dari akun admin?',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF64748B),
              height: 1.4,
            ),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(
            16,
            0,
            16,
            16,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text(
                'Batal',
                style: TextStyle(
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);

                // Kembali ke halaman sebelumnya
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Logout',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  },
),

          const SizedBox(width: 4),
        ],

        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: Colors.grey.shade200,
            height: 1,
          ),
        ),
      ),

      // ========================================================
      // BODY
      // ========================================================

      body: RefreshIndicator(
        onRefresh: _refreshData,

        child: FutureBuilder<Map<String, dynamic>>(
          future: futureStatistik,

          builder: (context, snapshot) {
            // LOADING
            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return _buildLoading();
            }

            // ERROR
            if (snapshot.hasError) {
              return _buildError(
                snapshot.error.toString(),
              );
            }

            // DATA
            final statistik = snapshot.data ??
                {
                  'orang_tua': 0,
                  'ahli_gizi': 0,
                };

            return _buildContent(statistik);
          },
        ),
      ),
    );
  }

  // ============================================================
  // CONTENT
  // ============================================================

  Widget _buildContent(
    Map<String, dynamic> statistik,
  ) {
    final int orangTua =
        statistik['orang_tua'] ?? 0;

    final int ahliGizi =
        statistik['ahli_gizi'] ?? 0;

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),

      padding: const EdgeInsets.all(20),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          // ======================================================
          // WELCOME BANNER
          // ======================================================

          Container(
            width: double.infinity,

            padding: const EdgeInsets.all(20),

            decoration: BoxDecoration(
              color: Colors.white,

              borderRadius:
                  BorderRadius.circular(20),

              border: Border.all(
                color: Colors.grey.shade200,
              ),

              boxShadow: [
                BoxShadow(
                  color:
                      Colors.black.withOpacity(0.02),
                  blurRadius: 10,
                  offset:
                      const Offset(0, 4),
                ),
              ],
            ),

            child: Row(
              children: [
                // TEXT
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [
                      // STATUS ADMIN
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,

                            decoration:
                                const BoxDecoration(
                              color: Colors.green,
                              shape:
                                  BoxShape.circle,
                            ),
                          ),

                          const SizedBox(width: 6),

                          Expanded(
                            child: Text(
                              'SUPER ADMIN ACCESS',
                              maxLines: 1,
                              overflow:
                                  TextOverflow.ellipsis,

                              style: TextStyle(
                                color:
                                    textSecondary,
                                fontSize: 11,
                                fontWeight:
                                    FontWeight.bold,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      // GREETING
                      Text(
                        'Halo, Administrator',

                        style: TextStyle(
                          color: textPrimary,
                          fontSize: 20,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 6),

                      // DESCRIPTION
                      Text(
                        'Kelola data pengguna, pantau '
                        'perkembangan bayi, dan lakukan '
                        'verifikasi akun dengan mudah '
                        'dari sini.',

                        style: TextStyle(
                          color: textSecondary,
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 10),

                // ADMIN ICON
                Container(
                  padding:
                      const EdgeInsets.all(13),

                  decoration: BoxDecoration(
                    color: primaryColor
                        .withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),

                  child: Icon(
                    Icons
                        .admin_panel_settings_rounded,
                    color: primaryColor,
                    size: 32,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ======================================================
          // STATISTIK
          // ======================================================

          Row(
            children: [
              // ORANG TUA
              _buildStatItem(
                '$orangTua',
                'Orang Tua',
                Icons.family_restroom_rounded,
                Colors.blue,
              ),

              const SizedBox(width: 12),

              // AHLI GIZI
              _buildStatItem(
                '$ahliGizi',
                'Ahli Gizi',
                Icons.medical_services_rounded,
                Colors.teal,
              ),
            ],
          ),

          const SizedBox(height: 28),

          // ======================================================
          // SECTION HEADER
          // ======================================================

          Text(
            'Menu Pengelolaan Utama',

            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: textPrimary,
            ),
          ),

          const SizedBox(height: 16),

          // ======================================================
          // GRID MENU
          // ======================================================

          GridView.count(
            crossAxisCount: 2,

            shrinkWrap: true,

            physics:
                const NeverScrollableScrollPhysics(),

            crossAxisSpacing: 16,

            mainAxisSpacing: 16,

            childAspectRatio: 1.15,

            children: [
              // ==================================================
              // MONITORING BAYI
              // ==================================================

              _buildMenuCard(
                title: 'Monitoring Bayi',

                subtitle:
                    'Pantau data & pertumbuhan bayi',

                icon:
                    Icons.child_care_rounded,

                color:
                    const Color(0xFF2563EB),

                onTap: () {
                  Navigator.push(
                    context,

                    MaterialPageRoute(
                      builder: (_) =>
                          const MonitoringBayiPage(),
                    ),
                  );
                },
              ),

              // ==================================================
              // VERIFIKASI AHLI
              // ==================================================

              _buildMenuCard(
                title: 'Verifikasi Ahli',

                subtitle:
                    'Kelola verifikasi ahli gizi',

                icon:
                    Icons.verified_user_rounded,

                color:
                    const Color(0xFFEA580C),

                onTap: () {
                  Navigator.push(
                    context,

                    MaterialPageRoute(
                      builder: (_) =>
                          const VerificationPage(),
                    ),
                  );
                },
              ),

              // ==================================================
              // DATA ORANG TUA
              // ==================================================

              _buildMenuCard(
                title: 'Data Orang Tua',

                subtitle:
                    '$orangTua akun',

                icon:
                    Icons.people_outline_rounded,

                color:
                    const Color(0xFF0D9488),

                onTap: () {
                  Navigator.push(
                    context,

                    MaterialPageRoute(
                      builder: (_) =>
                          const DataUserPage(
                        role: 'orang_tua',
                        title: 'Data Orang Tua',
                      ),
                    ),
                  );
                },
              ),

              // ==================================================
              // DATA AHLI GIZI
              // ==================================================

              _buildMenuCard(
                title: 'Data Ahli Gizi',

                subtitle:
                    '$ahliGizi akun',

                icon:
                    Icons.badge_rounded,

                color:
                    const Color(0xFF7C3AED),

                onTap: () {
                  Navigator.push(
                    context,

                    MaterialPageRoute(
                      builder: (_) =>
                          const DataUserPage(
                        role: 'nutritionist',
                        title: 'Data Ahli Gizi',
                      ),
                    ),
                  );
                },
              ),
            ],
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ============================================================
  // STATISTIC ITEM
  // ============================================================

  Widget _buildStatItem(
    String value,
    String label,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding:
            const EdgeInsets.symmetric(
          vertical: 18,
          horizontal: 16,
        ),

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius:
              BorderRadius.circular(16),

          border: Border.all(
            color: Colors.grey.shade200,
          ),
        ),

        child: Row(
          children: [
            Container(
              padding:
                  const EdgeInsets.all(9),

              decoration: BoxDecoration(
                color:
                    color.withOpacity(0.1),

                borderRadius:
                    BorderRadius.circular(10),
              ),

              child: Icon(
                icon,
                color: color,
                size: 22,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  Text(
                    value,

                    maxLines: 1,

                    overflow:
                        TextOverflow.ellipsis,

                    style: TextStyle(
                      fontWeight:
                          FontWeight.bold,

                      fontSize: 20,

                      color: textPrimary,
                    ),
                  ),

                  const SizedBox(height: 2),

                  Text(
                    label,

                    maxLines: 1,

                    overflow:
                        TextOverflow.ellipsis,

                    style: TextStyle(
                      fontSize: 11,

                      color:
                          textSecondary,

                      fontWeight:
                          FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // MENU CARD
  // ============================================================

  Widget _buildMenuCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,

      borderRadius:
          BorderRadius.circular(16),

      child: InkWell(
        onTap: onTap,

        borderRadius:
            BorderRadius.circular(16),

        child: Container(
          padding:
              const EdgeInsets.all(16),

          decoration: BoxDecoration(
            borderRadius:
                BorderRadius.circular(16),

            border: Border.all(
              color: Colors.grey.shade200,
            ),
          ),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,

            children: [
              // ICON
              Container(
                padding:
                    const EdgeInsets.all(10),

                decoration: BoxDecoration(
                  color:
                      color.withOpacity(0.1),

                  borderRadius:
                      BorderRadius.circular(12),
                ),

                child: Icon(
                  icon,
                  color: color,
                  size: 22,
                ),
              ),

              // TEXT
              Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  Text(
                    title,

                    maxLines: 1,

                    overflow:
                        TextOverflow.ellipsis,

                    style: TextStyle(
                      fontWeight:
                          FontWeight.bold,

                      fontSize: 13,

                      color: textPrimary,
                    ),
                  ),

                  const SizedBox(height: 3),

                  Text(
                    subtitle,

                    maxLines: 2,

                    overflow:
                        TextOverflow.ellipsis,

                    style: TextStyle(
                      color: textSecondary,
                      fontSize: 11,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // LOADING
  // ============================================================

  Widget _buildLoading() {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }

  // ============================================================
  // ERROR
  // ============================================================

  Widget _buildError(
    String error,
  ) {
    return Center(
      child: SingleChildScrollView(
        padding:
            const EdgeInsets.all(30),

        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,

          children: [
            const Icon(
              Icons.cloud_off_rounded,

              size: 55,

              color: Colors.redAccent,
            ),

            const SizedBox(height: 15),

            Text(
              'Gagal Memuat Statistik',

              textAlign:
                  TextAlign.center,

              style: TextStyle(
                fontSize: 17,

                fontWeight:
                    FontWeight.bold,

                color: textPrimary,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              error,

              textAlign:
                  TextAlign.center,

              style: TextStyle(
                fontSize: 11,
                color: textSecondary,
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed:
                  _refreshData,

              icon: const Icon(
                Icons.refresh_rounded,
              ),

              label: const Text(
                'Coba Lagi',
              ),

              style:
                  ElevatedButton.styleFrom(
                backgroundColor:
                    primaryColor,

                foregroundColor:
                    Colors.white,

                shape:
                    RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(
                    12,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}