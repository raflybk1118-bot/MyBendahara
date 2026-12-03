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
import 'product_form_screen.dart';
import 'levenshtein_lab_screen.dart';

/// Halaman Pencarian & Stok Barang — fitur inti Levenshtein Distance.
/// Layout chip dibuat Wrap agar tidak overflow ke kanan pada layar sempit.
class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});
  @override State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final queryC = TextEditingController();
  List<Product> all = []; bool loading = true; bool fuzzy = true;

  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final data = await AppDatabase.instance.products();
    if (!mounted) return;
    setState(() { all = data; loading = false; });
  }

  List<SearchResult<Product>> get results {
    final q = queryC.text.trim();
    if (q.isEmpty) return all.map((e) => SearchResult(e, 0, 1)).toList();
    if (!fuzzy) {
      return all.where((p) => p.name.toLowerCase().contains(q.toLowerCase())).map((e) => SearchResult(e, 0, 1)).toList();
    }
    return Levenshtein.search(query: q, items: all, textOf: (p) => p.name);
  }

  String? computeSuggestion(List<SearchResult<Product>> r) {
    final q = queryC.text.trim().toLowerCase();
    if (q.isEmpty || r.isEmpty) return null;
    final exact = all.any((p) => p.name.toLowerCase().contains(q));
    if (exact) return null;
    return r.first.item.name;
  }

  Future<void> _edit(Product? p) async {
    final saved = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => ProductFormScreen(product: p)));
    if (saved == true) await _load();
  }

  @override Widget build(BuildContext context) {
    final r = results;
    final sug = computeSuggestion(r);
    final cs = Theme.of(context).colorScheme;
    return Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 14, 16, 8), child: TextField(
        controller: queryC, onChanged: (_) => setState(() {}),
        decoration: InputDecoration(hintText: 'Cari barang…', prefixIcon: const Icon(Icons.search),
          suffixIcon: queryC.text.isEmpty ? null : IconButton(icon: const Icon(Icons.close),
            onPressed: () { queryC.clear(); setState(() {}); })))),
      // Dibungkus Wrap + tombol Uji dipindah ke baris yang sama agar tidak overflow.
      Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Row(children: [
        Expanded(child: Wrap(spacing: 8, runSpacing: 6, children: [
          ChoiceChip(label: const Text('Fuzzy (Levenshtein)'), selected: fuzzy, onSelected: (_) => setState(() => fuzzy = true)),
          ChoiceChip(label: const Text('Exact match'), selected: !fuzzy, onSelected: (_) => setState(() => fuzzy = false)),
        ])),
        TextButton.icon(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LevenshteinLabScreen())),
          icon: const Icon(Icons.science_outlined, size: 18), label: const Text('Uji')),
      ])),
      if (sug != null) Container(width: double.infinity, margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: AppTheme.primary.withOpacity(.10), borderRadius: BorderRadius.circular(12)),
        child: Text.rich(TextSpan(style: TextStyle(color: cs.onSurface), children: [
          const TextSpan(text: 'Mungkin maksud Anda: '),
          TextSpan(text: sug, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primary)),
          TextSpan(text: '  (jarak ${r.first.distance})'),
        ]), maxLines: 2, overflow: TextOverflow.ellipsis)),
      Expanded(child: loading ? const Center(child: CircularProgressIndicator()) :
        r.isEmpty ? EmptyState(icon: Icons.search_off_rounded, title: 'Tidak ditemukan',
          message: 'Tidak ada barang untuk "${queryC.text}". ${fuzzy ? 'Coba kata kunci lain.' : ' Aktifkan mode Fuzzy (Levenshtein) untuk toleransi typo.'}')
        : RefreshIndicator(onRefresh: _load, child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 90), itemCount: r.length, itemBuilder: (_, i) {
            final item = r[i];
            return ProductTile(product: item.item,
              subtitle: '${item.item.categoryName} • ${item.item.code}${queryC.text.trim().isEmpty || !fuzzy ? '' : ' • jarak ${item.distance} • mirip ${(item.similarity * 100).toStringAsFixed(0)}%'}',
              onTap: () => _edit(item.item),
              trailing: PopupMenuButton<String>(onSelected: (v) async {
                if (v == 'edit') await _edit(item.item);
                if (v == 'delete') {
                  final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
                    title: const Text('Hapus barang?'), content: Text('Hapus "${item.item.name}" dari stok?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
                      FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Hapus'))]));
                  if (ok == true) { await AppDatabase.instance.deleteProduct(item.item.id!); await _load(); }
                }
              }, itemBuilder: (_) => const [PopupMenuItem(value: 'edit', child: Text('Ubah')), PopupMenuItem(value: 'delete', child: Text('Hapus'))]),
            );
          }))),
    ]);
  }
}
