import 'package:http/http.dart' as http;
import 'package:rekomendasimpasi/GrafikBayi/bayi_model.dart';
import 'dart:convert';
import 'package:rekomendasimpasi/GrafikBayi/grafik_model.dart';
import 'package:rekomendasimpasi/ahli_gizi/Tampilan_artikel.dart';
import 'dart:io';

class ApiService {
  static const String baseUrl = "http://192.168.110.25:5000";
  
  //https://dev.freelancee.my.id
  // ================= AUTH =================
  static const String login = "$baseUrl/api/login";
  static const String register = "$baseUrl/api/register";
  static const String verifyOtp = "$baseUrl/api/verify_otp"; // ✔ wajib ada /api
  static const String googleLogin = "$baseUrl/api/google-login";
  static const String forgotPassword =
      "$baseUrl/api/forgot-password";

  static const String verifyResetOtp =
      "$baseUrl/api/verify-reset-otp";

  static const String resetPassword =
      "$baseUrl/api/reset-password";

  // ================= BAYI =================
  static const String bayi = "$baseUrl/api/bayi";
  static const String dataBayi = "$baseUrl/api/data_bayi";
  static const String updateBayi = "$baseUrl/api/update_bayi";
  static const String grafikBayi = "$baseUrl/api/grafik_bayi";
  static const String rekomendasiMpasi = "$baseUrl/api/rekomendasi_mpasi";
  static String deleteBayi(int id) => "$baseUrl/api/data_bayi/$id";
    static String getPhotoBayi(String filename) {

    return "$baseUrl/uploads/bayi/$filename";

  }
static Future<List<dynamic>> getRiwayatPertumbuhan(
    int bayiId) async {
  try {
    final response = await http.get(
      Uri.parse(
        "$baseUrl/api/get_riwayat_pertumbuhan/$bayiId",
      ),
    );

    print("RIWAYAT RESPONSE = ${response.body}");

    if (response.statusCode == 200) {
      final jsonData =
          jsonDecode(response.body);

      return jsonData['data'] ?? [];
    }

    return [];
  } catch (e) {
    print("ERROR RIWAYAT: $e");
    return [];
  }
}  
  static String getBayiByUser(int userId) {
    return "$baseUrl/api/bayi/$userId";
  }
    static String getOrangTua() {
    return "$baseUrl/get_orang_tua";
  }

  
static const String updateGrowth = "$baseUrl/api/update_growth";

static Future<bool> updateGrowthBayi({
  required int id,
  required double berat,
  required double tinggi,
}) async {
  try {
    final response = await http.put(
      Uri.parse(updateGrowth),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "id": id,
        "berat": berat,
        "tinggi": tinggi,
      }),
    );

    print("UPDATE GROWTH: ${response.body}");

    return response.statusCode == 200;
  } catch (e) {
    print("ERROR UPDATE GROWTH: $e");
    return false;
  }
}

static Future<List<GrafikModel>> fetchGrafik(int userId) async {
  final url = Uri.parse(
    "$baseUrl/api/grafik_bayi?user_id=$userId"
  );

  final response = await http.get(url);

  print("RESPON: ${response.body}");

  final List data = jsonDecode(response.body);

  return data.map((e) => GrafikModel.fromJson(e)).toList();
}


static Future<List<BayiModel>> fetchBayi(int userId) async {
  final response = await http.get(
    Uri.parse("$baseUrl/api/bayi?user_id=$userId"),
  );

  print(response.body);

  if (response.statusCode == 200) {
    final List data = jsonDecode(response.body);
    return data.map((e) => BayiModel.fromJson(e)).toList();
  } else {
    throw Exception("Gagal mengambil daftar bayi");
  }
}

static Future<List> getBayi(int userId) async {
  final res = await http.get(
    Uri.parse("$baseUrl/api/bayi/$userId"),
  );

  if (res.statusCode != 200) {
    throw Exception("Gagal load bayi: ${res.statusCode}");
  }

  return jsonDecode(res.body);
}

