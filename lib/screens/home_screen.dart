import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../auth/auth_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? userName;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    String? name = await authService.getUserName();

    if (!mounted) return;

    setState(() {
      userName = name ?? 'Pengguna';
    });
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF3D90D7);

    return Consumer<AuthService>(
      builder: (context, authService, child) {
        return Scaffold(
          backgroundColor: Colors.grey[100],
          appBar: AppBar(
            title: const Text(
              'Beranda',
              style:
                  TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            backgroundColor: primaryColor,
            elevation: 0,
            automaticallyImplyLeading: false,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Sambutan
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.waving_hand,
                        color: Colors.orange, size: 32),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Selamat datang kembali,\n${userName ?? 'Pengguna'} 👋',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: primaryColor,
                              height: 1.4,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  'Berikut adalah informasi umum mengenai desa Anda:',
                  style: TextStyle(fontSize: 16, color: Colors.black54),
                ),
                const SizedBox(height: 24),

                // Kartu Informasi
                _buildInfoCard(
                  icon: Icons.location_city,
                  title: 'Nama Desa',
                  content: 'Desa Pucangsari',
                  color: primaryColor,
                ),
                _buildInfoCard(
                  icon: Icons.map_outlined,
                  title: 'Kecamatan',
                  content: 'Kecamatan Purwodadi',
                  color: primaryColor,
                ),
                _buildInfoCard(
                  icon: Icons.location_on_outlined,
                  title: 'Alamat Kantor Desa',
                  content:
                      'Jl. Raya Pucang Sari, Purwodadi, Pesantren, Pucang Sari, Pasuruan, Jawa Timur 67163, Indonesia',
                  color: primaryColor,
                ),
                _buildInfoCard(
                  icon: Icons.access_time,
                  title: 'Jam Pelayanan',
                  content: 'Senin - Jumat, 08.00 - 15.00 WIB',
                  color: primaryColor,
                ),
                _buildInfoCard(
                  icon: Icons.flag_outlined,
                  title: 'Visi & Misi Desa',
                  content:
                      'Mewujudkan desa yang mandiri, transparan, dan sejahtera melalui pelayanan publik yang prima dan pembangunan berkelanjutan.',
                  color: primaryColor,
                ),
                const SizedBox(height: 30),

                // Informasi versi aplikasi
                Center(
                  child: Column(
                    children: [
                      Text(
                        'Aplikasi Pelayanan Desa',
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                      Text(
                        'Versi 1.0.0',
                        style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String content,
    required Color color,
  }) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    content,
                    style: const TextStyle(fontSize: 14, color: Colors.black87),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
