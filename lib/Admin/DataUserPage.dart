import 'package:flutter/material.dart';
import 'package:rekomendasimpasi/services/api_service.dart';

class DataUserPage extends StatefulWidget {
  final String role; // orang_tua / nutritionist
  final String title;

  const DataUserPage({
    super.key,
    required this.role,
    required this.title,
  });

  @override
  State<DataUserPage> createState() => _DataUserPageState();
}

class _DataUserPageState extends State<DataUserPage> {
  late Future<List<Map<String, dynamic>>> _futureUsers;

  // ============================================================
  // WARNA
  // ============================================================

  Color get _primaryColor => const Color(0xFF0284C7);
  Color get _lightColor => const Color(0xFFE0F2FE);
  Color get _gradientStart => const Color(0xFF38BDF8);
  Color get _gradientEnd => const Color(0xFF0284C7);

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  void _loadUsers() {
    _futureUsers = ApiService.getUsersByRole(widget.role);
  }

  // ============================================================
  // REFRESH
  // ============================================================

  Future<void> _refreshData() async {
    setState(() {
      _loadUsers();
    });

    await _futureUsers;
  }

  // ============================================================
  // DETAIL USER
  // ============================================================

  void _showUserDetail(
    BuildContext context,
    Map<String, dynamic> user,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.68,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(32),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(
                24,
                12,
                24,
                24,
              ),
              child: ListView(
                controller: scrollController,
                children: [
                  // HANDLE
                  Center(
                    child: Container(
                      width: 40,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // PROFILE
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              _gradientStart,
                              _gradientEnd,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.white,
                          child: Text(
                            _getInitial(user['name']),
                            style: TextStyle(
                              color: _primaryColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 22,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 16),

                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              user['name'] ?? 'Tanpa Nama',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E293B),
                              ),
                            ),

                            const SizedBox(height: 4),

                            Text(
                              user['email'] ?? '-',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Divider(
                      height: 1,
                      color: Color(0xFFE2E8F0),
                    ),
                  ),

                  // NO HP
                  _buildDetailCard(
                    Icons.phone_rounded,
                    'Nomor Handphone',
                    user['no_hp'],
                  ),

                  // KHUSUS ORANG TUA
                  if (widget.role == 'orang_tua')
                    _buildDetailCard(
                      Icons.child_care_rounded,
                      'Nama Anak',
                      user['nama_anak'],
                    ),

                  // ALAMAT / TEMPAT KERJA
                  if (widget.role == 'nutritionist')
                    _buildDetailCard(
                      Icons.work_rounded,
                      'Tempat Kerja',
                      user['tempat_kerja'],
                    )
                  else
                    _buildDetailCard(
                      Icons.location_on_rounded,
                      'Alamat Domisili',
                      _getAlamat(user),
                    ),

                  // TANGGAL
                  _buildDetailCard(
                    Icons.calendar_month_rounded,
                    'Bergabung Sejak',
                    user['created_at'],
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryColor,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(14),
                        ),
                        padding:
                            const EdgeInsets.symmetric(
                          vertical: 16,
                        ),
                      ),
                      onPressed: () =>
                          Navigator.pop(context),
                      child: const Text(
                        'Tutup',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ============================================================
  // INITIAL
  // ============================================================

  String _getInitial(dynamic name) {
    if (name == null) return 'U';

    final String value = name.toString().trim();

    if (value.isEmpty) return 'U';

    return value[0].toUpperCase();
  }

  // ============================================================
  // ALAMAT
  // ============================================================

  String _getAlamat(Map<String, dynamic> user) {
    final parts = [
      user['alamat'],
      user['desa'],
      user['kecamatan'],
      user['kota'],
    ]
        .where(
          (value) =>
              value != null &&
              value.toString().trim().isNotEmpty &&
              value.toString() != 'null',
        )
        .map((value) => value.toString().trim())
        .toList();

    if (parts.isEmpty) {
      return '-';
    }

    return parts.join(', ');
  }

  // ============================================================
  // DETAIL CARD
  // ============================================================

  Widget _buildDetailCard(
    IconData icon,
    String label,
    dynamic value,
  ) {
    String displayValue = '-';

    if (value != null) {
      final text = value.toString().trim();

      if (text.isNotEmpty && text != 'null') {
        displayValue = text;
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F9FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFBAE6FD),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _lightColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              size: 20,
              color: _primaryColor,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  displayValue,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

// ============================================================
// DAFTAR ORANG TUA PER PUSKESMAS
// ============================================================

void _showOrangTuaPuskesmas(
  BuildContext context,
  String puskesmas,
  List<Map<String, dynamic>> users,
) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return DraggableScrollableSheet(
        initialChildSize: 0.75,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: Color(0xFFF8FAFC),
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(28),
              ),
            ),
            child: Column(
              children: [
                const SizedBox(height: 12),

                // HANDLE
                Container(
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                const SizedBox(height: 18),

                // HEADER
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: _lightColor,
                          borderRadius:
                              BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.local_hospital_rounded,
                          color: _primaryColor,
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              puskesmas,
                              maxLines: 2,
                              overflow:
                                  TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E293B),
                              ),
                            ),

                            const SizedBox(height: 3),

                            Text(
                              '${users.length} Orang Tua',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                const Divider(height: 1),

                // DAFTAR ORANG TUA
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: users.length,
                    itemBuilder: (context, index) {
                      final user = users[index];

                      return Container(
                        margin:
                            const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius:
                              BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black
                                  .withOpacity(0.04),
                              blurRadius: 10,
                              offset:
                                  const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius:
                                BorderRadius.circular(16),
                            onTap: () {
                              Navigator.pop(context);

                              _showUserDetail(
                                this.context,
                                user,
                              );
                            },
                            child: Padding(
                              padding:
                                  const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 25,
                                    backgroundColor:
                                        _lightColor,
                                    child: Text(
                                      _getInitial(
                                        user['name'],
                                      ),
                                      style: TextStyle(
                                        color:
                                            _primaryColor,
                                        fontWeight:
                                            FontWeight.bold,
                                        fontSize: 18,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(width: 14),

                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment
                                              .start,
                                      children: [
                                        Text(
                                          user['name'] ??
                                              'Tanpa Nama',
                                          maxLines: 1,
                                          overflow:
                                              TextOverflow
                                                  .ellipsis,
                                          style:
                                              const TextStyle(
                                            fontWeight:
                                                FontWeight.bold,
                                            fontSize: 14,
                                            color: Color(
                                              0xFF1E293B,
                                            ),
                                          ),
                                        ),

                                        const SizedBox(
                                          height: 4,
                                        ),

                                        Text(
                                          user['email'] ?? '-',
                                          maxLines: 1,
                                          overflow:
                                              TextOverflow
                                                  .ellipsis,
                                          style: TextStyle(
                                            color: Colors
                                                .grey
                                                .shade600,
                                            fontSize: 12,
                                          ),
                                        ),

                                        const SizedBox(
                                          height: 6,
                                        ),

                                        Text(
                                          '👶 ${user['nama_anak'] ?? '-'}',
                                          maxLines: 1,
                                          overflow:
                                              TextOverflow
                                                  .ellipsis,
                                          style: TextStyle(
                                            color:
                                                _primaryColor,
                                            fontSize: 11.5,
                                            fontWeight:
                                                FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  Icon(
                                    Icons
                                        .arrow_forward_ios_rounded,
                                    size: 14,
                                    color:
                                        Colors.grey.shade400,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),

      appBar: AppBar(
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                _gradientStart,
                _gradientEnd,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),

        title: Text(
          widget.title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),

        centerTitle: true,
        elevation: 0,

        iconTheme: const IconThemeData(
          color: Colors.white,
        ),

        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _refreshData,
            icon: const Icon(
              Icons.refresh_rounded,
              color: Colors.white,
            ),
          ),
        ],
      ),

      // ========================================================
      // DATA
      // ========================================================

      body: RefreshIndicator(
        onRefresh: _refreshData,

        child: FutureBuilder<
            List<Map<String, dynamic>>>(
          future: _futureUsers,

          builder: (context, snapshot) {
            // LOADING
            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return Center(
                child: CircularProgressIndicator(
                  color: _primaryColor,
                ),
              );
            }

            // ERROR
            if (snapshot.hasError) {
              return ListView(
                physics:
                    const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height:
                        MediaQuery.of(context).size.height *
                            0.65,
                    child: Center(
                      child: Padding(
                        padding:
                            const EdgeInsets.all(24),
                        child: Column(
                          mainAxisAlignment:
                              MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.cloud_off_rounded,
                              size: 60,
                              color:
                                  Colors.red.shade300,
                            ),

                            const SizedBox(height: 15),

                            const Text(
                              'Gagal Memuat Data',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 8),

                            Text(
                              '${snapshot.error}',
                              textAlign:
                                  TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color:
                                    Colors.grey.shade600,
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
                                    _primaryColor,
                                foregroundColor:
                                    Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }

            // DATA KOSONG
            if (!snapshot.hasData ||
                snapshot.data!.isEmpty) {
              return ListView(
                physics:
                    const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height:
                        MediaQuery.of(context).size.height *
                            0.65,
                    child: Center(
                      child: Column(
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.folder_open_rounded,
                            size: 64,
                            color:
                                Colors.grey.shade400,
                          ),

                          const SizedBox(height: 12),

                          Text(
                            widget.role ==
                                    'nutritionist'
                                ? 'Belum ada data ahli gizi.'
                                : 'Belum ada data orang tua.',
                            style: TextStyle(
                              color:
                                  Colors.grey.shade600,
                              fontSize: 15,
                              fontWeight:
                                  FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }


              // ========================================================
// DATA BERHASIL
// ========================================================

final users = snapshot.data!;

// ========================================================
// HALAMAN ORANG TUA
// TAMPILKAN BERDASARKAN PUSKESMAS
// ========================================================

if (widget.role == 'orang_tua') {
  final Map<String, List<Map<String, dynamic>>>
      groupedPuskesmas = {};

  for (final user in users) {
    final puskesmas =
        user['puskesmas']?.toString().trim() ?? '';

    final namaPuskesmas = puskesmas.isEmpty
        ? 'Puskesmas Tidak Diketahui'
        : puskesmas;

    groupedPuskesmas
        .putIfAbsent(namaPuskesmas, () => [])
        .add(user);
  }

  return ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.all(16),
    children: groupedPuskesmas.entries.map((entry) {
      final puskesmas = entry.key;
      final usersPuskesmas = entry.value;

      return Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              _showOrangTuaPuskesmas(
                context,
                puskesmas,
                usersPuskesmas,
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _lightColor,
                      borderRadius:
                          BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.local_hospital_rounded,
                      color: _primaryColor,
                      size: 26,
                    ),
                  ),

                  const SizedBox(width: 16),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          puskesmas,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: Color(0xFF1E293B),
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          '${usersPuskesmas.length} Orang Tua',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 15,
                    color: Colors.grey.shade400,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }).toList(),
  );
}

// ========================================================
// HALAMAN AHLI GIZI
// TAMPILKAN LANGSUNG DAFTAR AHLI GIZI
// ========================================================

return ListView.builder(
  physics: const AlwaysScrollableScrollPhysics(),
  padding: const EdgeInsets.all(16),
  itemCount: users.length,
  itemBuilder: (context, index) {
    final user = users[index];

    final nama = user['name']?.toString().trim();
    final tempatKerja =
        user['tempat_kerja']?.toString().trim();

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            _showUserDetail(
              context,
              user,
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // FOTO / INISIAL
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        _gradientStart,
                        _gradientEnd,
                      ],
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 27,
                    backgroundColor: Colors.white,
                    child: Text(
                      _getInitial(nama),
                      style: TextStyle(
                        color: _primaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 19,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 14),

                // DATA AHLI GIZI
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        nama?.isNotEmpty == true
                            ? nama!
                            : 'Tanpa Nama',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: Color(0xFF1E293B),
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        user['email'] ?? '-',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),

                      const SizedBox(height: 7),

                      Row(
                        children: [
                          Icon(
                            Icons.local_hospital_rounded,
                            size: 15,
                            color: _primaryColor,
                          ),

                          const SizedBox(width: 5),

                          Expanded(
                            child: Text(
                              tempatKerja?.isNotEmpty == true
                                  ? tempatKerja!
                                  : 'Puskesmas Tidak Diketahui',
                              maxLines: 1,
                              overflow:
                                  TextOverflow.ellipsis,
                              style: TextStyle(
                                color: _primaryColor,
                                fontSize: 12,
                                fontWeight:
                                    FontWeight.w600,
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
                  size: 15,
                  color: Colors.grey.shade400,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  },
);
          },
        ),
      ),
    );
  }
}