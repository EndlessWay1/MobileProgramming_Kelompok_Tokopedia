import 'package:flutter/material.dart';

import 'package:aplikasi_tokped/config.dart';
import 'package:aplikasi_tokped/core/app_colors.dart';
import 'package:aplikasi_tokped/features/cart/data/cart_controller.dart';
import 'package:aplikasi_tokped/features/cart/presentation/pages/cart_page.dart';
import 'package:aplikasi_tokped/features/coin/data/coin_controller.dart';
import 'package:aplikasi_tokped/features/coin/presentation/pages/claim_coin_page.dart';
import 'package:aplikasi_tokped/features/product/presentation/pages/product_detail_page.dart';
import 'package:aplikasi_tokped/features/profile/presentation/pages/register_page.dart';
import 'package:aplikasi_tokped/features/search/data/search_history_controller.dart';
import 'package:aplikasi_tokped/features/voucher/data/voucher_controller.dart';
import 'package:aplikasi_tokped/features/voucher/presentation/pages/voucher_page.dart';
import 'package:aplikasi_tokped/features/auth/data/auth_controller.dart';
import 'package:aplikasi_tokped/features/wallet/presentation/pages/topup_page.dart';
import 'package:aplikasi_tokped/models/shopping_item.dart';
import 'package:aplikasi_tokped/utils.dart';
import 'package:aplikasi_tokped/features/favorite/data/favorite_controller.dart';
import 'package:aplikasi_tokped/features/favorite/data/favorite_actions.dart';

import '../widgets/home_category_chips.dart';
import '../widgets/home_product_card.dart';
import '../widgets/home_promo_section.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  String _query = '';
  String _selectedCategory = 'Semua';

