import 'package:flutter/material.dart';
import 'package:aplikasi_tokped/core/app_colors.dart';
import 'package:aplikasi_tokped/features/coin/data/coin_controller.dart';
import 'package:aplikasi_tokped/features/profile/presentation/pages/register_page.dart';
import 'package:aplikasi_tokped/features/voucher/data/voucher_controller.dart';
import 'package:aplikasi_tokped/features/voucher/presentation/pages/voucher_page.dart';

class VoucherBar extends StatefulWidget {
  final VoucherApi api;
  const VoucherBar({super.key, required this.api});

  @override
  State<VoucherBar> createState() => _VoucherBarState();
}

class _VoucherBarState extends State<VoucherBar> {
  // jumlah voucher yang masih bisa dipakai
  int _count = 0;
  bool _wasLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _wasLoggedIn = CoinController.instance.isLoggedIn;
    CoinController.instance.addListener(_onAuthChanged);
    if (_wasLoggedIn) _loadCount();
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
      _loadCount();
    } else if (mounted) {
      setState(() => _count = 0);
    }
  }

  Future<void> _loadCount() async {
    try {
      final list = await widget.api.myVouchers();
      final now = DateTime.now();
      final active = list
          .where((v) => v.status == 'unused' && v.expiresAt.isAfter(now))
          .length;
      if (mounted) setState(() => _count = active);
    } catch (_) {}
  }

  Future<void> _open() async {
    // Harus Log In sebelum Spinwheel
    if (!CoinController.instance.isLoggedIn) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Login dulu untuk putar voucher'),
          duration: Duration(seconds: 2),
        ),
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

    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => VoucherPage(api: widget.api)),
    );
    if (mounted) _loadCount();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: CoinController.instance,
      builder: (context, _) {
        final showBadge = !CoinController.instance.isLoggedIn;

        return Material(
          color: Colors.white,
          child: InkWell(
            onTap: _open,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.deepGreen, AppColors.primaryGreen],
                      ),
                    ),
                    child: const Icon(
                      Icons.local_activity_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'Voucher',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            if (showBadge) ...[
                              const SizedBox(width: 6),
                              Container(
                                width: 10,
                                height: 10,
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ],
                        ),
                        Text(
                          '$_count voucher',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.grey),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
