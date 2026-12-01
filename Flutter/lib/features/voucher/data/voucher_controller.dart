import 'dart:convert';
import 'package:http/http.dart' as http;
import 'voucher.dart';

class AlreadySpunException implements Exception {
  final String message;
  AlreadySpunException(this.message);
}

class VoucherApi {
  VoucherApi(this.baseUrl, this.getToken);
  final String baseUrl;
  final Future<String?> Function() getToken;

  Future<Map<String, String>> _headers() async => {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${await getToken()}',
      };

  Future<Voucher> spin() async {
    final res = await http.post(Uri.parse('$baseUrl/vouchers/spin'), headers: await _headers());
    final body = jsonDecode(res.body);
    if (res.statusCode == 429) throw AlreadySpunException(body['message']);
    if (res.statusCode != 200) throw Exception(body['message'] ?? 'Gagal spin');
    return Voucher.fromJson(body['voucher']);
  }

  Future<List<Voucher>> myVouchers() async {
    final res = await http.get(Uri.parse('$baseUrl/vouchers/my'), headers: await _headers());
    if (res.statusCode != 200) throw Exception('Gagal memuat voucher');
    return (jsonDecode(res.body)['vouchers'] as List).map((e) => Voucher.fromJson(e)).toList();
  }
}