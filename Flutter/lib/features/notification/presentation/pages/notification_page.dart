import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:intl/intl.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'package:aplikasi_tokped/core/app_colors.dart';
import 'package:aplikasi_tokped/features/checkout/data/order_storage.dart';
import 'package:aplikasi_tokped/features/product/presentation/pages/product_detail_page.dart';
import 'package:aplikasi_tokped/features/profile/presentation/pages/profile_page.dart';
import 'package:aplikasi_tokped/utils.dart';

import '../../data/notification_controller.dart';
import '../../data/notification_data.dart';
import '../../data/notification_service.dart';
import '../widgets/notification_categories.dart';
import '../widgets/notification_item.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  final _controller = NotificationController.instance;
  bool _isOpeningDetail = false;

  int _dikirimCount = 0;
  int _selesaiCount = 0;

  static const _storage = FlutterSecureStorage();
  static const _seenArrivedKey = 'seen_arrived_order_ids';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _controller.loadNotifications();
      }
    });
    _loadOrderSummary();
    OrderStorage.ordersVersion.addListener(_loadOrderSummary);
  }

  @override
  void dispose() {
    OrderStorage.ordersVersion.removeListener(_loadOrderSummary);
    super.dispose();
  }

  Future<Set<String>> _getSeenArrivedIds() async {
    final raw = await _storage.read(key: _seenArrivedKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      return Set<String>.from(jsonDecode(raw) as List);
    } catch (_) {
      return {};
    }
  }

  Future<void> _loadOrderSummary() async {
    final orders = await OrderStorage.getOrders();
    final seenIds = await _getSeenArrivedIds();
    if (!mounted) return;

    int dikirim = 0;
    int selesaiBelumDilihat = 0;
    for (final o in orders) {
      if (o.sudahTiba) {
        if (!seenIds.contains(o.id)) {
          selesaiBelumDilihat++;
        }
      } else {
        dikirim++;
      }
    }
    setState(() {
      _dikirimCount = dikirim;
      _selesaiCount = selesaiBelumDilihat;
    });
  }

  Future<void> _openOrderSheet({required bool sudahTiba}) async {
    final orders = await OrderStorage.getOrders();

    // tandai semua pesanan yang udah tiba
    if (sudahTiba) {
      final seenIds = await _getSeenArrivedIds();
      for (final o in orders) {
        if (o.sudahTiba) {
          seenIds.add(o.id);
        }
      }
      await _storage.write(
        key: _seenArrivedKey,
        value: jsonEncode(seenIds.toList()),
      );
      if (mounted) {
        setState(() => _selesaiCount = 0);
      }
    }

    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.paleMint,
      builder: (_) => SheetPesanan(orders: orders, sudahTiba: sudahTiba),
    );
  }

  Future<void> _openRelatedProduct(String itemId) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(color: AppColors.primaryGreen),
      ),
    );

    final item = await NotificationService.fetchItemById(itemId);
    if (!mounted) return;
    Navigator.pop(context); 

    if (item != null) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProductDetailPage(
            product: toMock(item),
            shoppingItem: item,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produk sudah tidak tersedia')),
      );
    }
  }

  Future<void> _handleNotificationTap(NotificationData notification) async {
    if (_isOpeningDetail) return;
    _isOpeningDetail = true;

    try {
      // 1. tandain dibaca
      _controller.markAsRead(notification.id);

      // 2. tampilkan modal detail notifikasi 
      await _showNotificationDetailModal(notification);
    } finally {
      _isOpeningDetail = false;
    }
  }

  Future<void> _showNotificationDetailModal(NotificationData n) {
    final formattedDate = DateFormat('dd MMM yyyy, HH:mm').format(n.createdAt);
    final hasItemTarget =
        n.relatedEntityType == 'item' && n.relatedEntityId != null;
    final hasOrderTarget = n.relatedEntityType == 'order';

    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.paleMint,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    n.category.label,
                    style: const TextStyle(
                      color: AppColors.deepGreen,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    n.storeName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.darkPine,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              formattedDate,
              style: const TextStyle(
                color: AppColors.mutedText,
                fontSize: 11.5,
              ),
            ),
            if (n.imageUrl != null) ...[
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: CachedNetworkImage(
                  imageUrl: n.imageUrl!,
                  width: double.infinity,
                  height: 160,
                  fit: BoxFit.cover,
                  errorWidget: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ],
            const SizedBox(height: 14),
            Text(
              n.title,
              style: const TextStyle(
                color: AppColors.darkPine,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              n.message,
              style: const TextStyle(
                color: AppColors.mutedText,
                fontSize: 13.5,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                if (hasItemTarget)
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(sheetCtx);
                        _openRelatedProduct(n.relatedEntityId!);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.deepGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                      label: const Text('Lihat Produk'),
                    ),
                  )
                else if (hasOrderTarget)
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(sheetCtx);
                        _openOrderSheet(sudahTiba: false);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.deepGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.local_shipping_outlined, size: 18),
                      label: const Text('Lihat Status Pesanan'),
                    ),
                  )
                else
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(sheetCtx),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.deepGreen,
                        side: const BorderSide(color: AppColors.deepGreen),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Tutup'),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Object> _buildGroupedEntries(List<NotificationData> items) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    final entries = <Object>[];
    String? lastGroup;

    for (final item in items) {
      final date = DateTime(
        item.createdAt.year,
        item.createdAt.month,
        item.createdAt.day,
      );

      final String group;
      if (date == today) {
        group = 'Hari ini';
      } else if (date == yesterday) {
        group = 'Kemarin';
      } else {
        group = DateFormat('dd MMM yyyy').format(item.createdAt);
      }

      if (group != lastGroup) {
        entries.add(group);
        lastGroup = group;
      }
      entries.add(item);
    }
    return entries;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final items = _controller.notifications;
        final grouped = _buildGroupedEntries(items);

        return Scaffold(
          backgroundColor: AppColors.paleMint,
          appBar: AppBar(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            elevation: 0,
            title: Row(
              children: [
                const Text(
                  'Notifikasi',
                  style: TextStyle(
                    color: AppColors.darkPine,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (_controller.unreadCount > 0) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${_controller.unreadCount} baru',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton.icon(
                onPressed: _controller.hasUnread && !_controller.isMarkingAll
                    ? () async {
                        final ok = await _controller.markAllAsRead();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              ok
                                  ? 'Semua notifikasi ditandai sudah dibaca'
                                  : 'Gagal memperbarui notifikasi',
                            ),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      }
                    : null,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.deepGreen,
                ),
                icon: const Icon(Icons.done_all_rounded, size: 18),
                label: const Text(
                  'Baca semua',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 4),
            ],
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(1),
              child: Divider(height: 1, color: AppColors.border),
            ),
          ),
          body: RefreshIndicator(
            color: AppColors.deepGreen,
            onRefresh: () async {
              await Future.wait([
                _controller.loadNotifications(),
                _loadOrderSummary(),
              ]);
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _QuickOrderTile(
                                icon: Icons.local_shipping_outlined,
                                label: 'Dikirim',
                                count: _dikirimCount,
                                onTap: () => _openOrderSheet(sudahTiba: false),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _QuickOrderTile(
                                icon: Icons.task_alt_outlined,
                                label: 'Sudah Tiba',
                                count: _selesaiCount,
                                onTap: () => _openOrderSheet(sudahTiba: true),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        NotificationCategories(
                          selectedCategory: _controller.selectedCategory,
                          onCategorySelected: (cat) {
                            _controller.loadNotifications(
                              category: cat,
                              updateCategory: true,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                if (_controller.isLoading && items.isEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverList.builder(
                      itemCount: 5,
                      itemBuilder: (_, _) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Skeletonizer(
                          enabled: true,
                          child: NotificationItem(
                            notification: NotificationData(
                              id: 'skeleton',
                              storeName: 'Info Toko',
                              title: 'Memuat notifikasi terbaru',
                              message: 'Sedang mengambil data dari server...',
                              category: NotificationCategory.store,
                              isRead: true,
                              createdAt: DateTime.now(),
                            ),
                            onTap: () {},
                          ),
                        ),
                      ),
                    ),
                  )
                else if (_controller.errorMessage != null && items.isEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.all(16),
                    sliver: SliverToBoxAdapter(
                      child: _ErrorState(
                        message: _controller.errorMessage!,
                        onRetry: () => _controller.loadNotifications(),
                      ),
                    ),
                  )
                else if (items.isEmpty)
                  const SliverPadding(
                    padding: EdgeInsets.all(16),
                    sliver: SliverToBoxAdapter(
                      child: _EmptyNotificationState(),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                    sliver: SliverList.builder(
                      itemCount: grouped.length,
                      itemBuilder: (context, index) {
                        final entry = grouped[index];
                        if (entry is String) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 10, bottom: 8),
                            child: Text(
                              entry,
                              style: const TextStyle(
                                color: AppColors.mutedText,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          );
                        }
                        final notif = entry as NotificationData;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: NotificationItem(
                            notification: notif,
                            onTap: () => _handleNotificationTap(notif),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _QuickOrderTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final int count;
  final VoidCallback onTap;

  const _QuickOrderTile({
    required this.icon,
    required this.label,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.deepGreen, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: AppColors.darkPine,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (count > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EmptyNotificationState extends StatelessWidget {
  const _EmptyNotificationState();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.notifications_none_rounded,
            size: 46,
            color: AppColors.softMint,
          ),
          SizedBox(height: 12),
          Text(
            'Belum ada notifikasi',
            style: TextStyle(
              color: AppColors.darkPine,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Info promo dan transaksi pesanan akan muncul di sini.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.mutedText, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(Icons.wifi_off_rounded, size: 42, color: Colors.redAccent),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.darkPine, fontSize: 13),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: onRetry,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.deepGreen,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }
}