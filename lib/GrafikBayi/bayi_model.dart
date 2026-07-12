class BayiModel {
  final int id;
  final String nama;

  BayiModel({
    required this.id,
    required this.nama,
  });

  factory BayiModel.fromJson(Map<String, dynamic> json) {
    return BayiModel(
      id: json['id'],
      nama: json['nama'],
    );
  }
}