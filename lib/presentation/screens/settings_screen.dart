// MyBendahara — Aplikasi Android Manajemen Stok dan Pembukuan Toko
// Berbasis Flutter Menggunakan Algoritma Levenshtein Distance.
// Copyright © 2026 Muhammad Rafly Novryandry (NPM 22010139),
// Program Studi Informatika, Universitas Dehasen Bengkulu.
// Seluruh hak cipta dilindungi undang-undang.

import 'package:flutter/material.dart';
import '../../core/app_settings.dart';
import '../../core/theme.dart';
import '../../data/account_database.dart';
import '../../models/models.dart';

/// Pengaturan.
/// - PEMILIK: identitas toko, tema, ganti password, kelola akun Karyawan.
/// - KARYAWAN: hanya tema & ganti password sendiri (identitas toko dikunci,
///   dikelola oleh Pemilik). Karyawan juga tidak punya tab Laporan.
class SettingsScreen extends StatefulWidget {
  final UserAccount account;
  final void Function(UserAccount updated) onAccountUpdated;
  const SettingsScreen({super.key, required this.account, required this.onAccountUpdated});
  @override State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final storeC = TextEditingController(text: widget.account.storeName);
  late final addressC = TextEditingController(text: widget.account.address);
  late final phoneC = TextEditingController(text: widget.account.phone);
  final oldPassC = TextEditingController(); final newPassC = TextEditingController();
  bool savingStore = false, savingPass = false;
  List<UserAccount> employees = [];

  bool get isOwner => widget.account.isOwner;

  @override void initState() { super.initState(); if (isOwner) _loadEmployees(); }

  Future<void> _loadEmployees() async {
    final list = await AccountDatabase.instance.employeesOf(widget.account.id!);
    if (!mounted) return;
    setState(() => employees = list);
  }

  Future<void> _saveStore() async {
    if (storeC.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nama toko tidak boleh kosong.')));
      return;
    }
    setState(() => savingStore = true);
    await AccountDatabase.instance.updateStore(widget.account.id!, storeName: storeC.text, address: addressC.text, phone: phoneC.text);
    final updated = await AccountDatabase.instance.byId(widget.account.id!);
    if (!mounted) return;
    setState(() => savingStore = false);
    if (updated != null) widget.onAccountUpdated(updated);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pengaturan toko disimpan.')));
  }

