
class Kader {
  final int? id;
  final String namaKader;

  Kader({
    this.id,
    required this.namaKader,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama_kader': namaKader,
    };
  }

  factory Kader.fromMap(Map<String, dynamic> map) {
    return Kader(
      id: map['id'],
      namaKader: map['nama_kader'],
    );
  }
}
