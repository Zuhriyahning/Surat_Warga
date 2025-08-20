// lib/widgets/Riwayat_Pengajuan_Surat.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/surat_model.dart';
import 'package:url_launcher/url_launcher.dart';

class RiwayatPengajuanSurat extends StatefulWidget {
  const RiwayatPengajuanSurat({super.key});

  @override
  State<RiwayatPengajuanSurat> createState() => _RiwayatPengajuanSuratState();
}

class _RiwayatPengajuanSuratState extends State<RiwayatPengajuanSurat> {
  late Future<List<Surat>> _futureSuratList;

  @override
  void initState() {
    super.initState();
    _futureSuratList = fetchSuratList();
  }

  Future<List<Surat>> fetchSuratList() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token == null) {
      throw Exception('Autentikasi diperlukan untuk melihat riwayat surat.');
    }

    final response = await http.get(
      Uri.parse('http://127.0.0.1:8000/api/surats'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      Map<String, dynamic> jsonResponse = json.decode(response.body);
      if (jsonResponse.containsKey('data') && jsonResponse['data'] is List) {
        List<dynamic> suratsData = jsonResponse['data'];
        return suratsData.map((jsonItem) => Surat.fromJson(jsonItem)).toList();
      } else {
        throw Exception(
            'Format respons API tidak valid: Kunci "data" tidak ditemukan atau bukan array.');
      }
    } else if (response.statusCode == 401) {
      throw Exception('Tidak terautentikasi. Silakan login kembali.');
    } else {
      final errorBody = json.decode(response.body);
      throw Exception(
          'Gagal memuat data surat: ${response.statusCode} - ${errorBody['message'] ?? 'Unknown Error'}');
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'selesai':
        return Colors.green;
      case 'approved':
      case 'diproses':
        return Colors.blue;
      case 'pending':
      case 'menunggu verifikasi':
        return Colors.orange;
      case 'rejected':
      case 'ditolak':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'selesai':
        return Icons.check_circle;
      case 'approved':
      case 'diproses':
        return Icons.hourglass_top;
      case 'pending':
      case 'menunggu verifikasi':
        return Icons.info_outline;
      case 'rejected':
      case 'ditolak':
        return Icons.cancel;
      default:
        return Icons.help_outline;
    }
  }

  String _translateStatus(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Menunggu Verifikasi';
      case 'approved':
        return 'Disetujui';
      case 'rejected':
        return 'Ditolak';
      case 'completed':
        return 'Selesai';
      default:
        return status;
    }
  }

  Future<void> _launchURL(String url) async {
    final fullUrl = 'http://127.0.0.1:8000/storage/$url';

    if (await canLaunchUrl(Uri.parse(fullUrl))) {
      await launchUrl(Uri.parse(fullUrl));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Tidak dapat membuka URL: $fullUrl')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Pengajuan Surat'),
        backgroundColor: const Color(0xFF3D90D7),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: FutureBuilder<List<Surat>>(
        future: _futureSuratList,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline,
                        color: Colors.red, size: 50),
                    const SizedBox(height: 10),
                    Text(
                      'Terjadi kesalahan: ${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red, fontSize: 16),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _futureSuratList = fetchSuratList();
                        });
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba Lagi'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3D90D7),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_outlined, color: Colors.grey, size: 50),
                  SizedBox(height: 10),
                  Text(
                    'Belum ada riwayat pengajuan surat.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          final riwayatSurat = snapshot.data!;

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {
                _futureSuratList = fetchSuratList();
              });
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: riwayatSurat.length,
              itemBuilder: (context, index) {
                final surat = riwayatSurat[index];
                final displayedStatus = _translateStatus(surat.status);

                return Card(
                  elevation: 4,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                surat.jenisSurat,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF3D90D7),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: _getStatusColor(surat.status)
                                    .withOpacity(0.15),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    _getStatusIcon(surat.status),
                                    color: _getStatusColor(surat.status),
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    displayedStatus,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: _getStatusColor(surat.status),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'ID Pengajuan: ${surat.id}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[700],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tanggal Pengajuan: ${surat.tanggalPengajuan.isNotEmpty ? DateFormat('dd MMMM yyyy, HH:mm').format(DateTime.parse(surat.tanggalPengajuan)) : 'Tidak Tersedia'}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[700],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Nomor Surat: ${surat.nomorSurat ?? 'Belum Ada'}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[700],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Perihal: ${surat.perihal}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[700],
                          ),
                        ),
                        if (surat.catatanAdmin != null &&
                            surat.catatanAdmin!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Divider(height: 16, thickness: 1),
                                Text(
                                  'Catatan Admin:',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey[800],
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  surat.catatanAdmin!,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontStyle: FontStyle.italic,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (surat.filePath != null &&
                            surat.filePath!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: ElevatedButton.icon(
                              onPressed: () {
                                _launchURL(surat.filePath!);
                              },
                              icon: const Icon(Icons.download),
                              label: const Text('Unduh Surat Resmi'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF3D90D7),
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
