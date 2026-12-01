import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// Menyimpan riwayat pencarian (5 terbaru di paling atas)
class SearchHistoryController extends ChangeNotifier {
  SearchHistoryController._();
  static final SearchHistoryController instance = SearchHistoryController._();

  static const _storage = FlutterSecureStorage();
  static const _key = 'search_history';
  static const int maxItems = 5;

  List<String> _history = [];
  List<String> get history => List.unmodifiable(_history);

  // Dipanggil sekali saat HomePage dibuka
  Future<void> load() async {
    try {
      final raw = await _storage.read(key: _key);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as List;
        _history = decoded.map((e) => e.toString()).take(maxItems).toList();
      }
    } catch (e) {
      debugPrint('ERROR LOAD SEARCH HISTORY: $e');
      _history = [];
    }
    notifyListeners();
  }

  // Tambah pencarian baru
  Future<void> add(String query) async {
    final q = query.trim();
    if (q.isEmpty) return;

    // Kalau kata yang sama sudah ada, hapus dulu biar pindah ke paling atas
    _history.removeWhere((e) => e.toLowerCase() == q.toLowerCase());
    _history.insert(0, q);

    // Sisain 5 yang paling baru
    if (_history.length > maxItems) {
      _history = _history.sublist(0, maxItems);
    }

    notifyListeners();
    await _save();
  }

  // Hapus satu item
  Future<void> remove(String query) async {
    _history.remove(query);
    notifyListeners();
    await _save();
  }

  // Hapus semua
  Future<void> clear() async {
    _history = [];
    notifyListeners();
    await _storage.delete(key: _key);
  }

  Future<void> _save() async {
    await _storage.write(key: _key, value: jsonEncode(_history));
  }
}