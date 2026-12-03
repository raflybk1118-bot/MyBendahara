// MyBendahara — Aplikasi Android Manajemen Stok dan Pembukuan Toko
// Berbasis Flutter Menggunakan Algoritma Levenshtein Distance.
// Copyright © 2026 Muhammad Rafly Novryandry (NPM 22010139),
// Program Studi Informatika, Universitas Dehasen Bengkulu.
// Seluruh hak cipta dilindungi undang-undang.

import 'dart:math' as math;

/// Hasil pencarian fuzzy untuk satu barang.
class SearchResult<T> {
  final T item;
  final int distance;      // jarak Levenshtein terkecil
  final double similarity; // 0.0 - 1.0 (1 = identik)
  const SearchResult(this.item, this.distance, this.similarity);
}

/// Algoritma Levenshtein Distance (fuzzy string matching) untuk pencarian
/// data barang yang toleran terhadap kesalahan pengetikan (typo).
///
/// Rumus (Proposal Bab 2.3.2):
///   D(i,j) = max(i,j) jika min(i,j) = 0
///   D(i,j) = min{ D(i-1,j)+1 ; D(i,j-1)+1 ; D(i-1,j-1)+cost }
///   cost = 0 jika karakter sama, 1 jika berbeda.
///
/// Operasi: insertion, deletion, substitution. O(m x n).
abstract final class Levenshtein {
  /// Menghitung jarak edit minimum antara [a] dan [b] (case-insensitive).
  static int distance(String a, String b) {
    final s = normalize(a);
    final t = normalize(b);
    if (s == t) return 0;
    if (s.isEmpty) return t.length;
    if (t.isEmpty) return s.length;

    // Matriks DP dua baris (setara matriks penuh proposal, lebih hemat memori).
    var prev = List<int>.generate(t.length + 1, (j) => j);
    var curr = List<int>.filled(t.length + 1, 0);
    for (var i = 1; i <= s.length; i++) {
      curr[0] = i;
      for (var j = 1; j <= t.length; j++) {
        final cost = s[i - 1] == t[j - 1] ? 0 : 1;
        curr[j] = math.min(
          math.min(curr[j - 1] + 1, prev[j] + 1), // insertion, deletion
          prev[j - 1] + cost,                     // substitution / match
        );
      }
      final tmp = prev; prev = curr; curr = tmp;
    }
    return prev[t.length];
  }

  /// Kemiripan ternormalisasi 0..1 (1 = sama persis).
  static double similarity(String a, String b) {
    final m = math.max(normalize(a).length, normalize(b).length);
    if (m == 0) return 1;
    return 1 - distance(a, b) / m;
  }

  /// Normalisasi sesuai pipeline data proposal 3.7.4:
  /// huruf kecil, hapus spasi berlebih, buang karakter khusus.
  static String normalize(String input) => input
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9 ]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  /// Token kata dari query / nama barang.
  static List<String> tokens(String input) =>
      normalize(input).split(' ').where((e) => e.isNotEmpty).toList();

  /// Threshold adaptif sesuai 2.3.3 (threshold < 3 pada studi rujukan):
  /// query pendek butuh threshold kecil agar false-positive rendah.
  static int defaultThreshold(String query) {
    final len = normalize(query).length;
    if (len <= 3) return 1;
    if (len <= 6) return 2;
    return 3;
  }

  /// Skor satu item: untuk setiap kata query dihitung jarak ke kata kandidat
  /// terdekat, lalu dijumlahkan (agregat). Skor 0 = semua kata cocok persis.
  /// Mengembalikan null jika di luar threshold.
  static ({int distance, double similarity})? scoreItem(
    String query,
    String candidate, {
    int? threshold,
  }) {
    final q = normalize(query);
    if (q.isEmpty) return (distance: 0, similarity: 1);
    final c = normalize(candidate);
    final th = threshold ?? defaultThreshold(q);
    final cTokens = tokens(c);

    var total = 0;
    var maxLen = 0;
    for (final qt in tokens(q)) {
      var bestTok = distance(qt, c);
      var bestLen = c.length;
      for (final ct in cTokens) {
        final d = distance(qt, ct);
        if (d < bestTok) { bestTok = d; bestLen = ct.length; }
        if (bestTok == 0) break;
      }
      total += bestTok;
      maxLen += math.max(qt.length, bestLen);
    }
    if (total > th && !c.contains(q)) return null;
    final sim = (1 - total / math.max(maxLen, 1)).clamp(0.0, 1.0);
    return (distance: total, similarity: sim.toDouble());
  }

  /// Pencarian fuzzy: filter <= threshold, urutkan jarak terkecil dulu.
  static List<SearchResult<T>> search<T>({
    required String query,
    required List<T> items,
    required String Function(T item) textOf,
    int? threshold,
  }) {
    final q = normalize(query);
    if (q.isEmpty) {
      return items.map((e) => SearchResult<T>(e, 0, 1)).toList();
    }
    final out = <SearchResult<T>>[];
    for (final item in items) {
      final text = textOf(item);
      final s = scoreItem(q, text, threshold: threshold);
      if (s != null) out.add(SearchResult<T>(item, s.distance, s.similarity));
    }
    out.sort((a, b) {
      final d = a.distance.compareTo(b.distance);
      if (d != 0) return d;
      return b.similarity.compareTo(a.similarity);
    });
    return out;
  }

  /// Matriks penuh untuk layar "Mode Uji Levenshtein" (bukti perhitungan Bab 2.3).
  static List<List<int>> matrix(String a, String b) {
    final s = normalize(a), t = normalize(b);
    final m = List.generate(s.length + 1, (_) => List<int>.filled(t.length + 1, 0));
    for (var i = 0; i <= s.length; i++) m[i][0] = i;
    for (var j = 0; j <= t.length; j++) m[0][j] = j;
    for (var i = 1; i <= s.length; i++) {
      for (var j = 1; j <= t.length; j++) {
        final cost = s[i - 1] == t[j - 1] ? 0 : 1;
        m[i][j] = math.min(math.min(m[i][j - 1] + 1, m[i - 1][j] + 1), m[i - 1][j - 1] + cost);
      }
    }
    return m;
  }
}
