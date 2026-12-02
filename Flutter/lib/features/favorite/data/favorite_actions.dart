import 'package:flutter/material.dart';

import 'package:aplikasi_tokped/features/coin/data/coin_controller.dart';
import 'package:aplikasi_tokped/features/favorite/data/favorite_controller.dart';
import 'package:aplikasi_tokped/features/profile/presentation/pages/register_page.dart';
import 'package:aplikasi_tokped/models/shopping_item.dart';

// Favorit disimpan di akun, jadi user harus sudah daftar dulu.
Future<void> toggleFavorite(BuildContext context, ShoppingItem item) async {
  if (!CoinController.instance.isLoggedIn) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Daftar dulu untuk menyimpan produk favorit'),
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

  final nowFavorite = await FavoriteController.instance.toggle(item);
  if (!context.mounted) return;

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          nowFavorite ? 'Ditambahkan ke favorit' : 'Dihapus dari favorit',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
}