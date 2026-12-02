import 'package:flutter/foundation.dart';
import 'package:aplikasi_tokped/config.dart';
import 'package:aplikasi_tokped/features/auth/data/auth_controller.dart';
import 'package:aplikasi_tokped/features/wallet/data/wallet.dart';

class WalletController extends ChangeNotifier {
  WalletController._();
  static final WalletController instance = WalletController._();

  final WalletApi api = WalletApi(
    '${AppConfig.baseUrl}/api',
    AuthController.instance.getToken,
    onUnauthorized: AuthController.instance.invalidate,
  );

  int _balance = 0;
  bool _loaded = false;

  int get balance => _balance;

  bool get loaded => _loaded;

  Future<bool> refresh() async {
    try {
      _balance = await api.getBalance();
      _loaded = true;
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> topUp(int amount) async {
    _balance = await api.topUp(amount);
    _loaded = true;
    notifyListeners();
  }

  Future<void> pay(int amount, {String description = ''}) async {
    _balance = await api.pay(amount, description: description);
    _loaded = true;
    notifyListeners();
  }

  void reset() {
    _balance = 0;
    _loaded = false;
    notifyListeners();
  }
}