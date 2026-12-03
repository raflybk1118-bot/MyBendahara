// MyBendahara — Aplikasi Android Manajemen Stok dan Pembukuan Toko
// Berbasis Flutter Menggunakan Algoritma Levenshtein Distance.
// Copyright © 2026 Muhammad Rafly Novryandry (NPM 22010139),
// Program Studi Informatika, Universitas Dehasen Bengkulu.
// Seluruh hak cipta dilindungi undang-undang.

import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../data/account_database.dart';
import '../../models/models.dart';

/// Halaman masuk & daftar akun.
/// "Daftar Toko" membuat akun PEMILIK (akses semua halaman).
/// Akun KARYAWAN dibuat oleh pemilik dari tab Pengaturan -> Akun Karyawan,
/// lalu masuk lewat tab "Masuk" di sini (tanpa tab Laporan).
/// TIDAK ada cantuman akun demo.
class LoginScreen extends StatefulWidget {
  final void Function(UserAccount account) onLoggedIn;
  const LoginScreen({super.key, required this.onLoggedIn});
  @override State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool isRegister = false;

  @override Widget build(BuildContext context) => Scaffold(body: SafeArea(child: Center(child: SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 80, height: 80, decoration: BoxDecoration(color: AppTheme.primary, borderRadius: BorderRadius.circular(22)),
        child: const Icon(Icons.account_balance_wallet_rounded, color: Colors.white, size: 40)),
      const SizedBox(height: 14),
      Text('MyBendahara', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800, color: AppTheme.primary)),
      const SizedBox(height: 4),
      const Text('Manajemen Stok & Pembukuan untuk Semua Toko', textAlign: TextAlign.center),
      const SizedBox(height: 8),
      Text('© 2026 Muhammad Rafly Novryandry', textAlign: TextAlign.center,
        style: TextStyle(fontSize: 11.5, color: Theme.of(context).colorScheme.onSurfaceVariant)),
      const SizedBox(height: 22),
      SegmentedButton<bool>(
        segments: const [
          ButtonSegment(value: false, icon: Icon(Icons.login), label: Text('Masuk')),
          ButtonSegment(value: true, icon: Icon(Icons.person_add_alt_1), label: Text('Daftar Toko')),
        ],
        selected: {isRegister},
        onSelectionChanged: (s) => setState(() => isRegister = s.first),
      ),
      const SizedBox(height: 18),
      if (isRegister)
        _RegisterForm(onDone: widget.onLoggedIn)
      else
        _LoginForm(onDone: widget.onLoggedIn),
    ])))));
}

class _LoginForm extends StatefulWidget {
  final void Function(UserAccount) onDone;
  const _LoginForm({required this.onDone});
  @override State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final userC = TextEditingController(); final passC = TextEditingController();
  bool obscure = true, loading = false; String? error;

  Future<void> _submit() async {
    if (userC.text.trim().isEmpty || passC.text.isEmpty) { setState(() => error = 'Isi username dan password terlebih dahulu.'); return; }
    setState(() { loading = true; error = null; });
    final acc = await AccountDatabase.instance.login(userC.text, passC.text);
    if (!mounted) return;
    setState(() => loading = false);
    if (acc == null) { setState(() => error = 'Username atau password salah.'); return; }
    widget.onDone(acc);
  }

