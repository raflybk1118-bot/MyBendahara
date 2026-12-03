// MyBendahara — Aplikasi Android Manajemen Stok dan Pembukuan Toko
// Berbasis Flutter Menggunakan Algoritma Levenshtein Distance.
// Copyright © 2026 Muhammad Rafly Novryandry (NPM 22010139),
// Program Studi Informatika, Universitas Dehasen Bengkulu.
// Seluruh hak cipta dilindungi undang-undang.

import 'package:flutter/material.dart';
import '../../core/levenshtein.dart';
import '../../core/theme.dart';
import '../../data/app_database.dart';
import '../../models/models.dart';
import '../widgets/common_widgets.dart';

/// Halaman Transaksi / Kasir: pilih barang (juga pakai fuzzy search),
/// atur jumlah, lalu simpan. Stok berkurang/bertambah otomatis.
class TransactionScreen extends StatefulWidget {
  const TransactionScreen({super.key});
  @override State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  TxType type = TxType.pemasukan;
  List<Product> all = []; final cart = <int, TxItem>{};
  final queryC = TextEditingController(); final noteC = TextEditingController();
  bool loading = true, saving = false;

  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async { final d = await AppDatabase.instance.products(); if (mounted) setState(() { all = d; loading = false; }); }

  List<Product> get filtered {
    final q = queryC.text.trim();
    if (q.isEmpty) return all;
    return Levenshtein.search(query: q, items: all, textOf: (p) => p.name).map((e) => e.item).toList();
  }

  double get total => cart.values.fold(0, (s, i) => s + (type == TxType.pemasukan ? i.subtotalSale : i.subtotalBuy));

  void setQty(Product p, int qty) => setState(() {
    if (qty <= 0) { cart.remove(p.id); } else { cart[p.id!] = TxItem(product: p, qty: qty); }
  });

  Future<void> _save() async {
    if (cart.isEmpty) return;
    setState(() => saving = true);
    await AppDatabase.instance.saveTransaction(type: type, items: cart.values.toList(), note: noteC.text.trim());
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Transaksi disimpan — stok sudah diperbarui otomatis.')));
    setState(() { cart.clear(); noteC.clear(); saving = false; });
    await _load();
  }

  @override Widget build(BuildContext context) {
    // SEMUA warna diambil dari tema aktif (ColorScheme) — tidak ada warna
    // yang dikunci keras, sehingga teks selalu kontras di mode terang & gelap.
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final canSave = cart.isNotEmpty && !saving;
    return Column(children: [
      Padding(padding: const EdgeInsets.all(16), child: SegmentedButton<TxType>(
        style: SegmentedButton.styleFrom(
          foregroundColor: cs.onSurface,
          selectedForegroundColor: cs.onPrimary,
          backgroundColor: cs.surface,
          selectedBackgroundColor: AppTheme.primary),
        segments: const [
          ButtonSegment(value: TxType.pemasukan, icon: Icon(Icons.point_of_sale), label: Text('Penjualan (masuk)')),
          ButtonSegment(value: TxType.pengeluaran, icon: Icon(Icons.shopping_cart_outlined), label: Text('Pembelian (keluar)')),
        ], selected: {type}, onSelectionChanged: (s) => setState(() => type = s.first))),
      Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 8), child: TextField(
        controller: queryC, onChanged: (_) => setState(() {}),
        style: TextStyle(color: cs.onSurface),
        decoration: InputDecoration(hintText: 'Cari barang untuk transaksi… (toleran typo)',
          hintStyle: TextStyle(color: cs.onSurfaceVariant), prefixIcon: Icon(Icons.search, color: cs.onSurfaceVariant)))),
      Expanded(child: loading ? const Center(child: CircularProgressIndicator()) : ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 16), itemCount: filtered.length, itemBuilder: (_, i) {
        final p = filtered[i]; final qty = cart[p.id]?.qty ?? 0;
        return ProductTile(product: p, trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          IconButton(onPressed: qty == 0 ? null : () => setQty(p, qty - 1),
            icon: Icon(Icons.remove_circle_outline, color: qty == 0 ? cs.outline : cs.onSurface)),
          Text('$qty', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: cs.onSurface)),
          IconButton(onPressed: (type == TxType.pemasukan && qty >= p.stock) ? null : () => setQty(p, qty + 1),
            icon: Icon(Icons.add_circle, color: (type == TxType.pemasukan && qty >= p.stock) ? cs.outline : AppTheme.primary)),
        ]));
      })),
      // Panel bawah mengikuti permukaan tema (surface), BUKAN putih keras.
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: cs.surface, border: Border(top: BorderSide(color: cs.outlineVariant))),
        child: SafeArea(child: Column(children: [
          Row(children: [
            Expanded(child: TextField(controller: noteC,
              style: TextStyle(color: cs.onSurface),
              decoration: InputDecoration(labelText: 'Catatan (opsional)', isDense: true,
                labelStyle: TextStyle(color: cs.onSurfaceVariant)))),
            const SizedBox(width: 12),
            Text(formatRupiah(total), style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800, color: cs.onSurface)),
          ]),
          const SizedBox(height: 10),
          SizedBox(width: double.infinity, height: 50, child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: canSave ? AppTheme.primary : cs.surfaceContainerHighest,
              foregroundColor: canSave ? Colors.white : cs.onSurfaceVariant,
              disabledBackgroundColor: cs.surfaceContainerHighest,
              disabledForegroundColor: cs.onSurfaceVariant),
            onPressed: canSave ? _save : null,
            child: Text(saving ? 'Menyimpan…' : 'Simpan Transaksi • ${cart.length} item',
              style: const TextStyle(fontWeight: FontWeight.w700)))),
        ]))),
    ]);
  }
}
