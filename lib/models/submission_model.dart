// lib/models/submission_model.dart
class Submission {
  final int id;
  final String letterTypeName;
  final String letterTypeCode;
  final String status;
  final String? notes;
  final DateTime createdAt;
  final int? userId;
  final String? nomorSurat;

  // PERBAIKAN: Tambahkan properti untuk kolom baru
  final String? nik;
  final String? namaLengkap;
  final String? alamatLengkap;

  Submission({
    required this.id,
    required this.letterTypeName,
    required this.letterTypeCode,
    required this.status,
    this.notes,
    required this.createdAt,
    this.userId,
    this.nomorSurat,
    // PERBAIKAN: Tambahkan properti baru di constructor
    this.nik,
    this.namaLengkap,
    this.alamatLengkap,
  });

  // Factory constructor untuk membuat objek Submission dari JSON (Map)
  factory Submission.fromJson(Map<String, dynamic> json) {
    return Submission(
      id: json['id'],
      letterTypeName: json['jenis_surat'] ?? 'Tidak Diketahui', // Sesuaikan dengan 'jenis_surat' dari API
      letterTypeCode: json['kode_surat'] ?? 'N/A', // Sesuaikan dengan 'kode_surat' dari API
      status: json['status'] ?? 'unknown',
      notes: json['catatan_admin'], // Sesuaikan dengan 'catatan_admin' dari API
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      userId: json['user_id'],
      nomorSurat: json['nomor_surat'],

      // PERBAIKAN: Mapping data dari kolom baru
      nik: json['nik'],
      namaLengkap: json['nama_lengkap'],
      alamatLengkap: json['alamat_lengkap'],
    );
  }
}