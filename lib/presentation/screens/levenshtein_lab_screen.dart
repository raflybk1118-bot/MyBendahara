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

/// Layar Mode Uji Levenshtein — alat pengujian Bab 2.3 / 3.7.5 proposal:
/// menampilkan matriks perhitungan D(i,j) + membandingkan Fuzzy vs Exact
/// (akurasi, threshold) — siap dipakai untuk tabel pengujian skripsi.
class LevenshteinLabScreen extends StatefulWidget {
  const LevenshteinLabScreen({super.key});
  @override State<LevenshteinLabScreen> createState() => _LevenshteinLabScreenState();
}

class _LevenshteinLabScreenState extends State<LevenshteinLabScreen> {
  final aC = TextEditingController(text: 'indomie');
  final bC = TextEditingController(text: 'INDOMIE Mi Instan Goreng');
  final searchC = TextEditingController(text: 'indomie');
  List<Product> products = [];

  @override void initState() { super.initState(); AppDatabase.instance.products().then((v) => setState(() => products = v)); }

  @override Widget build(BuildContext context) {
    final a = Levenshtein.normalize(aC.text), b = Levenshtein.normalize(bC.text);
    final dist = Levenshtein.distance(aC.text, bC.text);
    final sim = Levenshtein.similarity(aC.text, bC.text);
    final mat = Levenshtein.matrix(aC.text, bC.text);
    final q = searchC.text.trim();
    final fuzzy = q.isEmpty ? <SearchResult<Product>>[] : Levenshtein.search(query: q, items: products, textOf: (p) => p.name);
    final exact = q.isEmpty ? 0 : products.where((p) => p.name.toLowerCase().contains(q.toLowerCase())).length;
    final th = Levenshtein.defaultThreshold(q.isEmpty ? 'x' : q);

    return Scaffold(appBar: AppBar(title: const Text('Mode Uji Levenshtein')), body: ListView(padding: const EdgeInsets.all(16), children: [
      Text('1) Hitung Jarak & Matriks D(i,j)', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      const Text('Operasi: insertion, deletion, substitution (cost 1). Hasil akhir = pojok kanan bawah matriks.', style: TextStyle(color: Colors.grey)),
      const SizedBox(height: 12),
      TextField(controller: aC, decoration: const InputDecoration(labelText: 'Kata kunci (yang diketik)'), onChanged: (_) => setState(() {})),
      const SizedBox(height: 10),
      TextField(controller: bC, decoration: const InputDecoration(labelText: 'Nama barang (di database)'), onChanged: (_) => setState(() {})),
      const SizedBox(height: 12),
      Card(child: Padding(padding: const EdgeInsets.all(14), child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
        Column(children: [Text('$dist', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppTheme.primary)), const Text('Jarak (distance)')]),
        Column(children: [Text('${(sim * 100).toStringAsFixed(1)}%', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppTheme.primary)), const Text('Kemiripan (similarity)')]),
      ]))),
      const SizedBox(height: 10),
      if (a.length <= 12 && b.length <= 14) SingleChildScrollView(scrollDirection: Axis.horizontal, child: DataTable(
        columnSpacing: 18, headingRowHeight: 32, dataRowMinHeight: 28, dataRowMaxHeight: 28,
        columns: [const DataColumn(label: Text('')), const DataColumn(label: Text('∅')), ...b.split('').map((c) => DataColumn(label: Text(c.toUpperCase())))],
        rows: List.generate(mat.length, (i) => DataRow(cells: [
          DataCell(Text(i == 0 ? '∅' : a[i - 1].toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold))),
          ...mat[i].map((v) => DataCell(Text('$v', style: TextStyle(fontWeight: (i == mat.length - 1 && v == dist) ? FontWeight.bold : FontWeight.normal, color: (i == mat.length - 1) ? AppTheme.primary : null)))),
        ])),
      )) else const Text('Matriks hanya ditampilkan bila kedua kata ≤ 12–14 karakter agar mudah dibaca di layar HP (perhitungan jarak tetap berjalan untuk kata panjang).', style: TextStyle(color: Colors.grey)),
      const SizedBox(height: 24),
      Text('2) Uji pada Data Barang Toko Kamu (${products.length} barang)', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      TextField(controller: searchC, decoration: const InputDecoration(labelText: 'Kata kunci uji (sengaja buat typo, mis. indomie, gulo, aqwa)', prefixIcon: Icon(Icons.search)), onChanged: (_) => setState(() {})),
      const SizedBox(height: 8),
      Text('Threshold aktif: ≤ $th   •   Fuzzy ditemukan: ${fuzzy.length}   •   Exact-match ditemukan: $exact', style: const TextStyle(fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      ...fuzzy.map((r) => Card(child: ListTile(title: Text(r.item.name), subtitle: Text('${r.item.code} • stok ${r.item.stock} ${r.item.unit}'), trailing: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text('jarak ${r.distance}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primary)), Text('${(r.similarity * 100).toStringAsFixed(0)}% mirip')])))),
      const SizedBox(height: 12),
      Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: AppTheme.primary.withOpacity(.07), borderRadius: BorderRadius.circular(12)), child: const Text('Cara pakai untuk pengujian skripsi (Bab 3.8): catat kata kunci uji, hasil Fuzzy vs Exact, jarak, dan apakah barang benar ditemukan. Contoh uji siap pakai ada di file spreadsheet pengujian yang menyertai proyek ini.')),
    ]));
  }
}
