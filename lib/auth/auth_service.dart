import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart'; // Untuk ChangeNotifier

// Ganti ini dengan IP lokal Laravel yang benar di perangkat/emulator
// const String baseUrl = 'http://127.0.0.1:8000/api';
const String baseUrl = 'http://192.168.39.31/api';

class AuthService extends ChangeNotifier {
  String _token = '';
  String? _userName;
  int? _userId; // <--- TAMBAHKAN INI

  String get token => _token;
  String? get userName => _userName;
  int? get userId => _userId; // <--- TAMBAHKAN GETTER INI

  AuthService() {
    _loadAuthData();
  }

  Future<void> _loadAuthData() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token') ?? '';
    _userName = prefs.getString('userName');
    // Memuat userId dari SharedPreferences
    _userId = prefs.getInt('userId'); // <--- TAMBAHKAN INI

    if (_token.isNotEmpty) {
      print('AuthService: Token ditemukan saat start: $_token');
      print('AuthService: User ID ditemukan saat start: $_userId'); // Debug
    } else {
      print('AuthService: Tidak ada token ditemukan saat start.');
    }
  }

  Future<Map<String, dynamic>> register(String email, String password) async {
    try {
      if (email.isEmpty || password.isEmpty) {
        return {'success': false, 'message': 'Email dan password wajib diisi.'};
      }

      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
          'name': email.split('@')[0],
        }),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'message': 'Registrasi berhasil',
          'data': data,
        };
      } else if (response.statusCode == 422) {
        final error = jsonDecode(response.body);
        print('Register Error 422: $error');
        return {
          'success': false,
          'message': error['message'] ?? 'Validasi gagal',
        };
      } else {
        final error = jsonDecode(response.body);
        print('Register Error ${response.statusCode}: $error');
        return {
          'success': false,
          'message':
              error['message'] ?? 'Gagal registrasi (${response.statusCode})',
        };
      }
    } catch (e) {
      print('Register Exception: $e');
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      print('AuthService: Mencoba login ke: $baseUrl/login');
      print('AuthService: Mengirim email: $email, password: $password');

      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      print('AuthService: Respons Status: ${response.statusCode}');
      print('AuthService: Respons Body: ${response.body}');

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final prefs = await SharedPreferences.getInstance();

        _token = body['token'] as String;
        await prefs.setString('auth_token', _token);

        _userName = body['user']?['name'] as String? ?? email.split('@')[0];
        await prefs.setString('userName', _userName!);

        // Mendapatkan dan menyimpan userId dari respons API
        // Asumsi respons JSON dari Laravel memiliki struktur:
        // { "token": "...", "user": { "id": 1, "name": "...", "email": "..." } }
        _userId = body['user']?['id'] as int?; // <--- TAMBAHKAN INI

        if (_userId != null) {
          await prefs.setInt('userId', _userId!); // <--- SIMPAN userId
          print('AuthService: User ID disimpan: $_userId'); // Debug
        } else {
          print(
            'AuthService: User ID tidak ditemukan dalam respons login.',
          ); // Debug
        }

        notifyListeners();
        print('AuthService: Login berhasil! Token disimpan: $_token');
        return {'success': true, 'data': body};
      } else {
        final errorBody = jsonDecode(response.body);
        print(
          'AuthService: Login gagal. Status Code: ${response.statusCode}, Pesan: ${errorBody['message'] ?? 'Unknown'}',
        );
        return {
          'success': false,
          'message':
              errorBody['message'] ?? 'Login gagal (${response.statusCode})',
        };
      }
    } catch (e) {
      print('AuthService: Terjadi kesalahan saat login (catch block): $e');
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  Future<Map<String, dynamic>> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null || token.isEmpty) {
        _token = '';
        _userName = null;
        _userId = null; // <--- RESET userId SAAT LOGOUT
        notifyListeners();
        print('AuthService: Token tidak ditemukan saat logout.');
        return {'success': false, 'message': 'Token tidak ditemukan'};
      }

      print('AuthService: Mencoba logout dengan token: $token');

      final response = await http.post(
        Uri.parse('$baseUrl/logout'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('AuthService: Logout Respons Status: ${response.statusCode}');
      print('AuthService: Logout Respons Body: ${response.body}');

      if (response.statusCode == 200 ||
          response.statusCode == 401 ||
          response.statusCode == 419) {
        await prefs.remove('auth_token');
        await prefs.remove('userName');
        await prefs.remove('userId'); // <--- HAPUS userId DARI PREFS
        _token = '';
        _userName = null;
        _userId = null; // <--- RESET userId SAAT LOGOUT
        notifyListeners();
        print('AuthService: Logout berhasil dan token dihapus.');
        return {'success': true, 'message': 'Logout berhasil'};
      } else {
        final errorBody = jsonDecode(response.body);
        print(
          'AuthService: Logout gagal di server. Pesan: ${errorBody['message'] ?? 'Unknown'}',
        );
        return {'success': false, 'message': 'Logout gagal di server'};
      }
    } catch (e) {
      print('AuthService: Kesalahan saat logout (catch block): $e');
      return {'success': false, 'message': 'Kesalahan saat logout: $e'};
    }
  }

  Future<String?> getUserName() async {
    if (_userName == null || _token.isEmpty) {
      await _loadAuthData();
    }
    return _userName;
  }

  // Metode baru untuk mendapatkan token langsung dari SharedPreferences, jika diperlukan di luar ChangeNotifier
  Future<String?> getAuthTokenFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  bool isAuthenticated() {
    return _token.isNotEmpty;
  }
}
