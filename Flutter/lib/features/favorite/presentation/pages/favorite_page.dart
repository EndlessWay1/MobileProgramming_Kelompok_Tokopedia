import 'package:flutter/material.dart';

import 'package:aplikasi_tokped/core/app_colors.dart';
import 'package:aplikasi_tokped/features/cart/data/cart_controller.dart';
import 'package:aplikasi_tokped/features/favorite/data/favorite_controller.dart';
import 'package:aplikasi_tokped/features/home/presentation/widgets/home_product_card.dart';
import 'package:aplikasi_tokped/features/product/presentation/pages/product_detail_page.dart';
import 'package:aplikasi_tokped/models/shopping_item.dart';

class FavoritePage extends StatelessWidget {
  const FavoritePage({super.key});

  MockProductItem _toDetail(ShoppingItem item) {
    return MockProductItem(
      title: item.title,
      description: item.description,
      price: item.price,
      discountPercentage: item.discountPercentage,
      rating: item.rating,
      stock: item.stock,
      brand: item.brand,
      category: item.category,
      sku: item.sku,
      thumbnail: item.thumbnail,
      images: item.images.isNotEmpty ? item.images : [item.thumbnail],
    );
  }

  void _addToCart(BuildContext context, ShoppingItem item) {
    final success = CartController.instance.add(item);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            success
                ? '${item.title} ditambahkan ke keranjang'
                : 'Jumlah di keranjang sudah mencapai batas stok',
          ),
          duration: const Duration(seconds: 1),
        ),
      );
  }

  void _remove(BuildContext context, ShoppingItem item) {
    FavoriteController.instance.toggle(item);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Dihapus dari favorit'),
          duration: const Duration(seconds: 3),
          action: SnackBarAction(
            label: 'Batal',
            textColor: AppColors.softMint,
            onPressed: () => FavoriteController.instance.toggle(item),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paleMint,
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Produk Favorit'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.border),
        ),
      ),
      body: ListenableBuilder(
        listenable: FavoriteController.instance,
        builder: (context, _) {
          final items = FavoriteController.instance.items;

          if (items.isEmpty) {
            return const _EmptyFavorite();
          }

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                  child: Text(
                    '${items.length} produk tersimpan',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.mutedText,
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.59,
                  ),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final item = items[index];
                    return HomeProductCard(
                      item: item,
                      isFavorite: true,
                      onToggleFavorite: () => _remove(context, item),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductDetailPage(
                              product: _toDetail(item),
                              shoppingItem: item,
                            ),
                          ),
                        );
                      },
                      onAddToCart: () => _addToCart(context, item),
                    );
                  }, childCount: items.length),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _EmptyFavorite extends StatelessWidget {
  const _EmptyFavorite();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: const BoxDecoration(
                color: AppColors.softMint,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.favorite_border_rounded,
                size: 40,
                color: AppColors.deepGreen,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Belum ada produk favorit',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            const Text(
              'Tekan ikon hati pada produk yang kamu suka, nanti tersimpan di sini.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.mutedText),
            ),
          ],
        ),
      ),
    );
  }
}