static Future<List<GrafikModel>> fetchGrafikByBayi(int bayiId) async {
  final res = await http.get(
    Uri.parse("$baseUrl/api/grafik_bayi?bayi_id=$bayiId"),
  );

  print("STATUS GRAFIK : ${res.statusCode}");
  print("BODY GRAFIK   : ${res.body}");

  final data = jsonDecode(res.body) as List;

  return data.map((e) => GrafikModel.fromJson(e)).toList();
}
  // ================= MPASI =================
  static String detailMpasiUrl(String menu) {
    return "$baseUrl/api/detail_mpasi?menu=${Uri.encodeComponent(menu.trim())}";
  }

  static const String predictMpasi = "$baseUrl/api/predict";

  // ================= PROFILE =================
  static const String profile = "$baseUrl/api/profile";
  static const String updateProfile = "$baseUrl/api/update_profile";
  static const String uploadPhoto = "$baseUrl/api/profile/upload-photo";
  static const String updateUser = "$baseUrl/api/update_user";
  static const String profileOrangtua = "$baseUrl/api/profile_orangtua";

  static String deleteAccount(int userId) =>
    "$baseUrl/api/delete_account/$userId";
  
  // ================= CHAT =================
  static const String sendMessage = "$baseUrl/send_message";
  static const String getMessages = "$baseUrl/get_messages";
  static const String getPatients = "$baseUrl/get_patients";
  static const String getNutritionist = "$baseUrl/get_nutritionist";

  // ================= JADWAL =================
static Future<void> deleteJadwalApi(int id) async {
  final response = await http.delete(
    Uri.parse("$baseUrl/api/jadwal/$id"),
  );

  print("STATUS DELETE: ${response.statusCode}");
  print("BODY DELETE: ${response.body}");

  final data = jsonDecode(response.body);

  if (data["success"] != true) {
    throw Exception(data["message"]);
  }
}

  static const String tambahJadwal = "$baseUrl/api/jadwal";
  static const String getJadwal = "$baseUrl/api/jadwal";

static Future<bool> tambahJadwalApi({
  required String judul,
  required String waktu,
  required String tanggal,
}) async {
  final res = await http.post(
    Uri.parse(tambahJadwal),
    headers: {"Content-Type": "application/json"},
    body: jsonEncode({
      "judul": judul,
      "waktu": waktu,
      "tanggal": tanggal,
    }),
  );

  return res.statusCode == 201;
}

  static Future<List<dynamic>> getJadwalApi() async {
    try {
      final response = await http.get(Uri.parse(getJadwal));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      return [];
    } catch (e) {
      print("ERROR GET JADWAL: $e");
      return [];
    }
  }

static Future<bool> updateJadwalApi(
  int id,
  String judul,
  String waktu,
  String tanggal,
) async {
  final res = await http.put(
    Uri.parse("$baseUrl/api/jadwal/$id"),
    headers: {"Content-Type": "application/json"},
    body: jsonEncode({
      "judul": judul,
      "waktu": waktu,
      "tanggal": tanggal,
    }),
  );

  final data = jsonDecode(res.body);
  return data["success"] == true;
}

  // ================= STATISTIK =================
  static const String statistik = "$baseUrl/api/statistik";

  // ================= ARTIKEL =================
  static const String getArtikelUrl = "$baseUrl/api/artikel";
static Future<List<dynamic>> getArtikel() async {
  try {
    final response = await http.get(Uri.parse(getArtikelUrl));

    print("==== ARTIKEL DEBUG ====");
    print("STATUS: ${response.statusCode}");
    print("BODY: ${response.body}");
    print("=======================");

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);

      print("PARSED: $jsonData");

      return jsonData['data'] ?? [];
    }

    return [];
  } catch (e) {
    print("ERROR GET ARTIKEL: $e");
    return [];
  }
}

  // ================= ARTIKEL BY NUTRITIONIST =================
static Future<List<Artikel>> getArtikelByNutritionist(int nutritionistId) async {
  try {
    final response = await http.get(
      Uri.parse('$baseUrl/get_artikel_by_nutritionist/$nutritionistId'),
    );

    print("STATUS = ${response.statusCode}");
    print("BODY = ${response.body}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      // karena backend kamu return LIST langsung
      if (data is List) {
        return data.map<Artikel>((e) => Artikel.fromJson(e)).toList();
      }

      return [];
    }

    return [];
  } catch (e) {
    print("ERROR API ARTIKEL: $e");
    return [];
  }
}

