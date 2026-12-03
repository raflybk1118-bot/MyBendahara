// MyBendahara — Aplikasi Android Manajemen Stok dan Pembukuan Toko
// Berbasis Flutter Menggunakan Algoritma Levenshtein Distance.
// Copyright © 2026 Muhammad Rafly Novryandry (NPM 22010139),
// Program Studi Informatika, Universitas Dehasen Bengkulu.
// Seluruh hak cipta dilindungi undang-undang.

import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Ambil & salin foto produk ke penyimpanan permanen aplikasi.
/// Foto disalin ke folder produk_<userId>, jadi tidak hilang walau galeri berubah,
/// dan foto tiap pengguna terpisah foldernya.
class ImageHelper {
  static final _picker = ImagePicker();

  static Future<XFile?> pick({required bool fromCamera}) =>
      _picker.pickImage(source: fromCamera ? ImageSource.camera : ImageSource.gallery, maxWidth: 1200, imageQuality: 85);

  /// Salin file foto ke folder aplikasi, kembalikan path barunya.
  static Future<String> persist(XFile file, {required int userId}) async {
    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory(p.join(dir.path, 'product_images_$userId'));
    if (!await folder.exists()) await folder.create(recursive: true);
    final ext = p.extension(file.path).isEmpty ? '.jpg' : p.extension(file.path);
    final dest = p.join(folder.path, '${DateTime.now().millisecondsSinceEpoch}$ext');
    await File(file.path).copy(dest);
    return dest;
  }

  static Future<void> deleteIfExists(String? path) async {
    if (path == null || path.isEmpty) return;
    final f = File(path);
    if (await f.exists()) await f.delete();
  }
}
