import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../auth/auth_service.dart'; // Pastikan path ini benar
import 'app_route.dart'; // Import AppRoutes dari file yang sama

class AppPage extends StatelessWidget {
  const AppPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Menyediakan instance AuthService ke seluruh widget di bawahnya
        ChangeNotifierProvider<AuthService>(create: (_) => AuthService()),
        // Jika ada provider lain (misalnya SuratProvider, UserProvider), tambahkan di sini
        // ChangeNotifierProvider<SuratProvider>(create: (_) => SuratProvider()),
      ],
      child: MaterialApp(
        title: 'Aplikasi Surat Desa', // Judul aplikasi, muncul di task switcher
        debugShowCheckedModeBanner: false, // Menghilangkan banner "DEBUG" di pojok kanan atas

        // Menggunakan rute awal yang didefinisikan secara terpusat di AppRoutes
        initialRoute: AppRoutes.login, // Misalnya, mulai dari halaman login

        // Menggunakan generator rute terpusat untuk navigasi
        onGenerateRoute: AppRoutes.generateRoute,
      ),
    );
  }
}