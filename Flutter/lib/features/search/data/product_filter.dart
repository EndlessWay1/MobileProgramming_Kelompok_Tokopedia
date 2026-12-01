import 'package:aplikasi_tokped/models/shopping_item.dart';

enum SortOption { relevan, termurah, termahal, ratingTertinggi }

extension SortOptionLabel on SortOption {
  String get label {
    switch (this) {
      case SortOption.relevan:
        return 'Relevan';
      case SortOption.termurah:
        return 'Termurah';
      case SortOption.termahal:
        return 'Termahal';
      case SortOption.ratingTertinggi:
        return 'Rating tertinggi';
    }
  }
}

// Menyimpan pilihan filter dan sorting yang sedang aktif
class ProductFilter {
  final SortOption sort;
  final String? category; // null = semua kategori
  final double minRating; // 0 = semua rating
  final int? minPrice; // null = tanpa batas bawah
  final int? maxPrice; // null = tanpa batas atas

  const ProductFilter({
    this.sort = SortOption.relevan,
    this.category,
    this.minRating = 0,
    this.minPrice,
    this.maxPrice,
  });

  // Jumlah filter yang lagi aktif (untuk badge di tombol)
  int get activeCount {
    var count = 0;
    if (sort != SortOption.relevan) count++;
    if (category != null) count++;
    if (minRating > 0) count++;
    if (minPrice != null || maxPrice != null) count++;
    return count;
  }

  bool get isActive => activeCount > 0;

  // Aktifin filter trs urutin
  List<ShoppingItem> apply(List<ShoppingItem> items) {
    final result = items.where((item) {
      if (category != null && item.category != category) return false;
      if (item.rating < minRating) return false;
      if (minPrice != null && item.price < minPrice!) return false;
      if (maxPrice != null && item.price > maxPrice!) return false;
      return true;
    }).toList();

    switch (sort) {
      case SortOption.termurah:
        result.sort((a, b) => a.price.compareTo(b.price));
        break;
      case SortOption.termahal:
        result.sort((a, b) => b.price.compareTo(a.price));
        break;
      case SortOption.ratingTertinggi:
        result.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case SortOption.relevan:
        break;
    }

    return result;
  }
}

String formatHarga(int price) {
  final full = (price * 1000).toString();
  final buffer = StringBuffer();
  for (var i = 0; i < full.length; i++) {
    if (i > 0 && (full.length - i) % 3 == 0) buffer.write('.');
    buffer.write(full[i]);
  }
  return 'Rp $buffer';
}