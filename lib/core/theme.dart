// MyBendahara — Aplikasi Android Manajemen Stok dan Pembukuan Toko
// Berbasis Flutter Menggunakan Algoritma Levenshtein Distance.
// Copyright © 2026 Muhammad Rafly Novryandry (NPM 22010139),
// Program Studi Informatika, Universitas Dehasen Bengkulu.
// Seluruh hak cipta dilindungi undang-undang.

import 'package:flutter/material.dart';

/// Token desain MyBendahara. Primary Teal #0F766E, Accent Amber #F59E0B.
/// Tema terang & gelap berbagi token yang sama.
abstract final class AppTheme {
  static const primary = Color(0xFF0F766E);
  static const primaryDark = Color(0xFF0B4F4A);
  static const accent = Color(0xFFF59E0B);
  static const income = Color(0xFF16A34A);
  static const expense = Color(0xFFDC2626);
  static const lowStock = Color(0xFFF59E0B);
  static const outStock = Color(0xFFDC2626);

  static ThemeData _base(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(seedColor: primary, brightness: brightness);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: brightness == Brightness.dark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBarTheme: const AppBarTheme(backgroundColor: primary, foregroundColor: Colors.white, centerTitle: false),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(backgroundColor: accent, foregroundColor: Colors.white),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(backgroundColor: primary, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)))),
      inputDecorationTheme: InputDecorationTheme(border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: brightness == Brightness.dark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)))),
      navigationBarTheme: NavigationBarThemeData(height: 66, indicatorColor: primary.withOpacity(brightness == Brightness.dark ? .35 : .16)),
    );
  }

  static ThemeData get light => _base(Brightness.light);
  static ThemeData get dark => _base(Brightness.dark);
}

String formatRupiah(num v) => 'Rp ${v.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
