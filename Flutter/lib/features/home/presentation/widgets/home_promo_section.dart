import 'package:flutter/material.dart';
import 'package:aplikasi_tokped/core/app_colors.dart';
import 'package:aplikasi_tokped/features/coin/data/coin_controller.dart';
import 'package:aplikasi_tokped/features/coin/presentation/widgets/coin_icon.dart';
import 'package:aplikasi_tokped/features/voucher/data/voucher_controller.dart';
import 'package:aplikasi_tokped/features/wallet/data/wallet_controller.dart';
import 'package:aplikasi_tokped/features/wallet/presentation/widgets/wallet_bar.dart';

class HomePromoSection extends StatefulWidget {
  final VoidCallback onTapCoin;
  final VoidCallback onTapVoucher;
  final VoidCallback onTapWallet;
  final VoucherApi api;

  const HomePromoSection({
    super.key,
    required this.onTapCoin,
    required this.onTapVoucher,
    required this.onTapWallet,
    required this.api,
  });

  @override
  State<HomePromoSection> createState() => _HomePromoSectionState();
}

class _HomePromoSectionState extends State<HomePromoSection> {
  bool _wasLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _wasLoggedIn = CoinController.instance.isLoggedIn;
    CoinController.instance.addListener(_onAuthChanged);
    VoucherCounter.instance.api = widget.api;
    if (_wasLoggedIn) {
      VoucherCounter.instance.refresh(widget.api);
      WalletController.instance.refresh();
    }
  }

  @override
  void dispose() {
    CoinController.instance.removeListener(_onAuthChanged);
    super.dispose();
  }

  void _onAuthChanged() {
    final loggedIn = CoinController.instance.isLoggedIn;
    if (loggedIn == _wasLoggedIn) return;
    _wasLoggedIn = loggedIn;
    if (loggedIn) {
      VoucherCounter.instance.refresh(widget.api);
      WalletController.instance.refresh();
    } else {
      VoucherCounter.instance.reset();
      WalletController.instance.reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // banner promo
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.darkPine, AppColors.deepGreen],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.mintAccent.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'PROMO SPESIAL',
                        style: TextStyle(
                          color: AppColors.mintAccent,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Diskon hingga 50% lewat Spin Voucher!',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Kumpulkan koin harian untuk potongan belanja.',
                      style: TextStyle(
                        color: AppColors.white.withValues(alpha: 0.78),
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: widget.onTapVoucher,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.mintAccent,
                  foregroundColor: AppColors.darkPine,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Putar',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        ListenableBuilder(
          listenable: Listenable.merge([
            CoinController.instance,
            VoucherCounter.instance,
          ]),
          builder: (context, _) {
            final coin = CoinController.instance;
            final showCoinBadge = !coin.isLoggedIn || coin.canCheckIn;
            final showVoucherBadge = !coin.isLoggedIn;

            return Column(
              children: [
                WalletBar(onTap: widget.onTapWallet),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _QuickActionCard(
                        leading: const CoinIcon(size: 32),
                        title: 'Klaim Koin',
                        subtitle: '${coin.balance} koin',
                        showBadge: showCoinBadge,
                        onTap: widget.onTapCoin,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _QuickActionCard(
                        leading: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppColors.deepGreen,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.local_activity_rounded,
                            color: AppColors.mintAccent,
                            size: 18,
                          ),
                        ),
                        title: 'Voucher',
                        subtitle: '${VoucherCounter.instance.count} voucher',
                        showBadge: showVoucherBadge,
                        onTap: widget.onTapVoucher,
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final Widget leading;
  final String title;
  final String subtitle;
  final bool showBadge;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.showBadge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              leading,
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                              color: AppColors.darkPine,
                            ),
                          ),
                        ),
                        if (showBadge) ...[
                          const SizedBox(width: 5),
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: Color(0xFFE53935),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 1),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
