import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart'; // Digunakan untuk mengelola state seperti AuthService

// Import hanya yang benar-benar digunakan di file ini
import './route/app_route.dart'; // Diperlukan untuk AppRoutes.generateRoute dan initialRoute
import './auth/auth_service.dart'; // Diperlukan karena AuthService di-provide di sini

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => AuthService(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);

    return MaterialApp(
      title: 'Aplikasi Surat Digital',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xff35573B),
          primary: const Color(0xff35573B),
        ),
        useMaterial3: true,
        textTheme: GoogleFonts.latoTextTheme(),
      ),
      
      // Menentukan rute awal aplikasi berdasarkan status otentikasi
      initialRoute: authService.token.isNotEmpty ? AppRoutes.home : AppRoutes.register,
      
      onGenerateRoute: AppRoutes.generateRoute,
    );
  }
}