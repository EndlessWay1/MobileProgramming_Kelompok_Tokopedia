import 'package:flutter/material.dart';
import 'package:aplikasi_tokped/core/app_colors.dart';

class HomeCategoryChips extends StatelessWidget {
  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onSelected;

  const HomeCategoryChips({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onSelected,
  });

  String _formatLabel(String raw) {
    if (raw == 'Semua' || raw.isEmpty) return raw;
    return raw[0].toUpperCase() + raw.substring(1).toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final cat = categories[index];
          final isSelected = selectedCategory == cat;

          return ChoiceChip(
            selected: isSelected,
            showCheckmark: false,
            onSelected: (_) => onSelected(cat),
            label: Text(_formatLabel(cat)),
            labelStyle: TextStyle(
              color: isSelected ? AppColors.white : AppColors.darkPine,
              fontSize: 12.5,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
            backgroundColor: AppColors.white,
            selectedColor: AppColors.deepGreen,
            side: BorderSide(
              color: isSelected ? AppColors.deepGreen : AppColors.border,
            ),
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          );
        },
      ),
    );
  }
}