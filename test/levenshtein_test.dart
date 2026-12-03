import 'package:flutter_test/flutter_test.dart';
import 'package:mybendahara/core/levenshtein.dart';

void main() {
  group('Levenshtein Distance (Bab 2.3 proposal)', () {
    test('identik = 0', () => expect(Levenshtein.distance('gula', 'gula'), 0));
    test('gula -> gulo = 1 substitution', () => expect(Levenshtein.distance('gula', 'gulo'), 1));
    test('insertion: +1 huruf', () => expect(Levenshtein.distance('indomiee', 'indomie'), 1));
    test('deletion: -1 huruf', () => expect(Levenshtein.distance('indomie', 'indome'), 1));
    test('kasus kosong', () {
      expect(Levenshtein.distance('', 'abc'), 3);
      expect(Levenshtein.similarity('', ''), 1);
    });
    test('search toleran typo & terurut jarak terkecil', () {
      final r = Levenshtein.search(query: 'indome', items: ['INDOMIE Mi Instan Goreng', 'AQUA Air Mineral', 'GULA Pasir'], textOf: (e) => e);
      expect(r.first.item, contains('INDOMIE'));
      expect(r.first.distance, 1);
    });
    test('exact match gagal pada typo, fuzzy berhasil', () {
      const items = ['INDOMIE Mi Instan Goreng'];
      expect(items.where((e) => e.toLowerCase().contains('indome')).length, 0);
      expect(Levenshtein.search(query: 'indome', items: items, textOf: (e) => e).length, 1);
    });
  });
}
