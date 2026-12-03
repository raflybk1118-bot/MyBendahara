// MyBendahara — Aplikasi Android Manajemen Stok dan Pembukuan Toko
// Berbasis Flutter Menggunakan Algoritma Levenshtein Distance.
// Copyright © 2026 Muhammad Rafly Novryandry (NPM 22010139),
// Program Studi Informatika, Universitas Dehasen Bengkulu.
// Seluruh hak cipta dilindungi undang-undang.

import 'dart:io';
import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../models/models.dart';

/// Kartu statistik yang aman terhadap overflow (teks nilai menyusut otomatis).
class StatCard extends StatelessWidget {
  final IconData icon; final String label; final String value; final Color color;
  const StatCard({super.key, required this.icon, required this.label, required this.value, required this.color});
  @override Widget build(BuildContext context) => Card(child: Padding(
    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
    child: LayoutBuilder(builder: (context, c) => Column(
      mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 6),
        Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        const SizedBox(height: 2),
        SizedBox(width: c.maxWidth, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
          child: Text(value, maxLines: 1, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)))),
      ]))));
}

/// Foto produk (atau huruf inisial bila tidak ada foto).
class ProductAvatar extends StatelessWidget {
  final Product product; final double radius;
  const ProductAvatar({super.key, required this.product, this.radius = 22});
  @override Widget build(BuildContext context) {
    if (product.hasImage) {
      final f = File(product.imagePath!);
      return ClipRRect(borderRadius: BorderRadius.circular(radius * .55),
        child: Image.file(f, width: radius * 2, height: radius * 2, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _initial(context)));
    }
    return _initial(context);
  }
  Widget _initial(BuildContext context) => CircleAvatar(radius: radius,
    backgroundColor: AppTheme.primary.withOpacity(.13),
    child: Text(product.name.characters.first.toUpperCase(), style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold)));
}

class ProductTile extends StatelessWidget {
  final Product product; final String? subtitle; final VoidCallback? onTap; final Widget? trailing;
  const ProductTile({super.key, required this.product, this.subtitle, this.onTap, this.trailing});
  @override Widget build(BuildContext context) {
    final badge = product.isOut
        ? ('Habis', AppTheme.outStock, AppTheme.outStock.withOpacity(.12))
        : product.isLow
            ? ('Menipis', AppTheme.lowStock, AppTheme.lowStock.withOpacity(.15))
            : ('Tersedia', AppTheme.income, AppTheme.income.withOpacity(.12));
    final cs = Theme.of(context).colorScheme;
    return Card(child: ListTile(
      onTap: onTap,
      leading: ProductAvatar(product: product),
      title: Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle ?? '${product.categoryName} • ${product.code}\n${formatRupiah(product.sellPrice)} / ${product.unit}',
        maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: cs.onSurfaceVariant)),
      isThreeLine: subtitle == null,
      trailing: trailing ?? ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 86),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
          FittedBox(fit: BoxFit.scaleDown, child: Text('${product.stock} ${product.unit}', style: const TextStyle(fontWeight: FontWeight.bold))),
          const SizedBox(height: 4),
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(color: badge.$3, borderRadius: BorderRadius.circular(99)),
            child: Text(badge.$1, maxLines: 1, style: TextStyle(color: badge.$2, fontSize: 11, fontWeight: FontWeight.w700))),
        ])),
    ));
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon; final String title; final String message;
  const EmptyState({super.key, this.icon = Icons.inbox_outlined, required this.title, required this.message});
  @override Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(32), child: Column(mainAxisSize: MainAxisSize.min, children: [
    Icon(icon, size: 64, color: Theme.of(context).colorScheme.outline),
    const SizedBox(height: 12),
    Text(title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
    const SizedBox(height: 6),
    Text(message, textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
  ])));
}
