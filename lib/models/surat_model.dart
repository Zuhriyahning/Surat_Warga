// lib/models/surat_model.dart
import 'dart:convert';

class Surat {
  final int id;
  final int userId;
  final String jenisSurat;
  final String? nomorSurat;
  final String perihal;
  final String status;
  final String tanggalPengajuan;
  final String? catatanAdmin;
  final String? filePath;
  
  // PERBAIKAN: Tambahkan properti untuk kolom baru
  final String? nik;
  final String? namaLengkap;
  final String? alamatLengkap;

  // Pertahankan kolom dataTambahan untuk data lain jika diperlukan
  final Map<String, dynamic>? dataTambahan;

  Surat({
    required this.id,
    required this.userId,
    required this.jenisSurat,
    this.nomorSurat,
    required this.perihal,
    required this.status,
    required this.tanggalPengajuan,
    this.catatanAdmin,
    this.filePath,
    // PERBAIKAN: Tambahkan properti baru di constructor
    this.nik,
    this.namaLengkap,
    this.alamatLengkap,
    this.dataTambahan,
  });

  factory Surat.fromJson(Map<String, dynamic> json) {
    return Surat(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      jenisSurat: json['jenis_surat'] as String,
      nomorSurat: json['nomor_surat'] as String?,
      perihal: json['perihal'] as String,
      status: json['status'] as String,
      tanggalPengajuan: json['created_at'] as String,
      catatanAdmin: json['catatan_admin'] as String?,
      filePath: json['file_path'] as String?,

      // PERBAIKAN: Ambil data dari kolom baru
      nik: json['nik'] as String?,
      namaLengkap: json['nama_lengkap'] as String?,
      alamatLengkap: json['alamat_lengkap'] as String?,

      // Ambil dataTambahan jika ada
      dataTambahan: json['data_tambahan'] != null
          ? json['data_tambahan'] as Map<String, dynamic>
          : null,
    );
  }

  // Metode toJson mungkin perlu disesuaikan juga
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'jenis_surat': jenisSurat,
      'nomor_surat': nomorSurat,
      'perihal': perihal,
      'status': status,
      'created_at': tanggalPengajuan,
      'catatan_admin': catatanAdmin,
      'file_path': filePath,
      'nik': nik,
      'nama_lengkap': namaLengkap,
      'alamat_lengkap': alamatLengkap,
      'data_tambahan': dataTambahan,
    };
  }
}