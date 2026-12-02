import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:aplikasi_tokped/config.dart';
import 'package:aplikasi_tokped/features/profile/data/secure_storage.dart';

// Menghubungkan akun lokal (RegisterPage / ProfileStorage) ke akun di backend.
// Tidak ada halaman login baru: saat voucher butuh token, akun lokal yang
// sudah ada otomatis di-login (atau didaftarkan sekali) ke backend.
class AuthController {
  AuthController._() {
    // login / logout / daftar ulang -> token lama tidak berlaku lagi
    ProfileStorage.profileVersion.addListener(_onProfileChanged);
  }
  static final AuthController instance = AuthController._();

  static const _storage = FlutterSecureStorage();
  static const _kToken = 'auth_token';

  String? _token;
  Future<String?>? _pending;

  void _onProfileChanged() {
    _token = null;
    _pending = null;
    _storage.delete(key: _kToken);
  }

  // Dibuang kalau server menolak token (mis. sudah tidak valid)
  Future<void> invalidate() async {
    _token = null;
    await _storage.delete(key: _kToken);
  }

  // Token untuk header Authorization. null kalau belum punya akun lokal.
  Future<String?> getToken() {
    final running = _pending;
    if (running != null) return running;

    final future = _resolve().whenComplete(() => _pending = null);
    _pending = future;
    return future;
  }

  Future<String?> _resolve() async {
    var token = _token ?? await _storage.read(key: _kToken);
    if (token != null && !_isExpired(token)) {
      _token = token;
      return token;
    }

    final username = (await _storage.read(key: 'username'))?.trim() ?? '';
    final email = (await _storage.read(key: 'email'))?.trim() ?? '';
    final password = await _storage.read(key: 'password') ?? '';
    if (username.isEmpty || email.isEmpty || password.isEmpty) return null;

    // 1) coba login; 2) kalau akunnya belum ada di backend, daftarkan
    token = await _request('login', {'email': email, 'password': password});
    token ??= await _request('register', {
      'name': username,
      'email': email,
      'password': password,
    });
    if (token == null) return null;

    await _storage.write(key: _kToken, value: token);
    _token = token;
    return token;
  }

  Future<String?> _request(String path, Map<String, String> data) async {
    final res = await http.post(
      Uri.parse('${AppConfig.baseUrl}/api/auth/$path'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );
    if (res.statusCode != 200 && res.statusCode != 201) return null;
    return jsonDecode(res.body)['token'] as String?;
  }

  bool _isExpired(String token) {
    try {
      final parts = token.split('.');
      final payload = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      );
      final exp = (payload['exp'] as num).toInt();
      return DateTime.now().millisecondsSinceEpoch ~/ 1000 >= exp - 60;
    } catch (_) {
      return true;
    }
  }
}