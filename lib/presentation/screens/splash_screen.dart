// MyBendahara — Aplikasi Android Manajemen Stok dan Pembukuan Toko
// Berbasis Flutter Menggunakan Algoritma Levenshtein Distance.
// Copyright © 2026 Muhammad Rafly Novryandry (NPM 22010139),
// Program Studi Informatika, Universitas Dehasen Bengkulu.
// Seluruh hak cipta dilindungi undang-undang.

import 'package:flutter/material.dart';
import '../../core/theme.dart';

/// Loading screen saat aplikasi dibuka: logo membesar halus (pulse),
/// nama aplikasi memudar masuk, lalu indikator memuat melingkar.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat(reverse: true);
  late final Animation<double> _scale = Tween<double>(begin: .92, end: 1.06).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut));
  late final Animation<double> _fade = Tween<double>(begin: .25, end: 1).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut));

  @override void dispose() { _c.dispose(); super.dispose(); }

  @override Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(body: Container(
      decoration: BoxDecoration(gradient: LinearGradient(
        begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: dark ? const [Color(0xFF0B4F4A), Color(0xFF0F172A)] : const [AppTheme.primary, Color(0xFF14B8A6)])),
      child: SafeArea(child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        ScaleTransition(scale: _scale, child: FadeTransition(opacity: _fade, child: Container(
          width: 96, height: 96,
          decoration: BoxDecoration(color: Colors.white.withOpacity(.16), borderRadius: BorderRadius.circular(26),
            border: Border.all(color: Colors.white.withOpacity(.35))),
          child: const Icon(Icons.account_balance_wallet_rounded, color: Colors.white, size: 50)))),
        const SizedBox(height: 20),
        const Text('MyBendahara', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: .2)),
        const SizedBox(height: 6),
        Text('Manajemen Stok & Pembukuan Toko', style: TextStyle(color: Colors.white.withOpacity(.85), fontSize: 13)),
        const SizedBox(height: 34),
        const SizedBox(width: 30, height: 30, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3)),
        const SizedBox(height: 12),
        Text('Memuat aplikasi…', style: TextStyle(color: Colors.white.withOpacity(.8), fontSize: 12)),
      ]))),
    ));
  }
}
