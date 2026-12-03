// MyBendahara — Aplikasi Android Manajemen Stok dan Pembukuan Toko
// Berbasis Flutter Menggunakan Algoritma Levenshtein Distance.
// Copyright © 2026 Muhammad Rafly Novryandry (NPM 22010139),
// Program Studi Informatika, Universitas Dehasen Bengkulu.
// Seluruh hak cipta dilindungi undang-undang.

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import '../../core/theme.dart';
import '../../data/app_database.dart';
import '../../models/models.dart';
import '../widgets/common_widgets.dart';

class ReportScreen extends StatefulWidget {
  final String storeName;
  const ReportScreen({super.key, required this.storeName});
  @override State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  DateTimeRange range = DateTimeRange(start: DateTime(DateTime.now().year, DateTime.now().month, 1), end: DateTime.now().add(const Duration(hours: 23, minutes: 59)));
  List<Transaction> txs = []; double inc = 0, exp = 0, profit = 0; bool loading = true;

  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    setState(() => loading = true);
    final db = AppDatabase.instance;
    final list = await db.transactions(from: range.start, to: range.end);
    if (!mounted) return;
    setState(() {
      txs = list;
      inc = list.where((t) => t.type == TxType.pemasukan).fold(0, (s, t) => s + t.total);
      exp = list.where((t) => t.type == TxType.pengeluaran).fold(0, (s, t) => s + t.total);
    });
    profit = await db.grossProfit(from: range.start, to: range.end);
    if (mounted) setState(() => loading = false);
  }

  Future<void> _exportCsv() async {
    final buf = StringBuffer('nomor;tanggal;jenis;total;catatan\n');
    final fmt = DateFormat('yyyy-MM-dd HH:mm');
    for (final t in txs) buf.writeln('${t.number};${fmt.format(t.date)};${t.type.name};${t.total.toStringAsFixed(0)};${t.note.replaceAll(';', ',')}');
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/laporan_mybendahara.csv');
    await file.writeAsString(buf.toString());
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('CSV disimpan: ${file.path}')));
  }

  @override Widget build(BuildContext context) {
    final df = DateFormat('dd MMM yyyy', 'id_ID'); final dt = DateFormat('dd MMM, HH:mm', 'id_ID');
    return Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 14, 16, 2), child: Align(alignment: Alignment.centerLeft,
        child: Text('Laporan • ${widget.storeName}', maxLines: 1, overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)))),
      Padding(padding: const EdgeInsets.all(16), child: Row(children: [
        Expanded(child: OutlinedButton.icon(icon: const Icon(Icons.date_range),
          label: FittedBox(fit: BoxFit.scaleDown, child: Text('${df.format(range.start)} – ${df.format(range.end)}')),
          onPressed: () async {
          final picked = await showDateRangePicker(context: context, firstDate: DateTime(2020), lastDate: DateTime(2100), initialDateRange: range);
          if (picked != null) { range = DateTimeRange(start: picked.start, end: picked.end.add(const Duration(hours: 23, minutes: 59))); await _load(); }
        })),
        const SizedBox(width: 8),
        IconButton.filledTonal(onPressed: txs.isEmpty ? null : _exportCsv, icon: const Icon(Icons.download), tooltip: 'Ekspor CSV'),
      ])),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Row(children: [
        Expanded(child: StatCard(icon: Icons.south_west, color: AppTheme.income, label: 'Pemasukan', value: formatRupiah(inc))),
        const SizedBox(width: 10),
        Expanded(child: StatCard(icon: Icons.north_east, color: AppTheme.expense, label: 'Pengeluaran', value: formatRupiah(exp))),
      ])),
      const SizedBox(height: 10),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: SizedBox(width: double.infinity, child: StatCard(icon: Icons.trending_up, color: AppTheme.primary, label: 'Laba kotor (penjualan − HPP)', value: formatRupiah(profit)))),
      const SizedBox(height: 12),
      Expanded(child: loading ? const Center(child: CircularProgressIndicator()) : txs.isEmpty
        ? const EmptyState(title: 'Tidak ada transaksi pada periode ini', message: 'Coba ubah rentang tanggal, atau catat transaksi baru.')
        : ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 16), itemCount: txs.length, itemBuilder: (_, i) {
            final t = txs[i];
            return Card(child: ListTile(
              leading: Icon(t.type == TxType.pemasukan ? Icons.south_west_rounded : Icons.north_east_rounded, color: t.type == TxType.pemasukan ? AppTheme.income : AppTheme.expense),
              title: Text(t.number, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text('${dt.format(t.date)}${t.note.isEmpty ? '' : ' • ${t.note}'}', maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 130),
                child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerRight,
                  child: Text('${t.type == TxType.pemasukan ? '+' : '-'}${formatRupiah(t.total)}', style: TextStyle(fontWeight: FontWeight.bold, color: t.type == TxType.pemasukan ? AppTheme.income : AppTheme.expense)))),
            ));
          })),
    ]);
  }
}
