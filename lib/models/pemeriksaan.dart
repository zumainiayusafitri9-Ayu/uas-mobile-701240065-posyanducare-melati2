
class Pemeriksaan {
  final int? id;
  final int anakId;
  final String tanggalPemeriksaan;
  final double beratBadan;
  final double tinggiBadan;
  final double lingkarKepala;

  Pemeriksaan({
    this.id,
    required this.anakId,
    required this.tanggalPemeriksaan,
    required this.beratBadan,
    required this.tinggiBadan,
    required this.lingkarKepala,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'anak_id': anakId,
      'tanggal_pemeriksaan': tanggalPemeriksaan,
      'berat_badan': beratBadan,
      'tinggi_badan': tinggiBadan,
      'lingkar_kepala': lingkarKepala,
    };
  }

  factory Pemeriksaan.fromMap(Map<String, dynamic> map) {
    return Pemeriksaan(
      id: map['id'] as int?,
      anakId: map['anak_id'] as int,
      tanggalPemeriksaan: map['tanggal_pemeriksaan'] as String,
      beratBadan: (map['berat_badan'] as num).toDouble(),
      tinggiBadan: (map['tinggi_badan'] as num).toDouble(),
      lingkarKepala: (map['lingkar_kepala'] as num).toDouble(),
    );
  }
}
