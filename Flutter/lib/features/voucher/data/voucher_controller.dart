import 'dart:convert';
import 'package:http/http.dart' as http;
import 'voucher.dart';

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
}