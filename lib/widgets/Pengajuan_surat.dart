import 'package:flutter/material.dart';
import '../screens/form_pengajuan_screen.dart';

class PengajuanSurat extends StatelessWidget {
  const PengajuanSurat({super.key});

  final List<Map<String, String>> jenisSurat = const [
    {
      'nama': 'Surat Keterangan Usaha',
      'deskripsi': 'Diperlukan untuk pendirian atau legalitas usaha.',
      'kode': 'SKU',
      'icon': 'business',
    },
    {
      'nama': 'Surat Keterangan Domisili',
      'deskripsi': 'Bukti resmi tempat tinggal seseorang di desa.',
      'kode': 'SKD',
      'icon': 'home',
    },
    {
      'nama': 'Surat Pengantar Nikah',
      'deskripsi': 'Surat pengantar untuk keperluan pernikahan di KUA.',
      'kode': 'SPN',
      'icon': 'favorite',
    },
    {
      'nama': 'Surat Keterangan Kematian',
      'deskripsi': 'Melaporkan dan mendapatkan keterangan kematian warga.',
      'kode': 'SKK',
      'icon': 'heart_broken',
    },
    {
      'nama': 'Surat Keterangan Tidak Mampu (SKTM)',
      'deskripsi': 'Diperlukan untuk bantuan sosial atau keringanan biaya.',
      'kode': 'SKTM',
      'icon': 'money_off',
    },
    {
      'nama': 'Surat Izin Keramaian',
      'deskripsi':
          'Diperlukan untuk mengadakan acara yang melibatkan banyak orang.',
      'kode': 'SIK',
      'icon': 'groups',
    },
  ];

  IconData _getIconData(String iconName) {
    const iconMap = {
      'business': Icons.business,
      'home': Icons.home,
      'favorite': Icons.favorite,
      'heart_broken': Icons.heart_broken,
      'money_off': Icons.money_off,
      'groups': Icons.groups,
    };
    return iconMap[iconName] ?? Icons.description;
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF3D90D7);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Pengajuan Surat Baru',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        elevation: 4,
      ),
      body: Container(
        color: Colors.grey[100],
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pilih jenis surat yang ingin kamu ajukan:',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: jenisSurat.length,
                itemBuilder: (context, index) {
                  final surat = jenisSurat[index];
                  return Card(
                    elevation: 3,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => FormPengajuanScreen(
                              jenisSurat: surat['nama']!,
                              kodeSurat: surat['kode']!,
                            ),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: primaryColor.withOpacity(0.15),
                              radius: 26,
                              child: Icon(
                                _getIconData(surat['icon'] ?? ''),
                                size: 28,
                                color: primaryColor,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    surat['nama']!,
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    surat['deskripsi']!,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[700],
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_ios,
                              size: 18,
                              color: Colors.grey,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
