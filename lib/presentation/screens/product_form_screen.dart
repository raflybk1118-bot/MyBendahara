// MyBendahara — Aplikasi Android Manajemen Stok dan Pembukuan Toko
// Berbasis Flutter Menggunakan Algoritma Levenshtein Distance.
// Copyright © 2026 Muhammad Rafly Novryandry (NPM 22010139),
// Program Studi Informatika, Universitas Dehasen Bengkulu.
// Seluruh hak cipta dilindungi undang-undang.

import 'dart:io';
import 'package:flutter/material.dart';
import '../../core/image_helper.dart';
import '../../data/app_database.dart';
import '../../models/models.dart';

class ProductFormScreen extends StatefulWidget {
  final Product? product;
  const ProductFormScreen({super.key, this.product});
  @override State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController code, name, buy, sell, stock, minStock, unit;
  List<Category> cats = []; int? catId; bool saving = false;
  String? imagePath; // foto produk terpilih (path file lokal)

  @override void initState() {
    super.initState();
    final p = widget.product;
    code = TextEditingController(text: p?.code ?? 'BRG${DateTime.now().millisecondsSinceEpoch % 100000}');
    name = TextEditingController(text: p?.name ?? '');
    buy = TextEditingController(text: p == null ? '' : p.buyPrice.toStringAsFixed(0));
    sell = TextEditingController(text: p == null ? '' : p.sellPrice.toStringAsFixed(0));
    stock = TextEditingController(text: p?.stock.toString() ?? '0');
    minStock = TextEditingController(text: (p?.minStock ?? 10).toString());
    unit = TextEditingController(text: p?.unit ?? 'pcs');
    catId = p?.categoryId;
    imagePath = p?.imagePath;
    AppDatabase.instance.categories().then((v) => setState(() { cats = v; catId ??= v.isEmpty ? null : v.first.id; }));
  }

  Future<void> _pickImage(bool camera) async {
    final file = await ImageHelper.pick(fromCamera: camera);
    if (file == null) return;
    final uid = AppDatabase.instance.userId ?? 0;
    final saved = await ImageHelper.persist(file, userId: uid);
    if (!mounted) return;
    setState(() => imagePath = saved);
  }

  void _showPickSheet() {
    showModalBottomSheet(context: context, builder: (c) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
      ListTile(leading: const Icon(Icons.photo_camera_outlined), title: const Text('Ambil dari kamera'),
        onTap: () { Navigator.pop(c); _pickImage(true); }),
      ListTile(leading: const Icon(Icons.photo_library_outlined), title: const Text('Pilih dari galeri'),
        onTap: () { Navigator.pop(c); _pickImage(false); }),
      if (imagePath != null) ListTile(leading: const Icon(Icons.delete_outline), title: const Text('Hapus foto'),
        onTap: () { Navigator.pop(c); setState(() => imagePath = null); }),
    ])));
  }

  Future<void> _addCategory() async {
    final ctrl = TextEditingController();
    final saved = await showDialog<String>(context: context, builder: (c) => AlertDialog(
      title: const Text('Kategori baru'),
      content: TextField(controller: ctrl, autofocus: true, decoration: const InputDecoration(labelText: 'Nama kategori')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: const Text('Batal')),
        FilledButton(onPressed: () => Navigator.pop(c, ctrl.text.trim()), child: const Text('Simpan'))]));
    if (saved == null || saved.isEmpty) return;
    await AppDatabase.instance.addCategory(saved);
    final v = await AppDatabase.instance.categories();
    if (!mounted) return;
    setState(() { cats = v; catId = v.lastWhere((e) => e.name == saved, orElse: () => v.first).id; });
  }

  Future<void> _save() async {
    if (!formKey.currentState!.validate() || catId == null) return;
    setState(() => saving = true);
    final oldImage = widget.product?.imagePath;
    final p = Product(id: widget.product?.id, code: code.text.trim(), name: name.text.trim(), categoryId: catId!,
      buyPrice: double.tryParse(buy.text.replaceAll('.', '').replaceAll(',', '.')) ?? 0,
      sellPrice: double.tryParse(sell.text.replaceAll('.', '').replaceAll(',', '.')) ?? 0,
      stock: int.tryParse(stock.text) ?? 0, minStock: int.tryParse(minStock.text) ?? 10,
      unit: unit.text.trim().isEmpty ? 'pcs' : unit.text.trim(), imagePath: imagePath);
    final db = AppDatabase.instance;
    if (widget.product == null) { await db.addProduct(p); } else { await db.updateProduct(p); }
    // Foto lama yang diganti/dihapus dibersihkan dari penyimpanan.
    if (oldImage != null && oldImage != imagePath) await ImageHelper.deleteIfExists(oldImage);
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  InputDecoration dec(String label) => InputDecoration(labelText: label);
  String? req(String? v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null;

  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.product == null ? 'Tambah Barang' : 'Ubah Barang')),
    body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Form(key: formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Foto produk', style: Theme.of(context).textTheme.labelLarge),
      const SizedBox(height: 8),
      InkWell(onTap: _showPickSheet, borderRadius: BorderRadius.circular(14), child: Container(
        width: double.infinity, height: 170,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Theme.of(context).colorScheme.outlineVariant)),
        child: imagePath != null
          ? ClipRRect(borderRadius: BorderRadius.circular(13),
              child: Image.file(File(imagePath!), fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.broken_image_outlined, size: 40))))
          : const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.add_a_photo_outlined, size: 40), SizedBox(height: 8),
              Text('Ketuk untuk upload foto produk'), Text('(kamera / galeri)', style: TextStyle(fontSize: 12)),
            ]),
      )),
      const SizedBox(height: 16),
      TextFormField(controller: code, decoration: dec('Kode barang'), validator: req),
      const SizedBox(height: 12),
      TextFormField(controller: name, decoration: dec('Nama barang'), validator: req),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: DropdownButtonFormField<int>(value: catId, decoration: dec('Kategori'),
          items: cats.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
          onChanged: (v) => setState(() => catId = v))),
        const SizedBox(width: 8),
        IconButton.outlined(onPressed: _addCategory, icon: const Icon(Icons.add), tooltip: 'Kategori baru'),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: TextFormField(controller: buy, keyboardType: TextInputType.number, decoration: dec('Harga beli (Rp)'), validator: req)),
        const SizedBox(width: 12),
        Expanded(child: TextFormField(controller: sell, keyboardType: TextInputType.number, decoration: dec('Harga jual (Rp)'), validator: req))]),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: TextFormField(controller: stock, keyboardType: TextInputType.number, decoration: dec('Stok'), validator: req)),
        const SizedBox(width: 12),
        Expanded(child: TextFormField(controller: minStock, keyboardType: TextInputType.number, decoration: dec('Stok minimum'))),
        const SizedBox(width: 12),
        Expanded(child: TextFormField(controller: unit, decoration: dec('Satuan')))]),
      const SizedBox(height: 20),
      SizedBox(width: double.infinity, height: 50,
        child: FilledButton(onPressed: saving ? null : _save, child: Text(saving ? 'Menyimpan…' : 'Simpan'))),
    ]))),
  );
}
