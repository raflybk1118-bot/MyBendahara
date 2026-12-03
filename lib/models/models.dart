// MyBendahara — Aplikasi Android Manajemen Stok dan Pembukuan Toko
// Berbasis Flutter Menggunakan Algoritma Levenshtein Distance.
// Copyright © 2026 Muhammad Rafly Novryandry (NPM 22010139),
// Program Studi Informatika, Universitas Dehasen Bengkulu.
// Seluruh hak cipta dilindungi undang-undang.

/// Model data MyBendahara (umum, multi-pengguna).
/// Setiap pengguna yang terdaftar memiliki file database sendiri
/// (mybendahara_user_<id>.db), sehingga data antar-pengguna TIDAK tercampur.
enum TxType { pemasukan, pengeluaran }

/// Akun pengguna — disimpan di database pusat (accounts.db).
/// Kolom [storeName], [address], [phone] adalah identitas tokonya.
///
/// Role (hak akses):
/// - [ownerId] == null  -> PEMILIK toko. Memiliki database sendiri
///   (mybendahara_user_<id>.db) dan boleh membuka SEMUA halaman.
/// - [ownerId] != null  -> KARYAWAN dari pemilik [ownerId]. Masuk memakai
///   database pemiliknya (data toko yang sama), tetapi TIDAK bisa membuka
///   halaman Laporan & tidak bisa mengelola akun.
class UserAccount {
  final int? id;
  final String username;
  final String password;
  final String storeName;
  final String address;
  final String phone;
  final int? ownerId; // null = pemilik, terisi = karyawan dari pemilik tsb.
  const UserAccount({this.id, required this.username, required this.password, required this.storeName, this.address = '', this.phone = '', this.ownerId});
  bool get isOwner => ownerId == null;
  bool get isEmployee => ownerId != null;
  String get roleLabel => isOwner ? 'Pemilik' : 'Karyawan';
  /// Id pemilik data (untuk membuka database): pemilik -> id sendiri, karyawan -> ownerId.
  int get dataOwnerId => ownerId ?? id!;
  Map<String, Object?> toMap() => {'id': id, 'username': username, 'password': password, 'store_name': storeName, 'address': address, 'phone': phone, 'owner_id': ownerId};
  factory UserAccount.fromMap(Map<String, Object?> m) => UserAccount(
    id: m['id'] as int?, username: '${m['username']}', password: '${m['password']}',
    storeName: '${m['store_name'] ?? ''}', address: '${m['address'] ?? ''}', phone: '${m['phone'] ?? ''}',
    ownerId: m['owner_id'] as int?);
}

class Category {
  final int? id; final String name;
  const Category({this.id, required this.name});
  Map<String, Object?> toMap() => {'id': id, 'name': name};
  factory Category.fromMap(Map<String, Object?> m) => Category(id: m['id'] as int?, name: '${m['name']}');
}

class Product {
  final int? id; final String code; final String name; final int categoryId; final String categoryName;
  final double buyPrice; final double sellPrice; final int stock; final int minStock; final String unit;
  final String? imagePath; // foto produk (file lokal, boleh kosong)
  const Product({this.id, required this.code, required this.name, required this.categoryId, this.categoryName = '', required this.buyPrice, required this.sellPrice, required this.stock, this.minStock = 10, this.unit = 'pcs', this.imagePath});
  bool get isLow => stock > 0 && stock <= minStock;
  bool get isOut => stock <= 0;
  double get profitPerUnit => sellPrice - buyPrice;
  bool get hasImage => imagePath != null && imagePath!.isNotEmpty;
  Product copyWith({int? stock}) => Product(id: id, code: code, name: name, categoryId: categoryId, categoryName: categoryName, buyPrice: buyPrice, sellPrice: sellPrice, stock: stock ?? this.stock, minStock: minStock, unit: unit, imagePath: imagePath);
  Map<String, Object?> toMap() => {'id': id, 'code': code, 'name': name, 'category_id': categoryId, 'buy_price': buyPrice, 'sell_price': sellPrice, 'stock': stock, 'min_stock': minStock, 'unit': unit, 'image_path': imagePath};
  factory Product.fromMap(Map<String, Object?> m) => Product(
    id: m['id'] as int?, code: '${m['code']}', name: '${m['name']}', categoryId: (m['category_id'] as num).toInt(),
    categoryName: '${m['category_name'] ?? ''}', buyPrice: (m['buy_price'] as num).toDouble(), sellPrice: (m['sell_price'] as num).toDouble(),
    stock: (m['stock'] as num).toInt(), minStock: ((m['min_stock'] ?? 10) as num).toInt(), unit: '${m['unit'] ?? 'pcs'}',
    imagePath: m['image_path'] as String?);
}

class TxItem {
  final Product product; final int qty;
  const TxItem({required this.product, required this.qty});
  double get subtotalSale => product.sellPrice * qty;
  double get subtotalBuy => product.buyPrice * qty;
}

class Transaction {
  final int? id; final String number; final DateTime date; final TxType type; final double total; final String note; final List<TxItem> items;
  const Transaction({this.id, required this.number, required this.date, required this.type, required this.total, this.note = '', this.items = const []});
  factory Transaction.fromMap(Map<String, Object?> m) => Transaction(
    id: m['id'] as int?, number: '${m['number']}', date: DateTime.tryParse('${m['date']}') ?? DateTime.now(),
    type: '${m['type']}' == 'pemasukan' ? TxType.pemasukan : TxType.pengeluaran,
    total: (m['total'] as num).toDouble(), note: '${m['note'] ?? ''}');
}
