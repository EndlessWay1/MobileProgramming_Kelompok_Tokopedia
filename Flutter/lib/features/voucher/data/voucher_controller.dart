import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:aplikasi_tokped/features/profile/data/secure_storage.dart';
import 'voucher.dart';

class VoucherCounter extends ChangeNotifier {
  VoucherCounter._();
  static final VoucherCounter instance = VoucherCounter._();

  int _count = 0;
  int get count => _count;

  void setFromList(List<Voucher> list) {
    final now = DateTime.now();
    final active =
        list.where((v) => v.status == 'unused' && v.expiresAt.isAfter(now)).length;
    if (active == _count) return;
    _count = active;
    notifyListeners();
  }

  void reset() {
    if (_count == 0) return;
    _count = 0;
    notifyListeners();
  }

  Future<void> refresh(VoucherApi api) async {
    try {
      setFromList(await api.myVouchers());
    } catch (_) {
    }
  }
}

class AlreadySpunException implements Exception {
  final String message;
  AlreadySpunException(this.message);
}

class SpinCooldown {
  SpinCooldown._();

  static const Duration cooldown = Duration(days: 1);
  static const _storage = FlutterSecureStorage();

  static Future<String> _key() async {
    final username = (await ProfileStorage.getUsername())?.trim() ?? '';
    return 'voucher_last_spin_$username';
  }

  static Future<DateTime?> load() async {
    final raw = await _storage.read(key: await _key());
    return raw == null ? null : DateTime.tryParse(raw);
  }

  static Future<void> save(DateTime time) async {
    await _storage.write(key: await _key(), value: time.toIso8601String());
  }
}

class VoucherApi {
  VoucherApi(this.baseUrl, this.getToken, {this.onUnauthorized});
  final String baseUrl;
  final Future<String?> Function() getToken;

  final Future<void> Function()? onUnauthorized;

  Future<Map<String, String>> _authHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<http.Response> _send(
    Future<http.Response> Function(Map<String, String> headers) call,
  ) async {
    var res = await call(await _authHeaders());
    if (res.statusCode == 401 && onUnauthorized != null) {
      await onUnauthorized!();
      res = await call(await _authHeaders());
    }
    return res;
  }

  Future<Voucher> spin() async {
    final res = await _send(
      (h) => http.post(Uri.parse('$baseUrl/vouchers/spin'), headers: h),
    );
    final body = jsonDecode(res.body);
    if (res.statusCode == 429) throw AlreadySpunException(body['message']);
    if (res.statusCode == 201 || res.statusCode == 200) {
      return Voucher.fromJson(body['voucher']);
    }
    throw Exception(body['message'] ?? 'Gagal spin');
  }

  Future<List<Voucher>> myVouchers() async {
    final res = await _send(
      (h) => http.get(Uri.parse('$baseUrl/vouchers/my'), headers: h),
    );
    if (res.statusCode != 200) throw Exception('Gagal memuat voucher');
    return (jsonDecode(res.body)['vouchers'] as List)
        .map((e) => Voucher.fromJson(e))
        .toList();
  }
}