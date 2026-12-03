// MyBendahara — Aplikasi Android Manajemen Stok dan Pembukuan Toko
// Berbasis Flutter Menggunakan Algoritma Levenshtein Distance.
// Copyright © 2026 Muhammad Rafly Novryandry (NPM 22010139),
// Program Studi Informatika, Universitas Dehasen Bengkulu.
// Seluruh hak cipta dilindungi undang-undang.

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pengaturan aplikasi (tema gelap/terang) — tersimpan per-perangkat.
class AppSettings extends ChangeNotifier {
  AppSettings._();
  static final instance = AppSettings._();

  ThemeMode mode = ThemeMode.system;
  static const _key = 'theme_mode'; // system | light | dark

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    switch (p.getString(_key)) {
      case 'light': mode = ThemeMode.light;
      case 'dark': mode = ThemeMode.dark;
      default: mode = ThemeMode.system;
    }
    notifyListeners();
  }

  Future<void> setMode(ThemeMode m) async {
    mode = m;
    final p = await SharedPreferences.getInstance();
    await p.setString(_key, m == ThemeMode.dark ? 'dark' : m == ThemeMode.light ? 'light' : 'system');
    notifyListeners();
  }
}
