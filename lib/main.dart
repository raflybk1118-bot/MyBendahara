// MyBendahara — Aplikasi Android Manajemen Stok dan Pembukuan Toko
// Berbasis Flutter Menggunakan Algoritma Levenshtein Distance.
// Copyright © 2026 Muhammad Rafly Novryandry (NPM 22010139),
// Program Studi Informatika, Universitas Dehasen Bengkulu.
// Seluruh hak cipta dilindungi undang-undang.

import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/app_settings.dart';
import 'core/theme.dart';
import 'data/account_database.dart';
import 'data/app_database.dart';
import 'models/models.dart';
import 'presentation/screens/dashboard_screen.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/product_form_screen.dart';
import 'presentation/screens/product_list_screen.dart';
import 'presentation/screens/report_screen.dart';
import 'presentation/screens/settings_screen.dart';
import 'presentation/screens/splash_screen.dart';
import 'presentation/screens/transaction_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  await AppSettings.instance.load();
  runApp(const MyBendaharaApp());
}

class MyBendaharaApp extends StatelessWidget {
  const MyBendaharaApp({super.key});
  @override Widget build(BuildContext context) => AnimatedBuilder(
    animation: AppSettings.instance,
    builder: (_, __) => MaterialApp(
      title: 'MyBendahara',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: AppSettings.instance.mode,
      home: const _Root(),
    ));
}

class _Root extends StatefulWidget {
  const _Root();
  @override State<_Root> createState() => _RootState();
}

class _RootState extends State<_Root> {
  UserAccount? account;
  bool ready = false; // sesi dimuat
  bool showSplash = true; // loading screen menarik di awal

  @override void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    final minWait = Future.delayed(const Duration(milliseconds: 2200)); // splash tampil cukup lama untuk dinikmati
    final prefs = await SharedPreferences.getInstance();
    final uid = prefs.getInt('session_user_id');
    UserAccount? acc;
    if (uid != null) {
      acc = await AccountDatabase.instance.byId(uid);
      if (acc != null) await AppDatabase.instance.openForUser(acc.id!);
    }
    await minWait;
    if (!mounted) return;
    setState(() { account = acc; ready = true; showSplash = false; });
  }

  Future<void> _onLoggedIn(UserAccount acc) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('session_user_id', acc.id!);
    // Pemilik -> database sendiri; Karyawan -> database pemiliknya.
    await AppDatabase.instance.openForUser(acc.dataOwnerId);
    if (!mounted) return;
    setState(() => account = acc);
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('session_user_id');
    await AppDatabase.instance.close();
    if (!mounted) return;
    setState(() => account = null);
  }

  @override Widget build(BuildContext context) {
    if (showSplash || !ready) return const SplashScreen();
    final acc = account;
    if (acc == null) return LoginScreen(onLoggedIn: _onLoggedIn);
    return MainShell(account: acc,
      onAccountUpdated: (updated) => setState(() => account = updated),
      onLogout: _logout);
  }
}

class MainShell extends StatefulWidget {
  final UserAccount account;
  final void Function(UserAccount updated) onAccountUpdated;
  final VoidCallback onLogout;
  const MainShell({super.key, required this.account, required this.onAccountUpdated, required this.onLogout});
  @override State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;

  @override Widget build(BuildContext context) {
    final acc = widget.account;
    final isOwner = acc.isOwner;

    // Daftar tab dibangun berdasarkan ROLE:
    // Pemilik  -> Beranda, Stok, Transaksi, Laporan, Pengaturan (semua).
    // Karyawan -> Beranda, Stok, Transaksi, Pengaturan (TANPA Laporan).
    final tabs = <({String title, Widget page, NavigationDestination dest})>[
      (title: 'Beranda',
       page: DashboardScreen(storeName: acc.storeName, isOwner: isOwner, onGoTab: (i) => setState(() => index = i)),
       dest: const NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Beranda')),
      (title: 'Stok & Pencarian',
       page: const ProductListScreen(),
       dest: const NavigationDestination(icon: Icon(Icons.inventory_2_outlined), selectedIcon: Icon(Icons.inventory_2), label: 'Stok')),
      (title: 'Transaksi',
       page: const TransactionScreen(),
       dest: const NavigationDestination(icon: Icon(Icons.swap_horiz_outlined), selectedIcon: Icon(Icons.swap_horiz), label: 'Transaksi')),
      if (isOwner)
        (title: 'Laporan',
         page: ReportScreen(storeName: acc.storeName),
         dest: const NavigationDestination(icon: Icon(Icons.bar_chart_outlined), selectedIcon: Icon(Icons.bar_chart), label: 'Laporan')),
      (title: 'Pengaturan',
       page: SettingsScreen(account: acc, onAccountUpdated: widget.onAccountUpdated),
       dest: const NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Pengaturan')),
    ];
    final safeIndex = index.clamp(0, tabs.length - 1);

    return Scaffold(
      appBar: AppBar(title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(acc.storeName, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
        Text('${tabs[safeIndex].title} • ${acc.username} (${acc.roleLabel})', maxLines: 1, overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.normal)),
      ]), actions: [IconButton(onPressed: widget.onLogout, icon: const Icon(Icons.logout), tooltip: 'Keluar')]),
      body: IndexedStack(index: safeIndex, children: tabs.map((t) => t.page).toList()),
      floatingActionButton: safeIndex == 1 ? FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProductFormScreen())),
        icon: const Icon(Icons.add), label: const Text('Barang')) : null,
      bottomNavigationBar: NavigationBar(selectedIndex: safeIndex, onDestinationSelected: (i) => setState(() => index = i),
        destinations: tabs.map((t) => t.dest).toList()),
    );
  }
}
