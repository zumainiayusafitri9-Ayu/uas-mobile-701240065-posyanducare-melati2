
class KegiatanPosyandu {
  final int? id;
  final String judul;
  final String tanggal;
  final String waktu;
  final String lokasi;
  final String keterangan;
  final String status;

  KegiatanPosyandu({
    this.id,
    required this.judul,
    required this.tanggal,
    required this.waktu,
    required this.lokasi,
    required this.keterangan,
    this.status = 'Terjadwal',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'judul': judul,
      'tanggal': tanggal,
      'waktu': waktu,
      'lokasi': lokasi,
      'keterangan': keterangan,
      'status': status,
    };
  }

  factory KegiatanPosyandu.fromMap(Map<String, dynamic> map) {
    return KegiatanPosyandu(
      id: map['id'],
      judul: map['judul'],
      tanggal: map['tanggal'],
      waktu: map['waktu'],
      lokasi: map['lokasi'],
      keterangan: map['keterangan'],
      status: map['status'],
    );
  }
}