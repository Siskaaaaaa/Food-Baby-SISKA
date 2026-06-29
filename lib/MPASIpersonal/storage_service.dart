import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class StorageService {
  static const String keyRiwayat = "mpasi_history";
  static const String keyBayi = "data_bayi";

  // ================= RIWAYAT =================

  static Future<void> saveRiwayat({
    required String title,
    required String image,
    required String bahan,
    required String usia,
    required String tanggal,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    List<String> riwayat = prefs.getStringList(keyRiwayat) ?? [];

    String data = "$title|$image|$bahan|$usia|$tanggal";
    riwayat.add(data);

    await prefs.setStringList(keyRiwayat, riwayat);
  }

  static Future<List<Map<String, dynamic>>> getRiwayat() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> data = prefs.getStringList(keyRiwayat) ?? [];

    return data.map((item) {
      final split = item.split("|");

      return {
        "title": split[0],
        "image": split[1],
        "bahan": split[2],
        "usia": split[3],
        "tanggal": split[4],
      };
    }).toList();
  }

  static Future<void> clearRiwayat() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(keyRiwayat);
  }

  static Future<void> deleteItem(int index) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> data = prefs.getStringList(keyRiwayat) ?? [];

    if (index < data.length) {
      data.removeAt(index);
    }

    await prefs.setStringList(keyRiwayat, data);
  }

  // ================= DATA BAYI =================

  /// ✅ SIMPAN DATA BAYI
  static Future<void> saveBayi(Map<String, dynamic> bayi) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyBayi, jsonEncode(bayi));
  }

  /// ✅ AMBIL DATA BAYI
  static Future<Map<String, dynamic>?> getBayi() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(keyBayi);

    if (data == null) return null;

    return jsonDecode(data);
  }
}