// MyBendahara — Aplikasi Android Manajemen Stok dan Pembukuan Toko
// Berbasis Flutter Menggunakan Algoritma Levenshtein Distance.
// Copyright © 2026 Muhammad Rafly Novryandry (NPM 22010139),
// Program Studi Informatika, Universitas Dehasen Bengkulu.
// Seluruh hak cipta dilindungi undang-undang.

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme.dart';
import '../../data/app_database.dart';
import '../../models/models.dart';
import '../widgets/common_widgets.dart';

class DashboardScreen extends StatefulWidget {
  final String storeName;
  final bool isOwner;
  final void Function(int tab) onGoTab;
  const DashboardScreen({super.key, required this.storeName, required this.isOwner, required this.onGoTab});
  @override State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Product> lowProducts = []; List<Transaction> recent = [];
  double inToday = 0, outToday = 0; int totalProducts = 0, totalStock = 0; bool loading = true;

  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final db = AppDatabase.instance;
    final now = DateTime.now();
    final from = DateTime(now.year, now.month, now.day);
    final to = from.add(const Duration(days: 1)).subtract(const Duration(seconds: 1));
    final all = await db.products();
    final ins = await db.sumTotal(TxType.pemasukan, from: from, to: to);
    final outs = await db.sumTotal(TxType.pengeluaran, from: from, to: to);
    final tx = await db.transactions();
    if (!mounted) return;
    setState(() {
      totalProducts = all.length;
      totalStock = all.fold(0, (s, p) => s + p.stock);
      lowProducts = all.where((p) => p.isLow || p.isOut).toList();
      recent = tx.take(5).toList();
      inToday = ins; outToday = outs; loading = false;
    });
  }

  @override Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    final df = DateFormat('dd MMM, HH:mm', 'id_ID');
    final cs = Theme.of(context).colorScheme;
    return RefreshIndicator(onRefresh: _load, child: ListView(padding: const EdgeInsets.fromLTRB(16, 14, 16, 24), children: [
      Text('Ringkasan Hari Ini', maxLines: 1, overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 4),
      Text('${widget.storeName} • ${DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(DateTime.now())}',
        maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: cs.onSurfaceVariant)),
      const SizedBox(height: 14),
      // Grid dibuat membungkus isi (anti "BOTTOM OVERFLOWED").
      GridView.count(crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.55, children: [
          StatCard(icon: Icons.arrow_circle_down_rounded, color: AppTheme.income, label: 'Pemasukan hari ini', value: formatRupiah(inToday)),
          StatCard(icon: Icons.arrow_circle_up_rounded, color: AppTheme.expense, label: 'Pengeluaran hari ini', value: formatRupiah(outToday)),
          StatCard(icon: Icons.inventory_2_outlined, color: AppTheme.primary, label: 'Total produk', value: '$totalProducts item'),
          StatCard(icon: Icons.layers_outlined, color: AppTheme.accent, label: 'Total stok', value: '$totalStock unit'),
        ]),
      if (!widget.isOwner) ...[
        const SizedBox(height: 12),
        Container(padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: AppTheme.primary.withOpacity(.10), borderRadius: BorderRadius.circular(12)),
          child: const Row(children: [
            Icon(Icons.badge_outlined, color: AppTheme.primary), SizedBox(width: 8),
            Expanded(child: Text('Anda masuk sebagai Karyawan. Halaman Laporan hanya dapat dibuka oleh Pemilik toko.',
              style: TextStyle(fontSize: 12.5))),
          ])),
      ],
      if (lowProducts.isNotEmpty) ...[
        const SizedBox(height: 18),
        Row(children: [
          const Icon(Icons.warning_amber_rounded, color: AppTheme.lowStock), const SizedBox(width: 6),
          Expanded(child: Text('Stok Menipis / Habis', maxLines: 1, overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold))),
        ]),
        const SizedBox(height: 8),
        ...lowProducts.take(4).map((p) => ProductTile(product: p, onTap: () => widget.onGoTab(1))),
      ],
      const SizedBox(height: 18),
      Text('Transaksi Terakhir', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      if (recent.isEmpty) const EmptyState(title: 'Belum ada transaksi', message: 'Catat penjualan / pembelian pertama dari tombol transaksi.')
      else ...recent.map((t) => Card(child: ListTile(
        leading: Icon(t.type == TxType.pemasukan ? Icons.south_west_rounded : Icons.north_east_rounded,
          color: t.type == TxType.pemasukan ? AppTheme.income : AppTheme.expense),
        title: Text(t.number, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(df.format(t.date)),
        trailing: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 130),
          child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerRight,
            child: Text('${t.type == TxType.pemasukan ? '+' : '-'}${formatRupiah(t.total)}',
              style: TextStyle(fontWeight: FontWeight.bold, color: t.type == TxType.pemasukan ? AppTheme.income : AppTheme.expense)))),
      ))),
    ]));
  }
}
