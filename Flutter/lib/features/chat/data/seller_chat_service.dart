import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:aplikasi_tokped/core/secrets.dart';
import 'package:aplikasi_tokped/features/checkout/presentation/widgets/product_card.dart'
show formatRp;

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime time;

  ChatMessage({required this.text, required this.isUser, DateTime? time})
      : time = time ?? DateTime.now();
}

// Data produk yang dikirim sebagai konteks ke chatbot penjual
class ChatProductInfo {
  final String title;
  final String brand;
  final String category;
  final String sku;
  final String description;
  final String thumbnail;
  final int price;
  final int discountedPrice;
  final int discountPercentage;
  final int stock;
  final double rating;

  const ChatProductInfo({
    required this.title,
    required this.brand,
    required this.category,
    required this.sku,
    required this.description,
    required this.thumbnail,
    required this.price,
    required this.discountedPrice,
    required this.discountPercentage,
    required this.stock,
    required this.rating,
  });

  String get sellerName => 'Toko $brand';
}

class SellerChatService {
  // API key dibaca dari lib/core/secrets.dart
  static const String _geminiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: Secrets.geminiApiKey,
  );
  static const String _geminiModel = String.fromEnvironment(
    'GEMINI_MODEL',
    defaultValue: 'gemini-3.5-flash-lite',
  );

  static bool get usesAi =>
      _geminiKey.isNotEmpty && _geminiKey != 'TEMPEL_API_KEY_KAMU_DI_SINI';

  static String _rp(int ribuan) => 'Rp ${formatRp(ribuan * 1000)}';

  static String greeting(ChatProductInfo p) =>
      'Halo kak! 👋 Selamat datang di ${p.sellerName}. '
      'Ada yang bisa kami bantu soal "${p.title}"?';

  static Future<String> reply({
    required ChatProductInfo product,
    required List<ChatMessage> history,
  }) async {
    final lastUserText = history.lastWhere((m) => m.isUser).text;

    if (usesAi) {
      try {
        return await _askGemini(product, history);
      } catch (e) {
        debugPrint('Gemini gagal, pakai balasan lokal: $e');
      }
    }

    // simulasi penjual sedang mengetik
    final delay = 900 + (lastUserText.length * 15).clamp(0, 700);
    await Future.delayed(Duration(milliseconds: delay));
    return _localReply(product, lastUserText);
  }


  static String _systemPrompt(ChatProductInfo p) => '''
    Kamu adalah admin ${p.sellerName} di aplikasi marketplace. Kamu sedang membalas chat calon pembeli yang bertanya tentang satu produk.

    Data produk (satu-satunya sumber fakta):
    - Nama: ${p.title}
    - Brand: ${p.brand}
    - Kategori: ${p.category}
    - SKU: ${p.sku}
    - Harga normal: ${_rp(p.price)}
    - Diskon: ${p.discountPercentage}%
    - Harga setelah diskon: ${_rp(p.discountedPrice)}
    - Stok tersedia: ${p.stock} pcs
    - Rating: ${p.rating.toStringAsFixed(1)} dari 5
    - Deskripsi: ${p.description}

    Aturan:
    - Balas dalam Bahasa Indonesia yang ramah, santai tapi sopan, panggil pembeli "kak".
    - Jawab singkat (maksimal 2-3 kalimat), boleh pakai 1 emoji.
    - Jangan mengarang informasi yang tidak ada di data (garansi, ongkir, estimasi tiba, warna, ukuran, dll). Kalau tidak tahu, katakan akan dicek dulu atau arahkan ke halaman checkout / deskripsi produk.
    - Harga sudah final, tidak bisa nego. Tolak dengan sopan dan sebutkan diskon yang sudah berlaku jika ada.
    - Kalau ditanya hal di luar produk atau toko, arahkan kembali dengan sopan ke produk ini.
''';

  // Ambil 12 pesan terakhir. API mewajibkan pesan pertama dari user,
  static List<ChatMessage> _recent(List<ChatMessage> history) {
    final recent = history.length > 12
        ? history.sublist(history.length - 12)
        : List<ChatMessage>.from(history);
    while (recent.isNotEmpty && !recent.first.isUser) {
      recent.removeAt(0);
    }
    return recent;
  }

  // API Gemini
  static Future<String> _askGemini(
    ChatProductInfo product,
    List<ChatMessage> history,
  ) async {
    final recent = _recent(history);

    final res = await http
        .post(
          Uri.parse(
            'https://generativelanguage.googleapis.com/v1beta/models/'
            '$_geminiModel:generateContent',
          ),
          headers: {
            'content-type': 'application/json',
            'x-goog-api-key': _geminiKey,
          },
          body: jsonEncode({
            'systemInstruction': {
              'parts': [
                {'text': _systemPrompt(product)},
              ],
            },
            'contents': [
              for (final m in recent)
                {
                  'role': m.isUser ? 'user' : 'model',
                  'parts': [
                    {'text': m.text},
                  ],
                },
            ],
            'generationConfig': {'maxOutputTokens': 300, 'temperature': 0.7},
          }),
        )
        .timeout(const Duration(seconds: 25));

    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}: ${res.body}');
    }

    final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final parts = (data['candidates'] as List).first['content']['parts'] as List;
    final text = parts
        .map((p) => (p['text'] ?? '') as String)
        .join('\n')
        .trim();

    if (text.isEmpty) throw Exception('Balasan kosong');
    return text;
  }

  // Balasan setingan kalau API gemininya ga aktif
  static String _localReply(ChatProductInfo p, String input) {
    final t = input.toLowerCase();
    bool has(List<String> keys) => keys.any(t.contains);

    if (has(['terima kasih', 'makasih', 'thanks', 'thank you', 'trims'])) {
      return 'Sama-sama kak! 😊 Kalau ada pertanyaan lain, langsung chat aja ya.';
    }
    if (has(['stok', 'stock', 'ready', 'tersedia', 'masih ada'])) {
      return p.stock > 0
          ? 'Stok "${p.title}" masih ada ${p.stock} pcs ya kak, ready untuk diproses 😊'
          : 'Mohon maaf kak, stok "${p.title}" sedang habis.';
    }
    if (has(['harga', 'berapa', 'price'])) {
      return p.discountPercentage > 0
          ? 'Harganya ${_rp(p.discountedPrice)} kak (diskon ${p.discountPercentage}% dari ${_rp(p.price)}).'
          : 'Harganya ${_rp(p.price)} kak.';
    }
    if (has(['kirim', 'ongkir', 'pengiriman', 'resi', 'sampai', 'kurir'])) {
      return 'Estimasi dan ongkos kirim akan muncul otomatis di halaman checkout ya kak, '
          'tinggal sesuaikan dengan alamat tujuan 📦';
    }
    if (has(['garansi', 'original', 'asli', 'ori', 'kualitas'])) {
      return 'Produk ini dari brand ${p.brand} dengan rating ${p.rating.toStringAsFixed(1)}/5 kak ⭐ '
          'Detail lengkapnya bisa dicek di deskripsi produk ya.';
    }
    if (has(['spesifikasi', 'spek', 'bahan', 'detail', 'deskripsi', 'fitur', 'info'])) {
      final d = p.description;
      final short = d.length > 170 ? '${d.substring(0, 170)}...' : d;
      return 'Ini detail "${p.title}" kak: $short';
    }
    if (has(['rating', 'review', 'ulasan', 'bagus'])) {
      return 'Rating produk ini ${p.rating.toStringAsFixed(1)} dari 5 kak ⭐';
    }
    if (has(['halo', 'hai', 'hallo', 'hi ', 'pagi', 'siang', 'sore', 'malam', 'permisi']) ||
        t.trim() == 'hi') {
      return 'Halo kak! 👋 Ada yang ingin ditanyakan soal "${p.title}"?';
    }
    return 'Baik kak, aku bantu ya 😊 Kakak bisa tanya soal stok, harga, spesifikasi, '
        'atau pengiriman untuk "${p.title}".';
  }
}