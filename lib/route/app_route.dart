// lib/route/app_route.dart
import 'package:flutter/material.dart';

// Import halaman-halaman yang relevan dengan aplikasi surat desa
import '../auth/login_page.dart';       // Path: lib/auth/login_page.dart
import '../auth/register_page.dart';     // Path: lib/auth/register_page.dart

// PENTING: Impor HomeBottomNavBar, BUKAN HomeScreen untuk rute utama /home
import '../widgets/bottom_nav.dart'; // Path: lib/widgets/bottom_nav.dart

// Impor halaman-halaman yang akan di-navigate oleh Bottom Nav Bar atau dari dalam Home Screen
// Pastikan path dan nama kelasnya benar
// import '../screens/home_screen.dart'; // BARIS INI DIHAPUS KARENA TIDAK DIGUNAKAN SECARA LANGSUNG DI APP_ROUTE.DART

import '../widgets/Pengajuan_surat.dart';       // Asumsi path: lib/screens/Pengajuan_surat.dart
import '../widgets/Riwayat_Pengajuan_Surat.dart'; // Asumsi path: lib/screens/Riwayat_Pengajuan_Surat.dart
import '../widgets/AccountScreen.dart';         // Asumsi path: lib/screens/AccountScreen.dart
import '../screens/form_pengajuan_screen.dart'; // Asumsi path: lib/screens/form_pengajuan_screen.dart


class AppRoutes {
  // Definisi nama-nama rute sebagai konstanta string
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home'; // Halaman utama setelah login (ini akan menjadi HomeBottomNavBar)
  static const String pengajuanSurat = '/pengajuan_surat'; // Halaman daftar jenis surat (opsional, jika diakses langsung)
  static const String riwayatPengajuanSurat = '/riwayat_pengajuan_surat'; // Halaman riwayat pengajuan (opsional, jika diakses langsung)
  static const String formPengajuan = '/form_pengajuan'; // Halaman formulir detail pengajuan
  static const String account = '/account'; // Menambahkan rute untuk AccountScreen jika diperlukan

  // Generator rute untuk menangani navigasi bernama
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return MaterialPageRoute(builder: (_) => const LoginPage());

      case register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());

      case home:
        // Rute /home sekarang akan mengembalikan HomeBottomNavBar,
        // yang di dalamnya sudah memuat HomeScreen sebagai tab pertamanya.
        return MaterialPageRoute(builder: (_) => const HomeBottomNavBar());

      case pengajuanSurat:
        return MaterialPageRoute(builder: (_) => const PengajuanSurat());

      case riwayatPengajuanSurat:
        return MaterialPageRoute(builder: (_) => const RiwayatPengajuanSurat());

      case account:
        return MaterialPageRoute(builder: (_) => const AccountScreen());

      case formPengajuan:
        // Rute ini memerlukan argumen jenisSurat dan kodeSurat
        final args = settings.arguments;
        if (args is Map<String, dynamic> && args.containsKey('jenisSurat') && args.containsKey('kodeSurat')) {
          return MaterialPageRoute(
            builder: (_) => FormPengajuanScreen(
              jenisSurat: args['jenisSurat']!,
              kodeSurat: args['kodeSurat']!,
            ),
          );
        }
        // Jika argumen tidak sesuai, arahkan ke halaman error atau login
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(
              child: Text('Error: Argumen tidak valid untuk Form Pengajuan Surat'),
            ),
          ),
        );

      default:
        // Rute default jika nama rute tidak ditemukan
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Error')),
            body: Center(
              child: Text('Maaf, rute "${settings.name}" tidak ditemukan!'),
            ),
          ),
        );
    }
  }
}