import 'package:flutter_test/flutter_test.dart';
import 'package:lovecka_appka/data/doby_lovu.dart';

List<String> _dnes(DateTime d) => lzeLovitDnes(d).map((p) => p.nazev).toList();

void main() {
  test('srnec 1. 5. – 30. 9.', () {
    final srnec = dobyLovu.firstWhere((p) => p.nazev == 'Srnec obecný, srnec');
    expect(srnec.lzeLovit(DateTime(2026, 4, 30)), isFalse);
    expect(srnec.lzeLovit(DateTime(2026, 5, 1)), isTrue);
    expect(srnec.lzeLovit(DateTime(2026, 9, 30, 23)), isTrue);
    expect(srnec.lzeLovit(DateTime(2026, 10, 1)), isFalse);
  });

  test('období přes Nový rok (jelen 1. 7. – 31. 1.)', () {
    final jelen = dobyLovu.firstWhere((p) => p.nazev == 'Jelen evropský, jelen');
    expect(jelen.lzeLovit(DateTime(2027, 1, 31)), isTrue);
    expect(jelen.lzeLovit(DateTime(2027, 2, 1)), isFalse);
    expect(jelen.lzeLovit(DateTime(2026, 7, 1)), isTrue);
    expect(jelen.obdobiK(DateTime(2026, 11, 28))!.konecPro(DateTime(2026, 11, 28)), DateTime(2027, 1, 31));
  });

  test('konec února včetně přestupného roku', () {
    final liska = dobyLovu.firstWhere((p) => p.druh == 'Liška obecná');
    expect(liska.lzeLovit(DateTime(2027, 2, 28)), isTrue);
    expect(liska.lzeLovit(DateTime(2027, 3, 1)), isFalse);
    expect(liska.lzeLovit(DateTime(2028, 2, 29)), isTrue);
    expect(liska.obdobi.first.text, '1. 7. – konec února');
  });

  test('dočasná pravidla § 2a končí 31. 3. 2030', () {
    expect(_dnes(DateTime(2030, 3, 31)), contains('Srnec obecný, zvěř do 2 let'));
    expect(_dnes(DateTime(2030, 4, 1)), isNot(contains('Srnec obecný, zvěř do 2 let')));
    final kamzik2029 = lzeLovitDnes(DateTime(2029, 12, 15)).where((p) => p.druh == 'Kamzík horský');
    final kamzik2030 = lzeLovitDnes(DateTime(2030, 12, 15)).where((p) => p.druh == 'Kamzík horský');
    expect(kamzik2029, hasLength(1));
    expect(kamzik2030, isEmpty);
    expect(lzeLovitDnes(DateTime(2030, 11, 15)).where((p) => p.druh == 'Kamzík horský'), hasLength(1));
  });

  test('krocan má dvě období', () {
    final krocan = dobyLovu.firstWhere((p) => p.nazev == 'Krocan divoký, krocan');
    expect(krocan.lzeLovit(DateTime(2027, 4, 1)), isTrue);
    expect(krocan.lzeLovit(DateTime(2027, 5, 1)), isFalse);
    expect(krocan.textObdobi, '1. 10. – 31. 12. a 15. 3. – 15. 4.');
  });

  test('28. 11. 2026: přehled dneška', () {
    final dnes = _dnes(DateTime(2026, 11, 28));
    expect(
      dnes,
      containsAll(['Prase divoké, všechny kategorie', 'Zajíc polní', 'Kachna divoká', 'Srnec obecný, srna']),
    );
    expect(dnes, isNot(contains('Srnec obecný, srnec')));
    expect(dnes, isNot(contains('Holub hřivnáč')));
  });

  test('brzy začíná', () {
    final brzy = brzyZacina(DateTime(2026, 4, 20));
    expect(brzy.map((e) => e.$1.nazev), contains('Srnec obecný, srnec'));
    expect(brzy.firstWhere((e) => e.$1.nazev == 'Srnec obecný, srnec').$2, DateTime(2026, 5, 1));
  });
}
