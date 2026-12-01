import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_fortune_wheel/flutter_fortune_wheel.dart';
import 'package:aplikasi_tokped/features/voucher/data/voucher.dart';
import 'package:aplikasi_tokped/features/voucher/data/voucher_controller.dart';

const _segments = [5, 10, 5, 15, 10, 20, 5, 10, 20, 50];

class VoucherPage extends StatefulWidget {
  const VoucherPage({super.key, required this.api});
  final VoucherApi api;

  @override
  State<VoucherPage> createState() => _VoucherPageState();
}

class _VoucherPageState extends State<VoucherPage> {
  final _selected = StreamController<int>();
  List<Voucher> _vouchers = [];
  Voucher? _pending;
  bool _spinning = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _selected.close();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final v = await widget.api.myVouchers();
      if (mounted) setState(() => _vouchers = v);
    } catch (e) {
      _snack('$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _spin() async {
    if (_spinning) return;
    setState(() => _spinning = true);
    try {
      final v = await widget.api.spin(); 
      final matches = [for (var i = 0; i < _segments.length; i++) if (_segments[i] == v.discountPercent) i];
      _pending = v;
      _selected.add(matches[Random().nextInt(matches.length)]);
    } on AlreadySpunException catch (e) {
      _snack(e.message);
      setState(() => _spinning = false);
    } catch (e) {
      _snack('$e');
      setState(() => _spinning = false);
    }
  }

  void _onSpinEnd() {
    final v = _pending;
    setState(() => _spinning = false);
    if (v == null) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Selamat!'),
        content: Text('Kamu dapat voucher ${v.discountPercent}% untuk kategori ${v.category}.'),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
      ),
    );
    _load();
  }

  void _snack(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Voucher')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SizedBox(
              height: 280,
              child: FortuneWheel(
                selected: _selected.stream,
                animateFirst: false,
                onAnimationEnd: _onSpinEnd,
                items: [
                  for (var i = 0; i < _segments.length; i++)
                    FortuneItem(
                      child: Text('${_segments[i]}%', style: const TextStyle(fontWeight: FontWeight.bold)),
                      style: FortuneItemStyle(
                        color: _segments[i] == 50
                            ? Colors.amber
                            : (i.isEven ? Colors.green.shade300 : Colors.green.shade100),
                        borderColor: Colors.white,
                        borderWidth: 2,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _spinning ? null : _spin,
              child: Text(_spinning ? 'Memutar...' : 'Putar Sekarang'),
            ),
            const SizedBox(height: 24),
            Text('Voucher Saya', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (_loading)
              const Center(child: CircularProgressIndicator())
            else if (_vouchers.isEmpty)
              const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('Belum ada voucher')))
            else
              ..._vouchers.map((v) => _VoucherTile(v)),
          ],
        ),
      ),
    );
  }
}

class _VoucherTile extends StatelessWidget {
  const _VoucherTile(this.v);
  final Voucher v;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (v.status) {
      'used' => ('Sudah dipakai', Colors.grey),
      'expired' => ('Kadaluwarsa', Colors.red),
      _ => ('Belum dipakai', Colors.green),
    };
    final active = v.status == 'unused';
    return Opacity(
      opacity: active ? 1 : 0.55,
      child: Card(
        child: ListTile(
          leading: CircleAvatar(child: Text('${v.discountPercent}%')),
          title: Text('Diskon ${v.discountPercent}% • ${v.category}'),
          subtitle: Text('${v.code}\nBerlaku s/d ${v.expiresAt.day}/${v.expiresAt.month}/${v.expiresAt.year}'),
          isThreeLine: true,
          trailing: Chip(
            label: Text(label, style: const TextStyle(fontSize: 11, color: Colors.white)),
            backgroundColor: color,
          ),
        ),
      ),
    );
  }
}