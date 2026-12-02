import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:aplikasi_tokped/features/profile/data/secure_storage.dart';
import 'voucher.dart';

// Jumlah & daftar voucher aktif milik user, dipakai homepage, cart, checkout
class VoucherCounter extends ChangeNotifier {
  VoucherCounter._();
  static final VoucherCounter instance = VoucherCounter._();

  VoucherApi? api;

  List<Voucher> _active = [];
  List<Voucher> get active => List.unmodifiable(_active);
  int get count => _active.length;

  void setFromList(List<Voucher> list) {
    final now = DateTime.now();
    _active = list
        .where((v) => v.status == 'unused' && v.expiresAt.isAfter(now))
        .toList();
    VoucherSelection.instance.prune(_active);
    notifyListeners();
  }

  void reset() {
    _active = [];
    VoucherSelection.instance.clear();
    notifyListeners();
  }

  Future<void> refresh(VoucherApi api) async {
    try {
      setFromList(await api.myVouchers());
    } catch (_) {
    }
  }
}

class VoucherDiscount {
  final Voucher voucher;
  final int base; 
  final int amount; 
  VoucherDiscount(this.voucher, this.base, this.amount);
}

// Voucher yang dipilih user (1 voucher 1 kategori)
class VoucherSelection extends ChangeNotifier {
  VoucherSelection._();
  static final VoucherSelection instance = VoucherSelection._();

  final Map<String, Voucher> _byCategory = {};

  static String key(String category) => category.trim().toLowerCase();

  bool isSelected(Voucher v) => _byCategory[key(v.category)]?.id == v.id;

  void toggle(Voucher v) {
    final k = key(v.category);
    if (isSelected(v)) {
      _byCategory.remove(k);
    } else {
      _byCategory[k] = v;
    }
    notifyListeners();
  }

  void clear() {
    if (_byCategory.isEmpty) return;
    _byCategory.clear();
    notifyListeners();
  }

  void prune(List<Voucher> active) {
    final ids = active.map((v) => v.id).toSet();
    _byCategory.removeWhere((_, v) => !ids.contains(v.id));
  }

  List<VoucherDiscount> discounts(Map<String, int> categoryTotals) {
    final result = <VoucherDiscount>[];
    _byCategory.forEach((k, v) {
      final base = categoryTotals[k] ?? 0;
      if (base <= 0) return;
      result.add(VoucherDiscount(v, base, base * v.discountPercent ~/ 100));
    });
    return result;
  }

  int totalDiscount(Map<String, int> categoryTotals) =>
      discounts(categoryTotals).fold(0, (s, d) => s + d.amount);
}

class SpinCooldown {
  SpinCooldown._();

  static const _storage = FlutterSecureStorage();

  static Duration remaining(DateTime? last) {
    if (last == null) return Duration.zero;
    const wib = Duration(hours: 7);
    final now = DateTime.now().toUtc().add(wib);
    final lastWib = last.toUtc().add(wib);
    final sameDay = now.year == lastWib.year &&
        now.month == lastWib.month &&
        now.day == lastWib.day;
    if (!sameDay) return Duration.zero;
    return DateTime.utc(now.year, now.month, now.day + 1).difference(now);
  }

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

class AlreadySpunException implements Exception {
  final String message;
  AlreadySpunException(this.message);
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

  Future<void> useVouchers(List<String> ids) async {
    final res = await _send(
      (h) => http.post(
        Uri.parse('$baseUrl/vouchers/use'),
        headers: h,
        body: jsonEncode({'voucherIds': ids}),
      ),
    );
    if (res.statusCode != 200) {
      throw Exception(jsonDecode(res.body)['message'] ?? 'Gagal memakai voucher');
    }
  }
}