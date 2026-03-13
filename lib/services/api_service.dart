import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // ============================================
  // GANTI IP INI dengan IP komputer Anda
  // Cara cek IP: buka CMD > ketik "ipconfig"
  // Cari "IPv4 Address" di bagian WiFi/Ethernet
  // Contoh: static const String baseUrl = 'http://192.168.1.5/flutter_api';
  // JANGAN gunakan localhost / 127.0.0.1 di emulator Android
  // ============================================
  static const String baseUrl = 'http://10.200.2.16/flutter_api';

  static Future<Map<String, dynamic>> register(
      String username, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/register.php'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'username': username, 'password': password}),
          )
          .timeout(const Duration(seconds: 10));

      return jsonDecode(response.body);
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Tidak dapat terhubung ke server. Pastikan XAMPP berjalan.'
      };
    }
  }

  static Future<Map<String, dynamic>> login(
      String username, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/login.php'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'username': username, 'password': password}),
          )
          .timeout(const Duration(seconds: 10));

      return jsonDecode(response.body);
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Tidak dapat terhubung ke server. Pastikan XAMPP berjalan.'
      };
    }
  }

  static Future<Map<String, dynamic>> forgotPassword(
      String username, String newPassword) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/forgot_password.php'),
            headers: {'Content-Type': 'application/json'},
            body:
                jsonEncode({'username': username, 'new_password': newPassword}),
          )
          .timeout(const Duration(seconds: 10));

      return jsonDecode(response.body);
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Tidak dapat terhubung ke server. Pastikan XAMPP berjalan.'
      };
    }
  }
}