import 'dart:convert';
import 'package:http/http.dart' as http;

class WalletApi {
  WalletApi(this.baseUrl, this.getToken, {this.onUnauthorized});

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

  Future<int> getBalance() async {
    final res = await _send(
      (h) => http.get(
        Uri.parse('$baseUrl/wallet'),
        headers: h,
      ),
    );

    final body = jsonDecode(res.body);

    if (res.statusCode != 200) {
      throw Exception(body['message'] ?? 'Gagal mengambil saldo');
    }

    return (body['data']['balance'] as num).toInt();
  }

  Future<int> topUp(int amount) async {
    if (amount <= 0) {
      throw Exception('Nominal harus lebih dari 0');
    }

    final res = await _send(
      (h) => http.post(
        Uri.parse('$baseUrl/wallet/topup'),
        headers: h,
        body: jsonEncode({'amount': amount}),
      ),
    );

    final body = jsonDecode(res.body);

    if (res.statusCode != 200) {
      throw Exception(body['message'] ?? 'Top up gagal');
    }

    return (body['data']['balance'] as num).toInt();
  }

  Future<int> pay(int amount, {String description = ''}) async {
    if (amount <= 0) {
      throw Exception('Nominal harus lebih dari 0');
    }

    final res = await _send(
      (h) => http.post(
        Uri.parse('$baseUrl/wallet/pay'),
        headers: h,
        body: jsonEncode({'amount': amount, 'description': description}),
      ),
    );

    final body = jsonDecode(res.body);

    if (res.statusCode != 200) {
      throw Exception(body['message'] ?? 'Pembayaran gagal');
    }

    return (body['data']['balance'] as num).toInt();
  }

  Future<List<dynamic>> getHistory() async {
    final res = await _send(
      (h) => http.get(
        Uri.parse('$baseUrl/wallet/history'),
        headers: h,
      ),
    );

    final body = jsonDecode(res.body);

    if (res.statusCode != 200) {
      throw Exception(body['message'] ?? 'Gagal mengambil riwayat');
    }

    return body['data'] as List<dynamic>;
  }
}