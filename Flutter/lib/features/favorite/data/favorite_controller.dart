import 'dart:convert';
import 'package:aplikasi_tokped/models/shopping_item.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// Menyimpan produk favorit user yang terbaru ada di paling atas
class FavoriteController extends ChangeNotifier {
  FavoriteController._();
  static final FavoriteController instance = FavoriteController._();

  static const _storage = FlutterSecureStorage();
  static const _key = 'favorites_data';

  final List<ShoppingItem> _items = [];
  List<ShoppingItem> get items => List.unmodifiable(_items);
  int get count => _items.length;

  // id dari backend dipakai sebagai penanda, kalau kosong pakai sku
  String _idOf(ShoppingItem item) => item.id.isNotEmpty ? item.id : item.sku;

  bool isFavorite(ShoppingItem item) {
    final id = _idOf(item);
    return _items.any((e) => _idOf(e) == id);
  }

  // Dipanggil sekali di main() supaya favorit yang tersimpan ke load
  Future<void> init() async {
    try {
      final raw = await _storage.read(key: _key);
      if (raw == null || raw.trim().isEmpty) return;

      final decoded = jsonDecode(raw) as List;
      _items.clear();
      for (final e in decoded) {
        _items.add(ShoppingItem.fromJson(Map<String, dynamic>.from(e as Map)));
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Gagal memuat favorit: $e');
      _items.clear();
    }
  }

  Future<bool> toggle(ShoppingItem item) async {
    final id = _idOf(item);
    final index = _items.indexWhere((e) => _idOf(e) == id);

    final bool nowFavorite;
    if (index >= 0) {
      _items.removeAt(index);
      nowFavorite = false;
    } else {
      _items.insert(0, item);
      nowFavorite = true;
    }

    notifyListeners();
    await _save();
    return nowFavorite;
  }

  // Dipanggil waktu logout 
  void resetMemory() {
    _items.clear();
    notifyListeners();
  }

  Future<void> _save() async {
    await _storage.write(
      key: _key,
      value: jsonEncode(_items.map((e) => e.toJson()).toList()),
    );
  }
}