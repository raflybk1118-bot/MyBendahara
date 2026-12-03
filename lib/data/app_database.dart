// MyBendahara — Aplikasi Android Manajemen Stok dan Pembukuan Toko
// Berbasis Flutter Menggunakan Algoritma Levenshtein Distance.
// Copyright © 2026 Muhammad Rafly Novryandry (NPM 22010139),
// Program Studi Informatika, Universitas Dehasen Bengkulu.
// Seluruh hak cipta dilindungi undang-undang.

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' hide Transaction;
import '../models/models.dart';

/// Database toko MILIK SATU PENGGUNA (mybendahara_user_<id>.db).
/// Setiap pengguna terdaftar memiliki file database sendiri-sendiri,
/// jadi barang/transaksi satu pengguna tidak pernah tercampur dengan pengguna lain.
///
/// Panggil [openForUser] sekali setelah login. [close] saat logout.
class AppDatabase {
  AppDatabase._();
  static final instance = AppDatabase._();
  Database? _db;
  int? userId;

  bool get isOpen => _db != null && userId != null;

  Future<Database> get db => openForUser(userId!);

  Future<Database> openForUser(int uid) async {
    if (_db != null && userId == uid) return _db!;
    await close();
    final path = p.join(await getDatabasesPath(), 'mybendahara_user_$uid.db');
    _db = await openDatabase(path, version: 1, onCreate: _create);
    userId = uid;
    return _db!;
  }

  Future<void> close() async {
    if (_db != null) { await _db!.close(); _db = null; }
    userId = null;
  }

  Future<void> _create(Database db, int version) async {
    await db.execute('CREATE TABLE tb_kategori(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT UNIQUE NOT NULL)');
    await db.execute('''CREATE TABLE tb_barang(
      id INTEGER PRIMARY KEY AUTOINCREMENT, code TEXT UNIQUE NOT NULL, name TEXT NOT NULL,
      category_id INTEGER NOT NULL, buy_price REAL NOT NULL, sell_price REAL NOT NULL,
      stock INTEGER NOT NULL DEFAULT 0, min_stock INTEGER NOT NULL DEFAULT 10, unit TEXT NOT NULL DEFAULT 'pcs',
      image_path TEXT,
      FOREIGN KEY(category_id) REFERENCES tb_kategori(id))''');
    await db.execute('CREATE TABLE tb_transaksi(id INTEGER PRIMARY KEY AUTOINCREMENT, number TEXT UNIQUE NOT NULL, date TEXT NOT NULL, type TEXT NOT NULL, total REAL NOT NULL, note TEXT)');
    await db.execute('''CREATE TABLE tb_detail_transaksi(
      id INTEGER PRIMARY KEY AUTOINCREMENT, transaction_id INTEGER NOT NULL, product_id INTEGER NOT NULL,
      product_name TEXT NOT NULL, qty INTEGER NOT NULL, price REAL NOT NULL, buy_price REAL NOT NULL DEFAULT 0, subtotal REAL NOT NULL,
      FOREIGN KEY(transaction_id) REFERENCES tb_transaksi(id) ON DELETE CASCADE,
      FOREIGN KEY(product_id) REFERENCES tb_barang(id))''');
    // Kategori bawaan untuk pengguna baru (datanya kosong, bebas ditambah sendiri).
    final b = db.batch();
    for (final c in ['Minuman','Makanan & Snack','Sembako','Kopi & Teh','Rumah Tangga','Perawatan Diri','Rokok','Elektronik','Lainnya']) {
      b.insert('tb_kategori', {'name': c});
    }
    await b.commit(noResult: true);
  }

  // ---- Categories & Products ----
  Future<List<Category>> categories() async => (await (await db).query('tb_kategori', orderBy: 'name')).map(Category.fromMap).toList();
  Future<int> addCategory(String name) async => (await db).insert('tb_kategori', {'name': name.trim()});

