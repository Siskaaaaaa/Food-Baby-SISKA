class GrafikModel {
  final int bayiId;
  final String namaBayi;
  final int usia;
  final double berat;
  final String status;

  GrafikModel({
    required this.bayiId,
    required this.namaBayi,
    required this.usia,
    required this.berat,
    required this.status,
  });

  factory GrafikModel.fromJson(Map<String, dynamic> json) {
    return GrafikModel(
      bayiId: json['bayi_id'] ?? 0,
      namaBayi: json['nama_bayi'] ?? '',
      usia: json['usia'] ?? 0,
      berat: (json['berat'] ?? 0).toDouble(),
      status: json['status'] ?? '',
    );
  }
}