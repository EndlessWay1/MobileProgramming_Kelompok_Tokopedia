import 'package:flutter/material.dart';
import 'package:aplikasi_tokped/core/app_colors.dart';
import 'package:aplikasi_tokped/features/search/data/product_filter.dart';
import 'dart:math' as math;

// Tampilkan bottom sheet, hasilnya ProductFilter baru (null kalau ditutup)
Future<ProductFilter?> showFilterSheet(
  BuildContext context, {
  required ProductFilter current,
  required List<String> categories,
  required int maxPrice,
}) {
  return showModalBottomSheet<ProductFilter>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _FilterSheet(
      current: current,
      categories: categories,
      maxPrice: maxPrice,
    ),
  );
}

class _FilterSheet extends StatefulWidget {
  final ProductFilter current;
  final List<String> categories;
  final int maxPrice;

  const _FilterSheet({
    required this.current,
    required this.categories,
    required this.maxPrice,
  });

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  static const _ratingOptions = [0.0, 3.0, 4.0, 4.5];

  late SortOption _sort;
  String? _category;
  late double _minRating;
  late RangeValues _range;

  int get _maxP => widget.maxPrice < 1 ? 1 : widget.maxPrice;

  int _priceAt(double pos) {
    if (pos <= 0) return 0;
    if (pos >= 1) return _maxP;
    return ((_maxP * pos * pos) / 10).round() * 10;
  }

  double _posOf(int price) {
    if (price <= 0) return 0;
    return math.sqrt(price / _maxP).clamp(0.0, 1.0);
  }

  @override
  void initState() {
    super.initState();
    _sort = widget.current.sort;
    _category = widget.current.category;
    _minRating = widget.current.minRating;
    _range = RangeValues(
      _posOf(widget.current.minPrice ?? 0),
      widget.current.maxPrice == null ? 1.0 : _posOf(widget.current.maxPrice!),
    );
  }

  String _cap(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  void _reset() {
    setState(() {
      _sort = SortOption.relevan;
      _category = null;
      _minRating = 0;
      _range = RangeValues(0, 1);
    });
  }

  void _apply() {
    Navigator.pop(
      context,
      ProductFilter(
        sort: _sort,
        category: _category,
        minPrice: _range.start <= 0 ? null : _priceAt(_range.start),
        maxPrice: _range.end >= 1 ? null : _priceAt(_range.end),
      ),
    );
  }

  Widget _chip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.softMint,
      checkmarkColor: AppColors.deepGreen,
      backgroundColor: Colors.white,
      side: BorderSide(
        color: selected ? AppColors.primaryGreen : AppColors.border,
      ),
    );
  }

  Widget _title(String text) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 8),
    child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
  );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // header
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Filter & Urutkan',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                TextButton(onPressed: _reset, child: const Text('Reset')),
              ],
            ),

            // urutkan
            _title('Urutkan'),
            Wrap(
              spacing: 8,
              children: [
                for (final option in SortOption.values)
                  _chip(
                    label: option.label,
                    selected: _sort == option,
                    onTap: () => setState(() => _sort = option),
                  ),
              ],
            ),

            // Kategori produk
            _title('Kategori'),
            Wrap(
              spacing: 8,
              children: [
                _chip(
                  label: 'Semua',
                  selected: _category == null,
                  onTap: () => setState(() => _category = null),
                ),
                for (final c in widget.categories)
                  _chip(
                    label: _cap(c),
                    selected: _category == c,
                    onTap: () => setState(() => _category = c),
                  ),
              ],
            ),

            // Rating minimal
            _title('Rating minimal'),
            Wrap(
              spacing: 8,
              children: [
                for (final r in _ratingOptions)
                  _chip(
                    label: r == 0 ? 'Semua' : '$r ke atas',
                    selected: _minRating == r,
                    onTap: () => setState(() => _minRating = r),
                  ),
              ],
            ),

            // Kisaran harga
            _title('Rentang harga'),
            Text(
              '${formatHarga(_priceAt(_range.start))} - ${formatHarga(_priceAt(_range.end))}',
              style: const TextStyle(color: AppColors.mutedText),
            ),
            RangeSlider(
              values: _range,
              min: 0,
              max: 1,
              activeColor: AppColors.primaryGreen,
              onChanged: (v) => setState(() => _range = v),
            ),

            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _apply,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.deepGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Terapkan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}