  Future<List<Product>> products({String orderBy = 'name'}) async {
    final rows = await (await db).rawQuery('SELECT b.*, k.name AS category_name FROM tb_barang b LEFT JOIN tb_kategori k ON k.id=b.category_id ORDER BY b.$orderBy');
    return rows.map(Product.fromMap).toList();
  }
  Future<Product?> productById(int id) async {
    final rows = await (await db).rawQuery('SELECT b.*, k.name AS category_name FROM tb_barang b LEFT JOIN tb_kategori k ON k.id=b.category_id WHERE b.id=?', [id]);
    return rows.isEmpty ? null : Product.fromMap(rows.first);
  }
  Future<int> addProduct(Product pr) async => (await db).insert('tb_barang', pr.toMap()..remove('id'));
  Future<int> updateProduct(Product pr) async => (await db).update('tb_barang', pr.toMap(), where: 'id=?', whereArgs: [pr.id]);
  Future<int> deleteProduct(int id) async => (await db).delete('tb_barang', where: 'id=?', whereArgs: [id]);

  // ---- Transactions ----
  Future<List<Transaction>> transactions({DateTime? from, DateTime? to}) async {
    final d = await db;
    final where = <String>[]; final args = <Object?>[];
    if (from != null) { where.add('date>=?'); args.add(from.toIso8601String()); }
    if (to != null) { where.add('date<=?'); args.add(to.toIso8601String()); }
    final rows = await d.query('tb_transaksi', where: where.isEmpty ? null : where.join(' AND '), whereArgs: args, orderBy: 'date DESC');
    return rows.map(Transaction.fromMap).toList();
  }

  /// Simpan transaksi + sesuaikan stok otomatis: penjualan kurangi stok,
  /// pembelian tambah stok. Dalam satu transaksi database.
  Future<void> saveTransaction({required TxType type, required List<TxItem> items, String note = ''}) async {
    final d = await db;
    final total = items.fold<double>(0, (s, i) => s + (type == TxType.pemasukan ? i.subtotalSale : i.subtotalBuy));
    await d.transaction((txn) async {
      final now = DateTime.now();
      final txId = await txn.insert('tb_transaksi', {
        'number': 'TRX-${now.millisecondsSinceEpoch}', 'date': now.toIso8601String(),
        'type': type == TxType.pemasukan ? 'pemasukan' : 'pengeluaran', 'total': total, 'note': note});
      for (final i in items) {
        final isSale = type == TxType.pemasukan;
        await txn.insert('tb_detail_transaksi', {
          'transaction_id': txId, 'product_id': i.product.id, 'product_name': i.product.name,
          'qty': i.qty, 'price': isSale ? i.product.sellPrice : i.product.buyPrice,
          'buy_price': i.product.buyPrice, 'subtotal': isSale ? i.subtotalSale : i.subtotalBuy});
        await txn.rawUpdate('UPDATE tb_barang SET stock = stock + ? WHERE id=?',
          [isSale ? -i.qty : i.qty, i.product.id]);
      }
    });
  }

  Future<double> sumTotal(TxType type, {DateTime? from, DateTime? to}) async {
    final list = await transactions(from: from, to: to);
    return list.where((t) => t.type == type).fold<double>(0, (s, t) => s + t.total);
  }

  Future<double> grossProfit({DateTime? from, DateTime? to}) async {
    final d = await db;
    final rows = await d.rawQuery('''SELECT COALESCE(SUM((d.price - d.buy_price) * d.qty),0) AS profit
      FROM tb_detail_transaksi d JOIN tb_transaksi t ON t.id=d.transaction_id
      WHERE t.type='pemasukan' ${from != null ? "AND t.date >= '${from.toIso8601String()}'" : ''} ${to != null ? "AND t.date <= '${to.toIso8601String()}'" : ''}''');
    return (rows.first['profit'] as num).toDouble();
  }

  Future<List<Map<String, Object?>>> detailItems(int txId) async =>
      (await db).query('tb_detail_transaksi', where: 'transaction_id=?', whereArgs: [txId], orderBy: 'id');
}
