import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:aplikasi_tokped/core/app_colors.dart';
import 'package:aplikasi_tokped/features/checkout/presentation/widgets/product_card.dart'
    show formatRp;
import 'package:aplikasi_tokped/features/wallet/data/wallet_controller.dart';
import 'package:aplikasi_tokped/features/notification/data/notification_controller.dart';
import 'package:aplikasi_tokped/features/notification/data/notification_data.dart';
import 'package:aplikasi_tokped/features/notification/data/notification_service.dart';
import 'package:aplikasi_tokped/features/profile/data/secure_storage.dart';

class TopUpPage extends StatefulWidget {
  final int initialTab;

  const TopUpPage({super.key, this.initialTab = 0});

  @override
  State<TopUpPage> createState() => _TopUpPageState();
}

class _TopUpPageState extends State<TopUpPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(
    length: 2,
    vsync: this,
    initialIndex: widget.initialTab,
  );
  final _amountC = TextEditingController();

  bool _submitting = false;
  bool _loadingHistory = true;
  String? _historyError;
  List<dynamic> _history = [];

  WalletController get _wallet => WalletController.instance;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _tabs.dispose();
    _amountC.dispose();
    super.dispose();
  }

  String _msg(Object e) => e.toString().replaceFirst('Exception: ', '');

  void _snack(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _load() async {
    await Future.wait([_wallet.refresh(), _loadHistory()]);
  }

  Future<void> _loadHistory() async {
    try {
      final data = await _wallet.api.getHistory();
      if (!mounted) return;
      setState(() {
        _history = data;
        _historyError = null;
        _loadingHistory = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _historyError = _msg(e);
        _loadingHistory = false;
      });
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    final amount = int.tryParse(_amountC.text.trim());
    if (amount == null || amount <= 0) {
      _snack('Masukkan nominal lebih dari Rp0');
      return;
    }

    setState(() => _submitting = true);

    try {
      await _wallet.topUp(amount);
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      _snack(_msg(e));
      return;
    }

    if (!mounted) return;
    _amountC.clear();
    setState(() => _submitting = false);
    _loadHistory(); 
    ProfileStorage.getProfile().then((profile) {
      final currentUsername = (profile['username'] ?? '').trim();
      return NotificationService.createNotification(
        username: currentUsername,
        storeName: 'BuyBuy Pay',
        title: 'Top Up Saldo Berhasil',
        message:
            'Top up saldo sebesar Rp ${formatRp(amount)} telah berhasil ditambahkan ke akun kamu.',
        category: NotificationCategory.finance,
      );
    }).then((_) {
      NotificationController.instance.refreshUnreadCount();
    }).catchError((_) {});
    _showSuccess(amount);
  }

  void _showSuccess(int amount) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            const Icon(
              Icons.check_circle_rounded,
              size: 64,
              color: AppColors.deepGreen,
            ),
            const SizedBox(height: 12),
            const Text(
              'Top Up Berhasil',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'Rp ${formatRp(amount)} sudah masuk ke saldo kamu.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Selesai',
              style: TextStyle(color: AppColors.deepGreen),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paleMint,
      appBar: AppBar(
        title: const Text('Saldo', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.deepGreen,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Top Up Saldo'),
            Tab(text: 'History'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [_buildTopUpTab(), _buildHistoryTab()],
      ),
    );
  }

  Widget _buildTopUpTab() {
    return RefreshIndicator(
      color: AppColors.deepGreen,
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.darkPine, AppColors.deepGreen],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListenableBuilder(
              listenable: _wallet,
              builder: (context, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Saldo saat ini',
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Rp ${formatRp(_wallet.balance)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            'Masukkan Nominal Top Up',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.darkPine,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amountC,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              prefixText: 'Rp ',
              hintText: 'Contoh: 100000',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: AppColors.deepGreen,
                  width: 1.4,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: _submitting ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.deepGreen,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _submitting
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Top Up',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryTab() {
    if (_loadingHistory) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.deepGreen),
      );
    }

    return RefreshIndicator(
      color: AppColors.deepGreen,
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          if (_historyError != null)
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Center(child: Text(_historyError!)),
            )
          else if (_history.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 40),
              child: Center(
                child: Text(
                  'Belum ada transaksi.',
                  style: TextStyle(color: AppColors.mutedText),
                ),
              ),
            )
          else
            for (final item in _history) _historyTile(item),
        ],
      ),
    );
  }

  String _statusLabel(String s) {
    switch (s) {
      case 'success':
        return 'Berhasil';
      case 'pending':
        return 'Menunggu';
      case 'failed':
        return 'Gagal';
      case 'expired':
        return 'Kedaluwarsa';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return s;
    }
  }

  Color _statusColor(String s) {
    switch (s) {
      case 'success':
        return AppColors.deepGreen;
      case 'pending':
        return Colors.orange;
      default:
        return Colors.red;
    }
  }

  String _fmtDate(dynamic iso) {
    final d = DateTime.tryParse('$iso')?.toLocal();
    if (d == null) return '';
    String t(int n) => n.toString().padLeft(2, '0');
    return '${t(d.day)}/${t(d.month)}/${d.year} ${t(d.hour)}:${t(d.minute)}';
  }

  Widget _historyTile(dynamic item) {
    final isTopUp = item['type'] == 'topup';
    final status = (item['status'] ?? 'success').toString();
    final ok = status == 'success';
    final amount = (item['amount'] as num).toInt();
    final desc = (item['description'] ?? '').toString();

    final amountColor = !ok
        ? AppColors.mutedText
        : (isTopUp ? Colors.green : Colors.red);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: (isTopUp ? Colors.green : Colors.red).withValues(
              alpha: 0.12,
            ),
            child: Icon(
              isTopUp ? Icons.arrow_downward : Icons.arrow_upward,
              color: isTopUp ? Colors.green : Colors.red,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  desc.isNotEmpty ? desc : (isTopUp ? 'Top Up Saldo' : 'Pembelian'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  _fmtDate(item['createdAt']),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isTopUp ? '+' : '-'}Rp ${formatRp(amount)}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: amountColor,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                _statusLabel(status),
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: _statusColor(status),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}