  Future<void> _changePassword() async {
    if (oldPassC.text != widget.account.password) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password lama salah.')));
      return;
    }
    if (newPassC.text.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password baru minimal 4 karakter.')));
      return;
    }
    setState(() => savingPass = true);
    await AccountDatabase.instance.changePassword(widget.account.id!, newPassC.text);
    final updated = await AccountDatabase.instance.byId(widget.account.id!);
    if (!mounted) return;
    setState(() => savingPass = false);
    oldPassC.clear(); newPassC.clear();
    if (updated != null) widget.onAccountUpdated(updated);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password berhasil diganti.')));
  }

  Future<void> _addEmployee() async {
    final userC = TextEditingController(); final passC = TextEditingController();
    final saved = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
      title: const Text('Tambah Akun Karyawan'),
      // Konten dapat digulir agar tidak overflow saat keyboard tampil
      // (menghilangkan garis "BOTTOM OVERFLOWED" pada dialog).
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('Karyawan masuk memakai akun ini dan memakai data toko yang sama, tetapi tidak dapat membuka Laporan.', style: TextStyle(fontSize: 12.5)),
        const SizedBox(height: 12),
        TextField(controller: userC, autofocus: true, textInputAction: TextInputAction.next,
          decoration: const InputDecoration(labelText: 'Username karyawan')),
        const SizedBox(height: 10),
        TextField(controller: passC, obscureText: true,
          decoration: const InputDecoration(labelText: 'Password karyawan')),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Simpan')),
      ]));
    if (saved != true) return;
    final u = userC.text.trim(); final p = passC.text;
    if (u.isEmpty || p.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Username dan password karyawan wajib diisi.')));
      return;
    }
    if (await AccountDatabase.instance.usernameExists(u)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Username "$u" sudah dipakai.')));
      return;
    }
    await AccountDatabase.instance.addEmployee(owner: widget.account, username: u, password: p);
    await _loadEmployees();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Akun karyawan "$u" dibuat. Sampaikan username & password ini ke karyawanmu.')));
  }

  Future<void> _deleteEmployee(UserAccount emp) async {
    final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
      title: const Text('Hapus akun karyawan?'),
      content: Text('Akun "${emp.username}" tidak dapat masuk lagi. Data toko tidak terhapus.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Hapus')),
      ]));
    if (ok != true) return;
    await AccountDatabase.instance.deleteEmployee(emp.id!);
    await _loadEmployees();
  }

  @override Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final mode = AppSettings.instance.mode;
    String modeLabel(ThemeMode m) => switch (m) { ThemeMode.dark => 'Gelap', ThemeMode.light => 'Terang', _ => 'Ikuti HP' };
    return ListView(padding: const EdgeInsets.fromLTRB(16, 14, 16, 28), children: [
      if (isOwner) ...[
        Text('Identitas Toko', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        TextField(controller: storeC, decoration: const InputDecoration(labelText: 'Nama toko *', prefixIcon: Icon(Icons.storefront_outlined))),
        const SizedBox(height: 12),
        TextField(controller: addressC, decoration: const InputDecoration(labelText: 'Alamat toko', prefixIcon: Icon(Icons.location_on_outlined))),
        const SizedBox(height: 12),
        TextField(controller: phoneC, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'No. HP / WA', prefixIcon: Icon(Icons.phone_outlined))),
        const SizedBox(height: 12),
        SizedBox(height: 48, child: FilledButton(onPressed: savingStore ? null : _saveStore, child: Text(savingStore ? 'Menyimpan…' : 'Simpan Identitas Toko'))),
        const SizedBox(height: 24),
      ],
      Text('Tampilan', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 6),
      Text('Pilih mode terang atau gelap. Pilihan tersimpan otomatis.', style: TextStyle(color: cs.onSurfaceVariant)),
      const SizedBox(height: 10),
      SegmentedButton<ThemeMode>(
        segments: const [
          ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.brightness_auto_outlined), label: Text('Ikuti HP')),
          ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode_outlined), label: Text('Terang')),
          ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode_outlined), label: Text('Gelap')),
        ],
        selected: {mode},
        onSelectionChanged: (s) => AppSettings.instance.setMode(s.first),
      ),
      const SizedBox(height: 8),
      Text('Mode saat ini: ${modeLabel(mode)}', style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.primary)),
      const SizedBox(height: 24),
      Text('Keamanan', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 10),
      TextField(controller: oldPassC, obscureText: true, decoration: const InputDecoration(labelText: 'Password lama', prefixIcon: Icon(Icons.lock_outline))),
      const SizedBox(height: 12),
      TextField(controller: newPassC, obscureText: true, decoration: const InputDecoration(labelText: 'Password baru', prefixIcon: Icon(Icons.lock_reset_outlined))),
      const SizedBox(height: 12),
      SizedBox(height: 48, child: OutlinedButton(onPressed: savingPass ? null : _changePassword, child: Text(savingPass ? 'Menyimpan…' : 'Ganti Password'))),

      if (isOwner) ...[
        const SizedBox(height: 24),
        Row(children: [
          Expanded(child: Text('Akun Karyawan', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800))),
          FilledButton.tonalIcon(onPressed: _addEmployee, icon: const Icon(Icons.person_add_alt_1, size: 18), label: const Text('Tambah')),
        ]),
        const SizedBox(height: 6),
        Text('Karyawan dapat mengelola stok & transaksi memakai data toko ini, tetapi tidak dapat membuka Laporan.',
          style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12.5)),
        const SizedBox(height: 8),
        if (employees.isEmpty)
          const Card(child: ListTile(leading: Icon(Icons.group_outlined), title: Text('Belum ada akun karyawan'), subtitle: Text('Ketuk "Tambah" untuk membuat akun kasir/karyawan.')))
        else ...employees.map((e) => Card(child: ListTile(
          leading: const CircleAvatar(child: Icon(Icons.badge_outlined)),
          title: Text(e.username, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: const Text('Role: Karyawan • akses tanpa Laporan'),
          trailing: IconButton(icon: const Icon(Icons.delete_outline), tooltip: 'Hapus akun', onPressed: () => _deleteEmployee(e)),
        ))),
      ],

      const SizedBox(height: 24),
      Card(child: ListTile(
        leading: const CircleAvatar(backgroundColor: AppTheme.primary, child: Icon(Icons.person, color: Colors.white)),
        title: Text(widget.account.username, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('Role: ${widget.account.roleLabel}\nToko: ${widget.account.storeName}\n${isOwner ? 'Data toko ini tersimpan terpisah dari pemilik toko lain.' : 'Anda memakai data toko milik Pemilik. Halaman Laporan dikunci untuk role Karyawan.'}'),
        isThreeLine: true,
      )),
      const SizedBox(height: 28),
      // Sumber & hak cipta aplikasi.
      const Divider(),
      const Center(child: Text('MyBendahara', style: TextStyle(fontWeight: FontWeight.w800, color: AppTheme.primary))),
      const SizedBox(height: 4),
      const Center(child: Text(
        'Aplikasi Android Manajemen Stok dan Pembukuan Toko\n'
        'Berbasis Flutter Menggunakan Algoritma Levenshtein Distance\n\n'
        'Copyright © 2026 Muhammad Rafly Novryandry\n'
        'NPM 22010139 • Program Studi Informatika\n'
        'Fakultas Ilmu Komputer, Universitas Dehasen Bengkulu\n'
        'Seluruh hak cipta dilindungi undang-undang.',
        textAlign: TextAlign.center, style: TextStyle(fontSize: 11.5, height: 1.5))),
    ]);
  }
}
