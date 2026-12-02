import 'package:flutter/material.dart';
import 'package:aplikasi_tokped/core/app_colors.dart';

class ProductDetailGallery extends StatefulWidget {
  final List<String> images;

  const ProductDetailGallery({super.key, required this.images});

  @override
  State<ProductDetailGallery> createState() => _ProductDetailGalleryState();
}

class _ProductDetailGalleryState extends State<ProductDetailGallery> {
  final PageController _pageController = PageController();
  int _currentImageIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    const double sidePadding = 16;
    final double imageWidth = size.width - sidePadding * 2;

    // Tinggi mengikuti lebar HP (rasio 1:1), tapi dibatasi maks 42% tinggi layar
    // supaya di HP pendek / layar lebar gambar tidak menutupi seluruh layar.
    final double imageHeight =
        imageWidth.clamp(220.0, size.height * 0.42).toDouble();
    final bool hasMany = widget.images.length > 1;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        sidePadding,
        4,
        sidePadding,
        hasMany ? 16 : 20,
      ),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        children: [
          SizedBox(
            height: imageHeight,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const ColoredBox(color: AppColors.paleMint),
                  PageView.builder(
                    controller: _pageController,
                    itemCount: widget.images.length,
                    onPageChanged: (i) =>
                        setState(() => _currentImageIndex = i),
                    itemBuilder: (context, index) {
                      return Image.network(
                        widget.images[index],
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          return const Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: AppColors.deepGreen,
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) =>
                            const Center(
                          child: Icon(
                            Icons.image_not_supported_outlined,
                            size: 56,
                            color: AppColors.softMint,
                          ),
                        ),
                      );
                    },
                  ),
                  if (hasMany)
                    Positioned(
                      right: 12,
                      bottom: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0x99000000),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${_currentImageIndex + 1}/${widget.images.length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (hasMany) ...[
            const SizedBox(height: 14),
            SizedBox(
              height: 60,
              child: Center(
                child: ListView.separated(
                  shrinkWrap: true,
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.images.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, i) => _buildThumb(
                    widget.images[i],
                    i == _currentImageIndex,
                    i,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildThumb(String url, bool active, int index) {
    return GestureDetector(
      onTap: () => _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: 56,
        height: 56,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: active ? AppColors.primaryGreen : AppColors.border,
            width: active ? 2 : 1.2,
          ),
        ),
        child: Opacity(
          opacity: active ? 1 : 0.6,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  const ColoredBox(color: AppColors.paleMint),
            ),
          ),
        ),
      ),
    );
  }
}