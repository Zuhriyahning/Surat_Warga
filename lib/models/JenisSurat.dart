class JenisSurat {
  final String nama;
  final String deskripsi;
  final String kode;
  final String icon;

  const JenisSurat({
    required this.nama,
    required this.deskripsi,
    required this.kode,
    required this.icon,
  });

  // Jika data nanti dari API (Map), tambahkan factory:
  factory JenisSurat.fromJson(Map<String, dynamic> json) {
    return JenisSurat(
      nama: json['nama'],
      deskripsi: json['deskripsi'],
      kode: json['kode'],
      icon: json['icon'],
    );
  }

  Map<String, dynamic> toJson() => {
        'nama': nama,
        'deskripsi': deskripsi,
        'kode': kode,
        'icon': icon,
      };
}
