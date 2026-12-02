import 'package:flutter/material.dart';
import 'package:aplikasi_tokped/core/app_colors.dart';
import 'package:aplikasi_tokped/features/checkout/presentation/widgets/product_card.dart';
import 'package:aplikasi_tokped/features/coin/data/coin_controller.dart';
import 'package:aplikasi_tokped/features/voucher/data/voucher.dart';
import 'package:aplikasi_tokped/features/voucher/data/voucher_controller.dart';

class VoucherSelectRow extends StatelessWidget {

  final Map<String, int> categoryTotals;
  const VoucherSelectRow({super.key, required this.categoryTotals});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        VoucherSelection.instance,
        VoucherCounter.instance,
        CoinController.instance,
      ]),
      builder: (context, _) {
        final loggedIn = CoinController.instance.isLoggedIn;
        final discount = VoucherSelection.instance.totalDiscount(categoryTotals);
        final usable = VoucherCounter.instance.active
            .where((v) => categoryTotals.containsKey(VoucherSelection.key(v.category)))
            .length;

        String subtitle;
        Color subColor = Colors.grey;
        if (!loggedIn) {
          subtitle = 'Lakukan Log In terlebih dahulu';
        } else if (discount > 0) {
          subtitle = 'Hemat Rp ${formatRp(discount)}';
          subColor = AppColors.deepGreen;
        } else if (usable > 0) {
          subtitle = '$usable voucher bisa dipakai';
        } else {
          subtitle = 'Tidak ada voucher yang sesuai';
        }

        return InkWell(
          onTap: loggedIn
              ? () => showVoucherPicker(context, categoryTotals.keys.toSet())
              : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: AppColors.deepGreen,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: const Icon(Icons.local_activity_rounded,
                      color: Colors.white, size: 15),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Pakai voucher',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      Text(subtitle,
                          style: TextStyle(fontSize: 12, color: subColor)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.grey),
              ],
            ),
          ),
        );
      },
    );
  }
}

void showVoucherPicker(BuildContext context, Set<String> categories) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _VoucherPickerSheet(categories: categories),
  );
}

class _VoucherPickerSheet extends StatelessWidget {
  final Set<String> categories;
  const _VoucherPickerSheet({required this.categories});

  bool _canUse(Voucher v) => categories.contains(VoucherSelection.key(v.category));

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.7,
        ),
        child: ListenableBuilder(
          listenable: Listenable.merge([
            VoucherSelection.instance,
            VoucherCounter.instance,
          ]),
          builder: (context, _) {
            final all = [...VoucherCounter.instance.active];
            // yang bisa dipakai di atas
            all.sort((a, b) =>
                (_canUse(a) ? 0 : 1).compareTo(_canUse(b) ? 0 : 1));

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 2),
                  child: Text('Pilih Voucher',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text('Satu voucher per kategori produk',
                      style: TextStyle(fontSize: 12, color: Colors.grey)),
                ),
                Flexible(
                  child: all.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(child: Text('Belum ada voucher')),
                        )
                      : ListView(
                          shrinkWrap: true,
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          children: [
                            for (final v in all) _tile(context, v),
                          ],
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, Voucher v) {
    final canUse = _canUse(v);
    final selected = VoucherSelection.instance.isSelected(v);

    return Opacity(
      opacity: canUse ? 1 : 0.5,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.paleMint : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.deepGreen : Colors.grey.shade300,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: canUse
              ? () {
                  VoucherSelection.instance.toggle(v);
                  Navigator.pop(context);
                }
              : null,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.paleMint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('${v.discountPercent}%',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.deepGreen)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Diskon ${v.discountPercent}% \n${v.category}',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text(
                        'Berlaku s/d ${v.expiresAt.day}/${v.expiresAt.month}/${v.expiresAt.year}',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                      ),
                      if (!canUse)
                        const Text('Tidak sesuai produk',
                            style: TextStyle(fontSize: 12, color: Colors.red)),
                    ],
                  ),
                ),
                Icon(
                  canUse
                      ? (selected ? Icons.check_circle : Icons.radio_button_unchecked)
                      : Icons.block,
                  color: canUse ? AppColors.deepGreen : Colors.grey,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}