// MyBendahara — Aplikasi Android Manajemen Stok dan Pembukuan Toko
// Berbasis Flutter Menggunakan Algoritma Levenshtein Distance.
// Copyright © 2026 Muhammad Rafly Novryandry (NPM 22010139),
// Program Studi Informatika, Universitas Dehasen Bengkulu.
// Seluruh hak cipta dilindungi undang-undang.

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/models.dart';

/// Database pusat akun (accounts.db).
/// Menyimpan akun PEMILIK (punya toko + database sendiri) dan akun KARYAWAN
/// (owner_id terisi, memakai database pemiliknya).
/// Data barang & transaksi tetap di file terpisah milik tiap pemilik
/// (mybendahara_user_<ownerId>.db) sehingga antar-toko tidak tercampur.
class AccountDatabase {
  AccountDatabase._();
  static final instance = AccountDatabase._();
  Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    final path = p.join(await getDatabasesPath(), 'accounts.db');
    _db = await openDatabase(path, version: 2,
      onCreate: (db, v) async {
        await db.execute('''CREATE TABLE accounts(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          username TEXT UNIQUE NOT NULL,
          password TEXT NOT NULL,
          store_name TEXT NOT NULL,
          address TEXT DEFAULT '',
          phone TEXT DEFAULT '',
          owner_id INTEGER)''');
      },
      onUpgrade: (db, oldV, newV) async {
        // v1 -> v2: tambah kolom role. Akun lama otomatis menjadi PEMILIK.
        if (oldV < 2) await db.execute('ALTER TABLE accounts ADD COLUMN owner_id INTEGER');
      });
    return _db!;
  }

  Future<bool> usernameExists(String username) async {
    final rows = await (await db).query('accounts', columns: ['id'], where: 'username=?', whereArgs: [username.trim().toLowerCase()], limit: 1);
    return rows.isNotEmpty;
  }

  /// Daftarkan PEMILIK toko baru (database sendiri).
  Future<UserAccount> register({required String username, required String password, required String storeName, String address = '', String phone = ''}) async {
    final user = username.trim().toLowerCase();
    final id = await (await db).insert('accounts', {
      'username': user, 'password': password, 'store_name': storeName.trim(),
      'address': address.trim(), 'phone': phone.trim(), 'owner_id': null});
    return UserAccount(id: id, username: user, password: password, storeName: storeName.trim(), address: address.trim(), phone: phone.trim());
  }

  /// Tambahkan KARYAWAN untuk pemilik [owner] (dibuat oleh pemilik yang sedang login).
  Future<UserAccount> addEmployee({required UserAccount owner, required String username, required String password}) async {
    final user = username.trim().toLowerCase();
    final id = await (await db).insert('accounts', {
      'username': user, 'password': password, 'store_name': owner.storeName,
      'address': owner.address, 'phone': owner.phone, 'owner_id': owner.id});
    return UserAccount(id: id, username: user, password: password, storeName: owner.storeName, ownerId: owner.id);
  }

  Future<List<UserAccount>> employeesOf(int ownerId) async {
    final rows = await (await db).query('accounts', where: 'owner_id=?', whereArgs: [ownerId], orderBy: 'username');
    return rows.map(UserAccount.fromMap).toList();
  }

  Future<void> deleteEmployee(int employeeId) async {
    await (await db).delete('accounts', where: 'id=? AND owner_id IS NOT NULL', whereArgs: [employeeId]);
  }

  Future<UserAccount?> login(String username, String password) async {
    final rows = await (await db).query('accounts', where: 'username=? AND password=?',
      whereArgs: [username.trim().toLowerCase(), password], limit: 1);
    return rows.isEmpty ? null : UserAccount.fromMap(rows.first);
  }

  Future<UserAccount?> byId(int id) async {
    final rows = await (await db).query('accounts', where: 'id=?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : UserAccount.fromMap(rows.first);
  }

  Future<void> updateStore(int id, {required String storeName, required String address, required String phone}) async {
    await (await db).update('accounts',
      {'store_name': storeName.trim(), 'address': address.trim(), 'phone': phone.trim()},
      where: 'id=?', whereArgs: [id]);
  }

  Future<void> changePassword(int id, String newPassword) async {
    await (await db).update('accounts', {'password': newPassword}, where: 'id=?', whereArgs: [id]);
  }
}