  @override Widget build(BuildContext context) => Column(children: [
    TextField(controller: userC, textInputAction: TextInputAction.next,
      decoration: const InputDecoration(labelText: 'Username', prefixIcon: Icon(Icons.person_outline))),
    const SizedBox(height: 12),
    TextField(controller: passC, obscureText: obscure, onSubmitted: (_) => _submit(),
      decoration: InputDecoration(labelText: 'Password', prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(icon: Icon(obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined), onPressed: () => setState(() => obscure = !obscure)))),
    if (error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(error!, style: const TextStyle(color: AppTheme.expense))),
    const SizedBox(height: 18),
    SizedBox(width: double.infinity, height: 50,
      child: FilledButton(onPressed: loading ? null : _submit, child: loading
        ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
        : const Text('Masuk'))),
    const SizedBox(height: 10),
    const Text('Belum punya akun? Pilih tab "Daftar Toko" di atas.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
  ]);
}

class _RegisterForm extends StatefulWidget {
  final void Function(UserAccount) onDone;
  const _RegisterForm({required this.onDone});
  @override State<_RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<_RegisterForm> {
  final storeC = TextEditingController(); final userC = TextEditingController();
  final passC = TextEditingController(); final pass2C = TextEditingController();
  final addressC = TextEditingController(); final phoneC = TextEditingController();
  bool obscure = true, loading = false; String? error;

  Future<void> _submit() async {
    final store = storeC.text.trim(); final user = userC.text.trim();
    if (store.isEmpty || user.isEmpty || passC.text.isEmpty) { setState(() => error = 'Nama toko, username, dan password wajib diisi.'); return; }
    if (user.contains(' ')) { setState(() => error = 'Username tidak boleh mengandung spasi.'); return; }
    if (passC.text.length < 4) { setState(() => error = 'Password minimal 4 karakter.'); return; }
    if (passC.text != pass2C.text) { setState(() => error = 'Konfirmasi password tidak sama.'); return; }
    setState(() { loading = true; error = null; });
    final db = AccountDatabase.instance;
    if (await db.usernameExists(user)) {
      if (!mounted) return;
      setState(() { loading = false; error = 'Username "$user" sudah dipakai. Coba username lain.'; });
      return;
    }
    final acc = await db.register(username: user, password: passC.text, storeName: store, address: addressC.text, phone: phoneC.text);
    if (!mounted) return;
    setState(() => loading = false);
    widget.onDone(acc);
  }

  @override Widget build(BuildContext context) => Column(children: [
    TextField(controller: storeC, textInputAction: TextInputAction.next,
      decoration: const InputDecoration(labelText: 'Nama toko *', prefixIcon: Icon(Icons.storefront_outlined), hintText: 'mis. Toko Berkah Jaya')),
    const SizedBox(height: 12),
    TextField(controller: userC, textInputAction: TextInputAction.next,
      decoration: const InputDecoration(labelText: 'Username (ID login) *', prefixIcon: Icon(Icons.person_outline), hintText: 'mis. berkahjaya')),
    const SizedBox(height: 12),
    TextField(controller: passC, obscureText: obscure,
      decoration: InputDecoration(labelText: 'Password *', prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(icon: Icon(obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined), onPressed: () => setState(() => obscure = !obscure)))),
    const SizedBox(height: 12),
    TextField(controller: pass2C, obscureText: obscure,
      decoration: const InputDecoration(labelText: 'Konfirmasi password *', prefixIcon: Icon(Icons.lock_outline))),
    const SizedBox(height: 12),
    TextField(controller: addressC, textInputAction: TextInputAction.next,
      decoration: const InputDecoration(labelText: 'Alamat toko (opsional)', prefixIcon: Icon(Icons.location_on_outlined))),
    const SizedBox(height: 12),
    TextField(controller: phoneC, keyboardType: TextInputType.phone, onSubmitted: (_) => _submit(),
      decoration: const InputDecoration(labelText: 'No. HP / WA (opsional)', prefixIcon: Icon(Icons.phone_outlined))),
    if (error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(error!, style: const TextStyle(color: AppTheme.expense))),
    const SizedBox(height: 18),
    SizedBox(width: double.infinity, height: 50,
      child: FilledButton(onPressed: loading ? null : _submit, child: loading
        ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
        : const Text('Daftar & Masuk'))),
    const SizedBox(height: 10),
    const Text('Datamu tersimpan terpisah dan hanya bisa diakses akun ini.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
  ]);
}
