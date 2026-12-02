import 'package:flutter/material.dart';
import 'package:aplikasi_tokped/core/app_colors.dart';
import 'package:aplikasi_tokped/features/favorite/data/favorite_actions.dart';
import 'package:aplikasi_tokped/features/favorite/data/favorite_controller.dart';
import 'package:aplikasi_tokped/models/shopping_item.dart';

const Color _accentRed = Color(0xFFE53935);

String _capitalize(String s) =>
    s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

class ProductDetailReveal extends StatelessWidget {
  final int index;
  final Widget child;

  const ProductDetailReveal({
    super.key,
    required this.index,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 450 + index * 110),
      curve: Curves.easeOutCubic,
      builder: (context, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(
          offset: Offset(0, 28 * (1 - v)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

class ProductDetailTitleBlock extends StatelessWidget {
  final String brand;
  final String category;
  final String title;
  final double rating;
  final ShoppingItem? shoppingItem;

  const ProductDetailTitleBlock({
    super.key,
    required this.brand,
    required this.category,
    required this.title,
    required this.rating,
    required this.shoppingItem,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Pill(
                icon: Icons.verified_rounded,
                label: brand,
                bg: AppColors.deepGreen,
                fg: Colors.white,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: _Pill(
                  label: _capitalize(category),
                  bg: AppColors.white,
                  fg: AppColors.deepGreen,
                  border: AppColors.border,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                    letterSpacing: -0.6,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ListenableBuilder(
                listenable: FavoriteController.instance,
                builder: (context, _) {
                  final si = shoppingItem;
                  final isFav =
                      si != null && FavoriteController.instance.isFavorite(si);
                  return Material(
                    color: isFav ? const Color(0xFFFFEBEE) : AppColors.white,
                    shape: CircleBorder(
                      side: BorderSide(
                        color:
                            isFav ? const Color(0xFFFFCDD2) : AppColors.border,
                      ),
                    ),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: si == null ? null : () => toggleFavorite(context, si),
                      child: SizedBox(
                        width: 46,
                        height: 46,
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          transitionBuilder: (child, anim) =>
                              ScaleTransition(scale: anim, child: child),
                          child: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            key: ValueKey(isFav),
                            color: isFav ? _accentRed : AppColors.mutedText,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _Stars(rating: rating),
              const SizedBox(width: 8),
              Text(
                rating.toStringAsFixed(1),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ProductDetailStatTiles extends StatelessWidget {
  final double rating;
  final int stock;
  final int discountPercentage;
  final String category;

  const ProductDetailStatTiles({
    super.key,
    required this.rating,
    required this.stock,
    required this.discountPercentage,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    final lowStock = stock > 0 && stock <= 10;
    final hasDiscount = discountPercentage > 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _StatTile(
              icon: Icons.star_rounded,
              iconColor: const Color(0xFFFFB300),
              iconBg: const Color(0xFFFFF8E1),
              value: rating.toStringAsFixed(1),
              label: 'Rating',
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _StatTile(
              icon: Icons.inventory_2_rounded,
              iconColor: lowStock ? _accentRed : AppColors.primaryGreen,
              iconBg: lowStock ? const Color(0xFFFFEBEE) : AppColors.paleMint,
              value: '$stock',
              label: lowStock ? 'Stok menipis' : 'Stok',
              valueColor: lowStock ? _accentRed : null,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: hasDiscount
                ? _StatTile(
                    icon: Icons.local_offer_rounded,
                    iconColor: _accentRed,
                    iconBg: const Color(0xFFFFEBEE),
                    value: '$discountPercentage%',
                    label: 'Diskon',
                  )
                : _StatTile(
                    icon: Icons.category_rounded,
                    iconColor: AppColors.deepGreen,
                    iconBg: AppColors.paleMint,
                    value: _capitalize(category),
                    label: 'Kategori',
                  ),
          ),
        ],
      ),
    );
  }
}

class ProductDetailSpecs extends StatelessWidget {
  final String brand;
  final String category;
  final String sku;

  const ProductDetailSpecs({
    super.key,
    required this.brand,
    required this.category,
    required this.sku,
  });

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Informasi Produk',
      child: Column(
        children: [
          _infoRow(Icons.storefront_rounded, 'Brand', brand),
          const Divider(height: 22),
          _infoRow(Icons.category_rounded, 'Kategori', _capitalize(category)),
          const Divider(height: 22),
          _infoRow(Icons.qr_code_2_rounded, 'SKU', sku),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.paleMint,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, size: 17, color: AppColors.deepGreen),
        ),
        const SizedBox(width: 12),
        Text(
          label,
          style: const TextStyle(color: AppColors.mutedText, fontSize: 14),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          ),
        ),
      ],
    );
  }
}

class ProductDetailDescription extends StatefulWidget {
  final String description;

  const ProductDetailDescription({super.key, required this.description});

  @override
  State<ProductDetailDescription> createState() =>
      _ProductDetailDescriptionState();
}

class _ProductDetailDescriptionState extends State<ProductDetailDescription> {
  bool _descExpanded = false;

  @override
  Widget build(BuildContext context) {
    final isLong = widget.description.length > 140;
    final expanded = _descExpanded || !isLong;

    return _SectionCard(
      title: 'Deskripsi Produk',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            alignment: Alignment.topCenter,
            child: Text(
              widget.description,
              maxLines: expanded ? null : 4,
              overflow:
                  expanded ? TextOverflow.visible : TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                height: 1.65,
                color: AppColors.mutedText,
              ),
            ),
          ),
          if (isLong) ...[
            const SizedBox(height: 10),
            InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => setState(() => _descExpanded = !_descExpanded),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.paleMint,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _descExpanded ? 'Lebih sedikit' : 'Selengkapnya',
                      style: const TextStyle(
                        color: AppColors.deepGreen,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    Icon(
                      _descExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: AppColors.deepGreen,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final IconData? icon;
  final String label;
  final Color bg;
  final Color fg;
  final Color? border;

  const _Pill({
    this.icon,
    required this.label,
    required this.bg,
    required this.fg,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: border == null ? null : Border.all(color: border!),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: AppColors.lightMint),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stars extends StatelessWidget {
  final double rating;
  const _Stars({required this.rating});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        IconData icon;
        if (rating >= i + 1) {
          icon = Icons.star_rounded;
        } else if (rating >= i + 0.5) {
          icon = Icons.star_half_rounded;
        } else {
          icon = Icons.star_outline_rounded;
        }
        return Icon(icon, size: 20, color: const Color(0xFFFFB300));
      }),
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String value;
  final String label;
  final Color? valueColor;

  const _StatTile({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.value,
    required this.label,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: valueColor ?? AppColors.darkPine,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.mutedText),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 18,
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}