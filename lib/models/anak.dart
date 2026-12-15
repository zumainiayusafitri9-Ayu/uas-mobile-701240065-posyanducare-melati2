
class Anak {
  final int? id;
  final String namaAnak;
  final String tanggalLahir;
  final String jenisKelamin;
  final String namaAyah;
  final String namaIbu;
  final String alamat;

  Anak({
    this.id,
    required this.namaAnak,
    required this.tanggalLahir,
    required this.jenisKelamin,
    required this.namaAyah,
    required this.namaIbu,
    required this.alamat,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama_anak': namaAnak,
      'tanggal_lahir': tanggalLahir,
      'jenis_kelamin': jenisKelamin,
      'nama_ayah': namaAyah,
      'nama_ibu': namaIbu,
      'alamat': alamat,
    };
  }

  factory Anak.fromMap(Map<String, dynamic> map) {
    return Anak(
      id: map['id'] as int?,
      namaAnak: map['nama_anak'],
      tanggalLahir: map['tanggal_lahir'],
      jenisKelamin: map['jenis_kelamin'],
      namaAyah: map['nama_ayah'],
      namaIbu: map['nama_ibu'],
      alamat: map['alamat'],
    );
  }
}
