# MyBendahara

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=flat&logo=dart&logoColor=white)
![Android](https://img.shields.io/badge/Android-3DDC84?style=flat&logo=android&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-003B57?style=flat&logo=sqlite&logoColor=white)
![Version](https://img.shields.io/badge/version-2.2.0-teal)
![License](https://img.shields.io/badge/license-All%20Rights%20Reserved-red)

**MyBendahara** adalah aplikasi Android untuk manajemen stok dan pembukuan toko yang dibangun menggunakan **Flutter** dan menerapkan algoritma **Levenshtein Distance** untuk pencarian data barang yang toleran terhadap kesalahan pengetikan (*typo*).

Aplikasi ini dikembangkan sebagai Tugas Akhir:

> **"MyBendahara: Aplikasi Android Manajemen Stok dan Pembukuan Toko Berbasis Flutter Menggunakan Algoritma Levenshtein Distance untuk Pencarian Data Barang"**
>
> Muhammad Rafly Novryandry (NPM 22010139)
> Program Studi Informatika, Fakultas Ilmu Komputer
> Universitas Dehasen Bengkulu — 2026

---

## Tentang Aplikasi

Pemilik toko kecil sering kesulitan mencatat stok dan transaksi secara manual, serta kesulitan mencari barang ketika nama yang diketik tidak sama persis dengan nama yang tersimpan (misalnya mengetik `gulo` padahal barangnya `Gula Pasir`). MyBendahara menyelesaikan dua masalah tersebut:

1. **Manajemen stok & pembukuan** yang sederhana: kelola barang, kategori, transaksi masuk/keluar, dan laporan — seluruhnya **offline** di HP, tanpa server.
2. **Pencarian cerdas toleran typo** memakai Levenshtein Distance, sehingga barang tetap ditemukan meskipun pengguna salah mengetik 1–3 huruf.

Aplikasi ini bersifat **umum untuk semua toko** (bukan terikat satu nama toko): nama toko diatur sendiri oleh pengguna saat pendaftaran dan dapat diubah kapan pun di Pengaturan.

---

## Fitur Utama

| Fitur | Keterangan |
|---|---|
| 🔍 Pencarian fuzzy | Mencari barang dengan Levenshtein Distance — tahan typo, terurut dari jarak terdekat |
| 📦 Manajemen stok | Tambah/edit/hapus barang, kategori, harga beli/jual, stok minimum, peringatan stok menipis |
| 🖼️ Foto produk | Ambil/unggah foto produk dari kamera atau galeri |
| 🧾 Transaksi | Penjualan (stok berkurang) & pembelian (stok bertambah) dengan keranjang, catatan, dan total otomatis |
| 📊 Laporan | Ringkasan pemasukan/pengeluaran dan riwayat transaksi |
| 👥 Dua role pengguna | **Pemilik** (akses semua halaman) dan **Karyawan** (tanpa akses Laporan) |
| 🏪 Multi-toko terpisah | Setiap pemilik toko memiliki database sendiri-sendiri yang terpisah total |
| 🌓 Mode terang & gelap | Tema terang, gelap, atau mengikuti pengaturan HP |
| 📴 100% offline | Data tersimpan lokal (SQLite) di perangkat — tidak perlu internet |
| 🔐 Akun pribadi | Login username + password buatan sendiri, tanpa akun demo |

### Hak Akses Role

| Halaman | Pemilik | Karyawan |
|---|:---:|:---:|
| Beranda | ✅ | ✅ |
| Stok Barang | ✅ | ✅ |
| Transaksi | ✅ | ✅ |
| Laporan | ✅ | ❌ |
| Pengaturan toko & kelola karyawan | ✅ | ❌ (hanya tema & password sendiri) |

Akun Karyawan dibuat oleh Pemilik melalui menu **Pengaturan → Akun Karyawan**. Karyawan memakai data toko yang sama dengan Pemilik, tetapi tab **Laporan tidak ditampilkan sama sekali** pada akun Karyawan.

---

## Algoritma Levenshtein Distance

Levenshtein Distance mengukur jarak edit minimum antara dua string melalui tiga operasi: **penyisipan** (*insertion*), **penghapusan** (*deletion*), dan **penggantian** (*substitution*), yang dihitung dengan *dynamic programming*:

```
D(i,j) = min( D(i-1,j) + 1,            // deletion
              D(i,j-1) + 1,            // insertion
              D(i-1,j-1) + cost )      // substitution (cost 0 jika huruf sama)
```

Contoh: jarak antara `gula` dan `gulo` adalah **1** (satu kali substitution `a → o`), sehingga pencarian `gulo` tetap menemukan barang "Gula Pasir".

Pencarian memakai **threshold adaptif** berdasarkan panjang kata yang diketik:

| Panjang kata | Jarak maksimum yang diterima |
|---|---|
| ≤ 3 huruf | 1 |
| 4–6 huruf | 2 |
| > 6 huruf | 3 |

Hasil diurutkan dari jarak terkecil, dan skor dihitung per kata agar pencarian multi-kata (mis. `indomie goreng`) tetap akurat.

### Hasil Pengujian

Pengujian dilakukan terhadap 30 kasus pencarian (termasuk variasi typo) dan dibandingkan dengan pencarian *exact-match*:

| Metode | Akurasi top-1 | Recall |
|---|---|---|
| **Levenshtein (Fuzzy)** | **90,0%** (27/30) | **27/28** |
| Exact-match (pembanding) | — | 17/28 |

Unit test algoritma tersedia di `test/levenshtein_test.dart` (7 pengujian, seluruhnya lolos).

---

## Teknologi

- **Flutter & Dart** — aplikasi Android lintas perangkat dari satu basis kode
- **SQLite** (`sqflite`) — penyimpanan lokal: `accounts.db` (akun) dan satu berkas database per pemilik toko
- **SharedPreferences** — sesi login & preferensi tema
- **image_picker** — foto produk dari kamera/galeri
- **Levenshtein Distance** — diimplementasikan manual dengan *dynamic programming* dua baris (`lib/core/levenshtein.dart`)
- Dirancang dengan UI/UX berbasis **Figma** (design system teal `#0F766E` + amber `#F59E0B`)

---

## Unduh & Pasang (Tanpa Play Store)

1. Buka halaman **[Releases](../../releases)** repositori ini.
2. Unduh APK versi terbaru (pilih `arm64` untuk HP keluaran 2019 ke atas, atau `semua-android` untuk semua HP).
3. Ketuk berkas APK di HP → izinkan **"Pasang aplikasi tidak dikenal"** → **Pasang**.
4. Syarat minimum: **Android 8.0 (Oreo)**.

Peringatan Play Protect "sumber tidak dikenal" adalah hal normal untuk APK di luar Play Store.

---

## Menjalankan dari Kode Sumber (VS Code)

**Prasyarat:** Flutter SDK, Android Studio/Android SDK, JDK 17–21.

```bash
git clone https://github.com/<username-kamu>/MyBendahara.git
cd MyBendahara
flutter pub get
flutter run
```

Perintah lain:

```bash
flutter analyze   # analisis statis kode
flutter test      # unit test algoritma Levenshtein
flutter build apk --release --split-per-abi   # build APK rilis
```

---

## Struktur Proyek

```
lib/
├── core/
│   ├── levenshtein.dart   # Algoritma Levenshtein Distance (inti penelitian)
│   ├── theme.dart         # Tema terang & gelap
│   ├── app_settings.dart  # Preferensi tema
│   ├── app_info.dart      # Sumber & hak cipta aplikasi
│   └── image_helper.dart  # Penanganan foto produk
├── data/
│   ├── account_database.dart  # Akun, role Pemilik/Karyawan (accounts.db)
│   └── app_database.dart      # Data toko per pemilik (SQLite)
├── models/                    # Model data (UserAccount, Product, dst.)
└── presentation/              # Layar: Splash, Login, Beranda, Stok,
                               # Transaksi, Laporan, Lab Levenshtein, Pengaturan
```

---

## Hak Cipta & Lisensi

Copyright © 2026 **Muhammad Rafly Novryandry**. Seluruh hak cipta dilindungi undang-undang.

Aplikasi dan kode sumber ini dipublikasikan untuk keperluan dokumentasi akademik, pembelajaran, dan penggunaan pribadi/operasional toko. Dilarang memperjualbelikan atau mendistribusikan ulang karya ini untuk tujuan komersial tanpa izin tertulis dari pemilik hak cipta. Ketentuan lengkap tercantum pada berkas [`LICENSE`](LICENSE).

Komponen pihak ketiga (Flutter, Dart, dan package pendukung pada `pubspec.yaml`) tetap merupakan milik pemiliknya masing-masing dan digunakan sesuai lisensinya.

---

## Penulis

**Muhammad Rafly Novryandry** — NPM 22010139
Program Studi Informatika, Fakultas Ilmu Komputer
Universitas Dehasen Bengkulu