late final VoucherApi voucherApi = VoucherApi(
  '${AppConfig.baseUrl}/api',
  AuthController.instance.getToken,
  onUnauthorized: AuthController.instance.invalidate,
);

  late Future<List<ShoppingItem>> _itemsFuture = fetchShoppingItem();

  @override
  void initState() {
    super.initState();
    SearchHistoryController.instance.addListener(_onHistoryChanged);
    _searchFocus.addListener(_onHistoryChanged);
    SearchHistoryController.instance.load();
  }

  @override
  void dispose() {
    SearchHistoryController.instance.removeListener(_onHistoryChanged);
    _searchFocus.removeListener(_onHistoryChanged);
    _searchFocus.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onHistoryChanged() {
    if (mounted) setState(() {});
  }

  bool get _showHistory =>
      _searchFocus.hasFocus &&
      _query.trim().isEmpty &&
      SearchHistoryController.instance.history.isNotEmpty;

  void _submitSearch(String value) {
    final q = value.trim();
    _searchController.text = q;
    _searchController.selection = TextSelection.collapsed(offset: q.length);
    setState(() => _query = q);
    SearchHistoryController.instance.add(q);
    _searchFocus.unfocus();
  }

  List<String> _extractCategories(List<ShoppingItem> items) {
    final set = <String>{'Semua'};
    for (final item in items) {
      if (item.category.trim().isNotEmpty) {
        set.add(item.category.trim());
      }
    }
    return set.toList();
  }

  List<ShoppingItem> _filter(List<ShoppingItem> items) {
    final q = _query.trim().toLowerCase();
    return items.where((item) {
      final matchCategory =
          _selectedCategory == 'Semua' ||
          item.category.toLowerCase() == _selectedCategory.toLowerCase();
      final matchQuery =
          q.isEmpty ||
          item.title.toLowerCase().contains(q) ||
          item.brand.toLowerCase().contains(q);
      return matchCategory && matchQuery;
    }).toList();
  }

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

  void _addToCart(ShoppingItem item) {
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

  void _openAuthOrPage(Widget targetPage, String message) {
    if (!CoinController.instance.isLoggedIn) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
        );
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              RegisterPage(onRegisterSuccess: () => Navigator.pop(context)),
        ),
      );
      return;
    }

    Navigator.push(context, MaterialPageRoute(builder: (_) => targetPage));
  }

  void _reload() {
    setState(() {
      _itemsFuture = fetchShoppingItem();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paleMint,
      appBar: AppBar(
        titleSpacing: 16,
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.darkPine,
        surfaceTintColor: Colors.transparent,
        title: _buildSearchBar(),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: ListenableBuilder(
              listenable: CartController.instance,
              builder: (context, _) {
                final count = CartController.instance.totalQuantity;
                return IconButton(
                  tooltip: 'Keranjang',
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.paleMint,
                    foregroundColor: AppColors.deepGreen,
                  ),
                  icon: Badge(
                    isLabelVisible: count > 0,
                    backgroundColor: const Color(0xFFE53935),
                    label: Text('$count'),
                    child: const Icon(Icons.shopping_cart_outlined, size: 22),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CartPage()),
                    );
                  },
                );
              },
            ),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.border),
        ),
      ),
      body: _showHistory
          ? _buildHistoryPanel()
          : FutureBuilder<List<ShoppingItem>>(
              future: _itemsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const HomeProductSkeletonGrid();
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.wifi_off_rounded,
                          size: 46,
                          color: AppColors.mutedText,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Gagal memuat katalog produk',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: _reload,
                          icon: const Icon(Icons.refresh, size: 18),
                          label: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  );
                }

                final allItems = snapshot.data ?? [];
                final categories = _extractCategories(allItems);
                final products = _filter(allItems);

                return RefreshIndicator(
                  color: AppColors.deepGreen,
                  onRefresh: () async {
                    _reload();
                    await _itemsFuture;
                  },
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                        sliver: SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              HomePromoSection(
                                onTapCoin: () => _openAuthOrPage(
                                  const ClaimCoinPage(),
                                  'Login dulu untuk klaim koin',
                                ),
                                onTapVoucher: () => _openAuthOrPage(
                                  VoucherPage(api: voucherApi),
                                  'Login dulu untuk putar voucher',
                                ),
                                onTapWallet: () => _openAuthOrPage(
                                  const TopUpPage(),
                                  'Login dulu untuk top up saldo',
                                ),
                                api: voucherApi,
                              ),
                              const SizedBox(height: 16),
                              HomeCategoryChips(
                                categories: categories,
                                selectedCategory: _selectedCategory,
                                onSelected: (cat) =>
                                    setState(() => _selectedCategory = cat),
                              ),
                              const SizedBox(height: 14),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _query.isEmpty
                                        ? 'Rekomendasi Pilihan'
                                        : 'Hasil untuk "$_query"',
                                    style: const TextStyle(
                                      color: AppColors.darkPine,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.3,
                                    ),
                                  ),
                                  Text(
                                    '${products.length} produk',
                                    style: const TextStyle(
                                      color: AppColors.mutedText,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                            ],
                          ),
                        ),
                      ),
                      if (products.isEmpty)
                        SliverPadding(
                          padding: const EdgeInsets.all(24),
                          sliver: SliverToBoxAdapter(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 36,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: const Column(
                                children: [
                                  Icon(
                                    Icons.search_off_rounded,
                                    size: 44,
                                    color: AppColors.softMint,
                                  ),
                                  SizedBox(height: 10),
                                  Text(
                                    'Produk tidak ditemukan',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Coba kata kunci atau kategori lain.',
                                    style: TextStyle(
                                      color: AppColors.mutedText,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                          sliver: SliverGrid(
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  childAspectRatio: 0.59,
                                ),
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final item = products[index];
                                return ListenableBuilder(
                                  listenable: FavoriteController.instance,
                                  builder: (context, _) => HomeProductCard(
                                    item: item,
                                    isFavorite: FavoriteController.instance.isFavorite(item),
                                    onToggleFavorite: () => toggleFavorite(context, item),
                                    onTap: () {
                                      SearchHistoryController.instance.add(_query);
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
                                    onAddToCart: () => _addToCart(item),
                                  ),
                                );
                              },
                              childCount: products.length,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _buildSearchBar() {
    return SizedBox(
      height: 42,
      child: TextField(
        controller: _searchController,
        focusNode: _searchFocus,
        onSubmitted: _submitSearch,
        onTapOutside: (_) => _searchFocus.unfocus(),
        onChanged: (value) => setState(() => _query = value),
        textInputAction: TextInputAction.search,
        style: const TextStyle(fontSize: 13.5, color: AppColors.darkPine),
        decoration: InputDecoration(
          hintText: 'Cari produk atau brand...',
          hintStyle: const TextStyle(color: AppColors.mutedText, fontSize: 13.5),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.deepGreen,
            size: 20,
          ),
          suffixIcon: _query.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _query = '');
                  },
                ),
          filled: true,
          fillColor: AppColors.paleMint,
          contentPadding: EdgeInsets.zero,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: AppColors.primaryGreen,
              width: 1.4,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryPanel() {
    final items = SearchHistoryController.instance.history;

    return TextFieldTapRegion(
      child: Container(
        color: AppColors.white,
        width: double.infinity,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 8, 4),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Riwayat Pencarian',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkPine,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: SearchHistoryController.instance.clear,
                    child: const Text(
                      'Hapus semua',
                      style: TextStyle(color: AppColors.deepGreen),
                    ),
                  ),
                ],
              ),
            ),
            for (final q in items)
              ListTile(
                dense: true,
                leading: const Icon(
                  Icons.history_rounded,
                  color: AppColors.mutedText,
                  size: 20,
                ),
                title: Text(q, maxLines: 1, overflow: TextOverflow.ellipsis),
                trailing: IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: () => SearchHistoryController.instance.remove(q),
                ),
                onTap: () => _submitSearch(q),
              ),
          ],
        ),
      ),
    );
  }
}