//================== ADD ARTIKEL DI AHLI GIZI ==================

static Future<bool> insertArtikel({
  required String judul,
  required String deskripsi,
  required int nutritionistId,
  File? image,
}) async {
  try {
    var request = http.MultipartRequest(
      "POST",
      Uri.parse("$baseUrl/api/artikel"),
    );

    request.fields["judul"] = judul;
    request.fields["deskripsi"] = deskripsi;
    request.fields["nutritionist_id"] = nutritionistId.toString();

    if (image != null) {
      request.files.add(
        await http.MultipartFile.fromPath(
          "foto",
          image.path,
        ),
      );
    }

    var response = await request.send();

    return response.statusCode == 200 ||
        response.statusCode == 201;
  } catch (e) {
    print("ERROR INSERT ARTIKEL: $e");
    return false;
  }
}

  static Future<List<dynamic>> getArtikelByUser(int userId) async {
    final response = await http.get(
      Uri.parse("$baseUrl/api/artikel/user/$userId"),
    );

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      return jsonData['data'] ?? [];
    }

    return [];
  }



static const String riwayatMpasi = "$baseUrl/api/riwayat";

        //========Delete Artikel
static Future<bool> deleteArtikel(int id) async {
  final response = await http.delete(
    Uri.parse('$baseUrl/artikel/$id'),
  );

  return response.statusCode == 200;
}

        // =========Edit
static Future<bool> updateArtikel(
    int id,
    String judul,
    String deskripsi,
) async {

  final response = await http.put(
    Uri.parse('$baseUrl/artikel/$id'),
    headers: {
      'Content-Type': 'application/json',
    },
    body: jsonEncode({
      'judul': judul,
      'deskripsi': deskripsi,
    }),
  );

  return response.statusCode == 200;
}


  // ================= PUSKESMAS =================
  static String getPuskesmas() {
    return "$baseUrl/get_puskesmas";
  }

  // ================= AHLI GIZI =================
  static String getNutritionistByPuskesmas(String namaPuskesmas) {
  return "$baseUrl/get_nutritionist?puskesmas=${Uri.encodeComponent(namaPuskesmas)}";
}
    // ================= PILIH AHLI GIZI =================
    static String pilihAhliGizi() {
      return "$baseUrl/pilih_ahli_gizi";
    }

    static String getBayiByNutritionist(int id) {
  return "$baseUrl/get_bayi_by_nutritionist/$id";
}

  // ================= GET RIWAYAT (PER USER) =================
  static Future<List<dynamic>> getRiwayatMpasi(int userId) async {
    try {
      final response = await http.get(
        Uri.parse("$riwayatMpasi?user_id=$userId"),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      return [];
    } catch (e) {
      print("ERROR GET RIWAYAT: $e");
      return [];
    }
  }

  // ================= INSERT RIWAYAT =================
  static Future<bool> insertRiwayatMpasi({
    required int userId,
    required String title,
    required String image,
    required String bahan,
    required String caraMasak,
    required String usia,
    required String nutrisi,
    required String tekstur,
    required String porsi,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(riwayatMpasi),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "user_id": userId,
          "title": title,
          "image": image,
          "bahan": bahan,
          "caraMasak": caraMasak,
          "usia": usia,
          "nutrisi": nutrisi,
          "tekstur": tekstur,
          "tanggal": DateTime.now().toIso8601String(),
        }),
      );

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("ERROR INSERT RIWAYAT: $e");
      return false;
    }
  }

  // ================= DELETE 1 RIWAYAT =================
  static Future<bool> deleteRiwayatMpasi(int id) async {
    try {
      final response = await http.delete(
        Uri.parse("$riwayatMpasi/$id"),
      );

      return response.statusCode == 200;
    } catch (e) {
      print("ERROR DELETE RIWAYAT: $e");
      return false;
    }
  }

  // ================= CLEAR ALL RIWAYAT =================
  static Future<bool> clearRiwayatMpasi(int userId) async {
    try {
      final response = await http.delete(
        Uri.parse("$riwayatMpasi/clear?user_id=$userId"),
      );

      return response.statusCode == 200;
    } catch (e) {
      print("ERROR CLEAR RIWAYAT: $e");
      return false;
    }
  }
