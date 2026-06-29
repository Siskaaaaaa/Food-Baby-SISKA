class Artikel {
  final int id;
  final String judul;
  final String deskripsi;
  final String createdAt;
  final String foto;

  Artikel({
    required this.id,
    required this.judul,
    required this.deskripsi,
    required this.createdAt,
    required this.foto,
  });

  factory Artikel.fromJson(Map<String, dynamic> json) {
    return Artikel(
      id: json['id'],
      judul: json['judul'],
      deskripsi: json['deskripsi'],
      createdAt: json['created_at'] ?? '',
      foto: json['foto']??'',
    );
  }
}