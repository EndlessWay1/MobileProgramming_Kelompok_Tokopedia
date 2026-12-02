import 'dart:async';
import 'dart:io';

import 'package:aplikasi_tokped/core/app_colors.dart';
import 'package:aplikasi_tokped/features/checkout/data/order_storage.dart';
import 'package:aplikasi_tokped/features/checkout/presentation/widgets/product_card.dart';
import 'package:aplikasi_tokped/features/favorite/data/favorite_controller.dart';
import 'package:aplikasi_tokped/features/favorite/presentation/pages/favorite_page.dart';
import 'package:aplikasi_tokped/features/profile/data/profile_photo_controller.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/secure_storage.dart';
import '../widgets/custom_text_field.dart';
import 'register_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String username = '';
  String email = '';
  String location = '';
  bool isLoading = true;
  bool sudahDaftar = false;

  List<OrderData> orders = [];
  Timer? timer;

  @override
  void initState() {
    super.initState();
    loadProfile();
    loadOrders();
    ProfileStorage.profileVersion.addListener(loadProfile);
    OrderStorage.ordersVersion.addListener(loadOrders);

    // cek tiap detik biar badge update kalau pesanan udah nyampe
    timer = Timer.periodic(Duration(seconds: 1), (t) {
      setState(() {});
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    ProfileStorage.profileVersion.removeListener(loadProfile);
    OrderStorage.ordersVersion.removeListener(loadOrders);
    super.dispose();
  }

  void loadProfile() async {
    var data = await ProfileStorage.getProfile();
    if (!mounted) return;

    var name = (data['username'] ?? '').trim();
    setState(() {
      sudahDaftar = name != '';
      username = sudahDaftar ? name : '';
      email = sudahDaftar ? (data['email'] ?? '') : '';
      location = sudahDaftar ? (data['location'] ?? '') : '';
      isLoading = false;
    });
  }

  void loadOrders() async {
    var dataOrder = await OrderStorage.getOrders();
    if (!mounted) return;
    setState(() {
      orders = dataOrder;
    });
  }

  void bukaDialogLogout() {
    var emailC = TextEditingController();
    var passC = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          title: Text(
            'Konfirmasi Logout',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Masukkan email dan password akun Anda untuk verifikasi logout.',
                style: TextStyle(fontSize: 13, color: Colors.grey[700]),
              ),
              SizedBox(height: 14),
              CustomTextField(
                controller: emailC,
                hint: 'Email',
                icon: Icons.email_outlined,
                type: TextInputType.emailAddress,
              ),
              SizedBox(height: 10),
              CustomTextField(
                controller: passC,
                hint: 'Password',
                icon: Icons.lock_outline,
                isPassword: true,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: Text(
                'Batal',
                style: TextStyle(color: AppColors.deepGreen),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                var inputEmail = emailC.text.trim();
                var inputPass = passC.text;

                // cek email sama password dulu sebelum hapus data
                if (inputEmail == '' || inputPass == '') {
                  showDialog(
                    context: dialogCtx,
                    builder: (c) => AlertDialog(
                      title: Text('Error'),
                      content: Text('Email dan password tidak boleh kosong!'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(c),
                          child: Text('OK'),
                        ),
                      ],
                    ),
                  );
                  return;
                }

                var sukses = await ProfileStorage.deleteProfile(
                  inputEmail,
                  inputPass,
                );
                if (!mounted) return;

                if (sukses) {
                  if (dialogCtx.mounted) {
                    Navigator.pop(dialogCtx);
                  }
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Berhasil keluar akun'),
                      backgroundColor: AppColors.primaryGreen,
                    ),
                  );
                  setState(() {
                    sudahDaftar = false;
                    username = '';
                    email = '';
                    location = '';
                  });
                } else {
                  if (!dialogCtx.mounted) return;
                  showDialog(
                    context: dialogCtx,
                    builder: (c) => AlertDialog(
                      title: Text('Gagal'),
                      content: Text('Email atau password salah!'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(c),
                          child: Text('OK'),
                        ),
                      ],
                    ),
                  );
                }
              },
              child: Text('Keluar'),
            ),
          ],
        );
      },
    );
  }

  void bukaListPesanan(bool sudahTiba) async {
    var listOrders = await OrderStorage.getOrders();
    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.paleMint,
      builder: (context) {
        return SheetPesanan(orders: listOrders, sudahTiba: sudahTiba);
      },
    );
  }

  Future<void> _ambilFoto(ImageSource source) async {
    try {
      await ProfilePhotoController.instance.pick(source);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Gagal mengambil foto, coba lagi')),
        );
    }
  }

  void _bukaPilihanFoto() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 20, 6),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Foto Profil',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: AppColors.deepGreen,
                ),
                title: const Text('Pilih dari galeri'),
                onTap: () {
                  Navigator.pop(sheetCtx);
                  _ambilFoto(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_outlined,
                  color: AppColors.deepGreen,
                ),
                title: const Text('Ambil foto'),
                onTap: () {
                  Navigator.pop(sheetCtx);
                  _ambilFoto(ImageSource.camera);
                },
              ),
              if (ProfilePhotoController.instance.hasPhoto)
                ListTile(
                  leading: const Icon(
                    Icons.delete_outline,
                    color: Colors.redAccent,
                  ),
                  title: const Text(
                    'Hapus foto',
                    style: TextStyle(color: Colors.redAccent),
                  ),
                  onTap: () {
                    Navigator.pop(sheetCtx);
                    ProfilePhotoController.instance.remove();
                  },
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 2),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: AppColors.darkPine,
        ),
      ),
    );
  }

  // header hijau gradasi: avatar inisial + nama + email
  Widget _buildHeader() {
    final initial = username.isNotEmpty ? username[0].toUpperCase() : '?';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.of(context).padding.top + 18,
        20,
        30,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.deepGreen, AppColors.primaryGreen],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Column(
        children: [
          const Text(
            'Profil Saya',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 22),
          ListenableBuilder(
            listenable: ProfilePhotoController.instance,
            builder: (context, _) {
              final photoPath = ProfilePhotoController.instance.path;
              return GestureDetector(
                onTap: _bukaPilihanFoto,
                child: SizedBox(
                  width: 92,
                  height: 92,
                  child: Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.25),
                        ),
                        child: CircleAvatar(
                          radius: 42,
                          backgroundColor: AppColors.softMint,
                          backgroundImage: photoPath != null
                              ? FileImage(File(photoPath))
                              : null,
                          child: photoPath == null
                              ? Text(
                                  initial,
                                  style: const TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.deepGreen,
                                  ),
                                )
                              : null,
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.primaryGreen,
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.camera_alt_rounded,
                            size: 15,
                            color: AppColors.deepGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          Text(
            username,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            email,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }

  // kartu produk favorit + preview 3 foto produk
  Widget _buildFavoriteCard() {
    return ListenableBuilder(
      listenable: FavoriteController.instance,
      builder: (context, _) {
        final favs = FavoriteController.instance.items;
        final preview = favs.take(3).toList();

        return Material(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FavoritePage()),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: const BoxDecoration(
                      color: AppColors.paleMint,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.favorite_rounded,
                      color: Color(0xFFE53935),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Produk Favorit',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.darkPine,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          favs.isEmpty
                              ? 'Belum ada produk yang kamu sukai'
                              : '${favs.length} produk tersimpan',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (preview.isNotEmpty)
                    SizedBox(
                      width: 30.0 + (preview.length - 1) * 20,
                      height: 30,
                      child: Stack(
                        children: [
                          for (var i = 0; i < preview.length; i++)
                            Positioned(
                              left: i * 20.0,
                              child: Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.paleMint,
                                  border: Border.all(
                                    color: AppColors.white,
                                    width: 2,
                                  ),
                                ),
                                child: ClipOval(
                                  child: CachedNetworkImage(
                                    imageUrl: preview[i].thumbnail,
                                    fit: BoxFit.cover,
                                    errorWidget: (_, _, _) => const Icon(
                                      Icons.image_not_supported_outlined,
                                      size: 14,
                                      color: AppColors.mutedText,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.mutedText,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // kotak status pesanan (dikirim / sudah tiba)
  Widget _buildOrderTile({
    required IconData icon,
    required String label,
    required int count,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Badge(
                isLabelVisible: count > 0,
                backgroundColor: const Color(0xFFE53935),
                label: Text('$count'),
                child: Container(
                  width: 46,
                  height: 46,
                  decoration: const BoxDecoration(
                    color: AppColors.paleMint,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: AppColors.deepGreen),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkPine,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                count > 0 ? '$count barang' : 'Belum ada',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.mutedText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddressCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: const BoxDecoration(
              color: AppColors.paleMint,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.location_on_outlined,
              color: AppColors.deepGreen,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Alamat Pengiriman',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkPine,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  location != '' ? location : 'Belum ada alamat pengiriman',
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.3,
                    color: AppColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        backgroundColor: AppColors.paleMint,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primaryGreen),
        ),
      );
    }

    // kalau belum daftar lempar ke halaman register
    if (!sudahDaftar) {
      return RegisterPage(onRegisterSuccess: loadProfile);
    }

    int dikirimCount = 0;
    int sudahTibaCount = 0;
    for (var o in orders) {
      for (var item in o.items) {
        if (o.sudahTiba) {
          sudahTibaCount += item.quantity;
        } else {
          dikirimCount += item.quantity;
        }
      }
    }

    return Scaffold(
      backgroundColor: AppColors.paleMint,
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle('Koleksi Saya'),
                  _buildFavoriteCard(),

                  const SizedBox(height: 22),
                  _sectionTitle('Transaksi'),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildOrderTile(
                          icon: Icons.local_shipping_outlined,
                          label: 'Dikirim',
                          count: dikirimCount,
                          onTap: () => bukaListPesanan(false),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildOrderTile(
                          icon: Icons.assignment_turned_in_outlined,
                          label: 'Sudah tiba',
                          count: sudahTibaCount,
                          onTap: () => bukaListPesanan(true),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),
                  _sectionTitle('Alamat'),
                  _buildAddressCard(),

                  const SizedBox(height: 26),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: bukaDialogLogout,
                      icon: const Icon(
                        Icons.logout,
                        color: Colors.redAccent,
                        size: 20,
                      ),
                      label: const Text(
                        'Keluar dari Akun',
                        style: TextStyle(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.white,
                        side: const BorderSide(color: Colors.redAccent),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SheetPesanan extends StatefulWidget {
  final List<OrderData> orders;
  final bool sudahTiba;

  const SheetPesanan({
    super.key,
    required this.orders,
    required this.sudahTiba,
  });

  @override
  State<SheetPesanan> createState() => _SheetPesananState();
}

class _SheetPesananState extends State<SheetPesanan> {
  Timer? timer;

  @override
  void initState() {
    super.initState();
    // refresh tiap detik supaya countdown jalan
    timer = Timer.periodic(Duration(seconds: 1), (t) {
      setState(() {});
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  String duaDigit(int n) => n < 10 ? '0$n' : '$n';

  @override
  Widget build(BuildContext context) {
    List<OrderData> list = [];
    for (var o in widget.orders) {
      if (o.sudahTiba == widget.sudahTiba) {
        list.add(o);
      }
    }

    return SizedBox(
      height: 480,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.sudahTiba ? 'Pesanan Sudah Tiba' : 'Pesanan Dikirim',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkPine,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            SizedBox(height: 8),
            Expanded(
              child: list.isEmpty
                  ? Center(
                      child: Text(
                        widget.sudahTiba
                            ? 'Belum ada pesanan yang sudah tiba'
                            : 'Belum ada pesanan yang sedang dikirim',
                        style: TextStyle(color: AppColors.deepGreen),
                      ),
                    )
                  : ListView.builder(
                      itemCount: list.length,
                      itemBuilder: (context, i) {
                        var order = list[i];
                        var tgl =
                            '${duaDigit(order.createdAt.day)}/${duaDigit(order.createdAt.month)}/${order.createdAt.year} ${duaDigit(order.createdAt.hour)}:${duaDigit(order.createdAt.minute)}';
                        var statusText = '';
                        if (widget.sudahTiba) {
                          statusText =
                              'Tiba ${duaDigit(order.arriveAt.hour)}:${duaDigit(order.arriveAt.minute)}:${duaDigit(order.arriveAt.second)}';
                        } else {
                          var sisa = order.sisaWaktu;
                          statusText =
                              'Sisa ${duaDigit(sisa.inMinutes)}:${duaDigit(sisa.inSeconds % 60)}';
                        }

                        return Card(
                          color: Colors.white,
                          margin: EdgeInsets.only(bottom: 10),
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      tgl,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.softMint,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        statusText,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.deepGreen,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 6),
                                Text(
                                  'Kurir: ${order.kurir}',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                                Text(
                                  'Alamat: ${order.alamat != '' ? order.alamat : '-'}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[700],
                                  ),
                                ),
                                Divider(),
                                for (var item in order.items)
                                  Padding(
                                    padding: EdgeInsets.only(bottom: 6),
                                    child: Row(
                                      children: [
                                        item.thumbnail != ''
                                            ? Image.network(
                                                item.thumbnail,
                                                width: 45,
                                                height: 45,
                                                fit: BoxFit.cover,
                                                errorBuilder: (c, e, s) => Icon(
                                                  Icons.shopping_bag_outlined,
                                                ),
                                              )
                                            : Icon(
                                                Icons.shopping_bag_outlined,
                                                size: 32,
                                              ),
                                        SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item.title,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              Text(
                                                '${item.quantity}x Rp ${formatRp(item.price)}',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey[600],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                Divider(),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Total Pembayaran'),
                                    Text(
                                      'Rp ${formatRp(order.totalBayar)}',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.deepGreen,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}