/// =========================
/// GET ARTIKEL EDUKASI
/// =========================

static Future<List<Artikel>> getArtikelEdukasi() async {
  try {
    final response = await http.get(Uri.parse(getArtikelUrl));

    print("STATUS: ${response.statusCode}");
    print("BODY: ${response.body}");

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      final List data = decoded['data'];

      return data.map((e) => Artikel.fromJson(e)).toList();
    }

    return [];
  } catch (e) {
    print("ERROR GET ARTIKEL: $e");
    return [];
  }
}

static const String saveRekapBahan =
    "$baseUrl/save_rekap_bahan";

static Future<List<Map<String, dynamic>>> getRekapBahan(int userId) async {
  final response = await http.get(
    Uri.parse("$baseUrl/get_rekap_bahan/$userId"),
  );

  final List data = jsonDecode(response.body);

  return data.map((e) => Map<String, dynamic>.from(e)).toList();
}

static Future<bool> deleteRekapBahan(int id) async {
  try {
    final url = Uri.parse(
      "$baseUrl/delete-rekap-mpasi/$id",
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

    print("STATUS CODE = ${response.statusCode}");
    print("RESPONSE = ${response.body}");
    print("=================================");

    if (response.statusCode == 200) {
      return true;
    }

    return false;
  } catch (e) {
    print("ERROR DELETE REKAP MPASI = $e");
    return false;
  }
}
static const String updateDataAhliGizi =
    "$baseUrl/update_data_ahli_gizi";


//ADMIN
static Future<List<Map<String, dynamic>>> getUsersByRole(
  String role,
) async {
  final response = await http.get(
    Uri.parse('$baseUrl/api/users/$role'),
  );

  print('GET USERS BY ROLE');
  print('ROLE: $role');
  print('STATUS: ${response.statusCode}');
  print('RESPONSE: ${response.body}');

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);

    if (data['status'] == 'success') {
      final List<dynamic> users = data['data'] ?? [];

      return users
          .map<Map<String, dynamic>>(
            (user) => Map<String, dynamic>.from(user),
          )
          .toList();
    }

    throw Exception(
      data['message'] ?? 'Gagal mengambil data pengguna',
    );
  }

  throw Exception(
    'Gagal mengambil data pengguna. '
    'Status: ${response.statusCode}',
  );
}


static Future<List<dynamic>> getAllUsers() async {
  try {
    final response = await http.get(Uri.parse('$baseUrl/api/users/all'));
    
    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      return decoded['data'] ?? [];
    }
    return [];
  } catch (e) {
    print("ERROR GET ALL USERS: $e");
    return [];
  }
}

static Future<Map<String, dynamic>> getStatistikAdmin() async {
  final response = await http.get(
    Uri.parse('$baseUrl/api/admin/statistik'),
  );

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);

    if (data['success'] == true) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception(
      data['message'] ?? 'Gagal mengambil statistik admin',
    );
  }

  throw Exception(
    'Gagal mengambil statistik admin. '
    'Status: ${response.statusCode}',
  );
}
// ============================================================
// MONITORING BAYI ADMIN
// ============================================================

static Future<List<dynamic>> getMonitoringBayiAdmin() async {
  try {
    final response = await http.get(
      Uri.parse('$baseUrl/api/admin/monitoring-bayi'),
      headers: {
        'Content-Type': 'application/json',
      },
    );

    print('STATUS MONITORING BAYI: ${response.statusCode}');
    print('RESPONSE MONITORING BAYI: ${response.body}');

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      if (decoded['success'] == true) {
        return decoded['data'] ?? [];
      } else {
        throw Exception(
          decoded['message'] ?? 'Gagal mengambil data monitoring',
        );
      }
    } else {
      throw Exception(
        'Server error: ${response.statusCode}',
      );
    }
  } catch (e) {
    print('ERROR MONITORING BAYI: $e');
    rethrow;
  }
}



}